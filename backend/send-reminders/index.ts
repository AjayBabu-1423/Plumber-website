// Supabase Edge Function: on the due date, texts the CUSTOMER and the SHOP OWNER.
// Runs once a day (see database/reminders-setup.sql).
import { createClient } from 'npm:@supabase/supabase-js@2';

const SHOP = 'SRI DK ENTERPRISES';
const SHOP_PHONE = '8870502949';
const OWNER_NUMBERS = Deno.env.get('OWNER_PHONES') ?? '8870502949,9585454655';
const DAYS_BEFORE = parseInt(Deno.env.get('REMIND_DAYS_BEFORE') ?? '0', 10); // 0 = on the due date

const db = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('DB_SECRET_KEY') ?? Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, // your sb_secret_ key; stays on the server
);

const iso = (d: Date) => d.toISOString().slice(0, 10);
const tenDigits = (p: string) => {
  const d = (p || '').replace(/\D/g, '');
  return d.length >= 10 ? d.slice(-10) : '';
};

async function sms(numbers: string, text: string, dlt: { id?: string; vars: string }) {
  const useDlt = Deno.env.get('SMS_ROUTE') === 'dlt';
  const body = useDlt
    ? { route: 'dlt', sender_id: Deno.env.get('DLT_SENDER_ID'), message: dlt.id, variables_values: dlt.vars, numbers }
    : { route: 'q', message: text, numbers };
  try {
    const res = await fetch('https://www.fast2sms.com/dev/bulkV2', {
      method: 'POST',
      headers: { authorization: Deno.env.get('FAST2SMS_API_KEY') ?? '', 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    });
    const out = await res.json().catch(() => ({}));
    return { ok: out.return === true, detail: JSON.stringify(out).slice(0, 300) };
  } catch (e) {
    return { ok: false, detail: 'request failed: ' + String(e).slice(0, 200) };
  }
}

Deno.serve(async (req) => {
  if (req.headers.get('x-cron-secret') !== Deno.env.get('CRON_SECRET')) {
    return new Response('Forbidden', { status: 403 });
  }

  const today = iso(new Date());
  const limit = iso(new Date(Date.now() + DAYS_BEFORE * 86400000));

  const { data: due, error } = await db
    .from('reminders').select('*')
    .lte('next_due', limit).not('phone', 'is', null);
  if (error) return new Response(error.message, { status: 500 });

  let sent = 0, failed = 0;
  for (const r of due ?? []) {
    const who = r.name || 'Customer';
    const item = `${r.device} ${String(r.reminder_type).toLowerCase()}`;
    const dueText = new Date(r.next_due + 'T00:00:00').toLocaleDateString('en-IN', { day: 'numeric', month: 'short', year: 'numeric' });
    const number = tenDigits(r.phone);

    // 1) message to the customer
    const c = number
      ? await sms(number,
          `${SHOP}: Hi ${who}, your ${item} is due on ${dueText}. Call ${SHOP_PHONE} to book your visit.`,
          { id: Deno.env.get('DLT_MESSAGE_ID'), vars: `${item}|${dueText}` })
      : { ok: false, detail: 'no valid phone number' };

    // 2) message to the shop owner / team
    const o = await sms(OWNER_NUMBERS,
      `${SHOP}: Service due ${dueText} - ${who}, ${r.phone}, ${item}. Please call the customer.`,
      { id: Deno.env.get('DLT_OWNER_MESSAGE_ID'), vars: `${who}|${r.phone}|${item}|${dueText}` });

    await db.from('reminder_log').insert([
      { reminder_id: r.id, target: 'customer', ok: c.ok, detail: c.detail },
      { reminder_id: r.id, target: 'owner', ok: o.ok, detail: o.detail },
    ]);

    if (c.ok || o.ok) {
      // start the next cycle so it repeats automatically
      const base = r.next_due > today ? r.next_due : today;
      await db.from('reminders').update({ last_done: base }).eq('id', r.id);
      sent++;
    } else {
      failed++; // tried again tomorrow
    }
  }
  return new Response(JSON.stringify({ checked: due?.length ?? 0, sent, failed }), {
    headers: { 'Content-Type': 'application/json' },
  });
});
