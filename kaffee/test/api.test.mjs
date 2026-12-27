// Derselbe Ablauf gegen die Demo und (falls DATABASE_URL gesetzt ist) gegen das echte supabase.sql.
//   node --test kaffee/test/api.test.mjs
//   npm i pg && DATABASE_URL=postgres://... node --test kaffee/test/api.test.mjs   (leere Test-Datenbank!)
import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { demoCall, ApiError, DEMO_STAFF_PASSWORD } from '../api.js';

const memory = () => { const m = new Map(); return { getItem: (k) => m.get(k) ?? null, setItem: (k, v) => m.set(k, v) }; };
const fails = (promise, code) => assert.rejects(promise, (e) => { assert.equal(e.code, code); return true; });

async function scenario(call, staffPassword, newVisit, fourWeeks) {
  // Theke
  await fails(call('staff_login', { p_password: 'nein' }), 'password_wrong');
  const staff = (await call('staff_login', { p_password: staffPassword })).token;
  const chip = (await call('staff_state', { p_token: staff })).chip_code;

  const reg = async (n) => (await call('register', { p_name: n, p_password: 'geheim1', p_chip: chip })).token;
  const me = (t) => call('me', { p_token: t });

  // Konten, nur mit Chip
  await fails(call('register', { p_name: 'Zuhause', p_password: 'geheim1', p_chip: null }), 'chip_invalid');
  await fails(call('register', { p_name: 'Zuhause', p_password: 'geheim1', p_chip: 'geraten' }), 'chip_invalid');
  const lena = await reg('  Lena ');
  await fails(reg('lena'), 'name_taken');
  await fails(reg('L'), 'name_invalid');
  await fails(call('register', { p_name: 'Kurz', p_password: '123', p_chip: chip }), 'password_length');
  await fails(call('login', { p_name: 'Lena', p_password: 'falsch!' }), 'login_wrong');
  assert.ok((await call('login', { p_name: 'LENA', p_password: 'geheim1' })).token);
  await fails(me('quatsch'), 'session');
  await fails(me(null), 'session');
  await fails(call('staff_state', { p_token: lena }), 'session');
  await fails(me(staff), 'session');

  const ask = (t, c = chip) => call('request', { p_token: t, p_kind: 'stamp', p_chip: c });
  const redeem = (t, c = chip) => call('request', { p_token: t, p_kind: 'redeem', p_chip: c });
  const decide = async (ok) => {
    const { requests } = await call('staff_state', { p_token: staff });
    return call('staff_decide', { p_token: staff, p_id: requests[0].id, p_ok: ok });
  };
  const buy = async (t, visits = 1) => {
    for (let i = 0; i < visits; i++) { await newVisit(); await ask(t); await decide(true); }
    return me(t);
  };

  // Stempeln: nur mit Chip, nur mit Bestätigung, nur einmal pro Besuch
  await fails(ask(lena, 'falsch'), 'chip_invalid');
  await fails(ask(lena, null), 'chip_invalid');
  assert.equal((await ask(lena)).pending.kind, 'stamp');
  await fails(ask(lena), 'already_pending');
  assert.equal((await me(lena)).stamps.length, 0, 'zählt erst nach Bestätigung');
  await decide(false);
  let s = await me(lena);
  assert.deepEqual([s.stamps.length, s.pending, s.last.status, s.stamped], [0, null, 'no', false]);
  await ask(lena);
  assert.equal((await call('cancel', { p_token: lena })).pending, null);
  assert.equal((await call('staff_state', { p_token: staff })).requests.length, 0);
  s = await buy(lena);
  assert.deepEqual([s.stamps.length, s.stamped], [1, true]);
  await fails(ask(lena), 'one_per_visit');
  await newVisit();
  assert.equal((await me(lena)).stamped, false);
  s = await buy(lena, 8);
  assert.deepEqual([s.stamps.length, s.rewards], [9, 0]);
  await fails(redeem(lena), 'no_reward');

  // Zusammen sammeln: Stempel kommen mit und lösen Gratis-Kaffee aus
  const tom = await reg('Tom');
  await buy(tom, 3);
  const oldInvite = s.invite_code;
  assert.deepEqual(await call('invite_info', { p_code: oldInvite }), { from: 'Lena', names: ['Lena'], full: false });
  s = await call('join', { p_token: tom, p_code: oldInvite });
  assert.deepEqual([s.stamps.length, s.rewards], [2, 1]);
  assert.deepEqual(s.members.map((m) => [m.name, m.me]), [['Tom', true], ['Lena', false]]);
  await fails(ask(tom), 'one_per_visit');
  await fails(call('join', { p_token: tom, p_code: 'gibtsnicht' }), 'invite_invalid');
  s = await buy(lena);
  assert.deepEqual(s.stamps.map((x) => x.name), ['Tom', 'Tom', 'Lena']);

  // Beide wollen den einen Gratis-Kaffee: nur einer bekommt ihn, und nur mit Chip
  await fails(redeem(lena, null), 'chip_invalid');
  await redeem(lena); await redeem(tom);
  await decide(true);
  assert.equal((await me(tom)).rewards, 0);
  await fails(decide(true), 'no_reward');
  await decide(false);

  // Gehen: eigene Stempel kommen mit, Gratis-Kaffee bleibt
  s = await buy(tom, 9);
  assert.deepEqual([s.stamps.length, s.rewards], [2, 1]);
  assert.ok(s.stamps.every((x) => x.name === 'Tom'));
  s = await call('leave', { p_token: tom });
  assert.deepEqual([s.stamps.length, s.rewards, s.members.length], [2, 0, 1]);
  s = await me(lena);
  assert.deepEqual([s.stamps.length, s.rewards, s.members.length], [0, 1, 1]);
  assert.deepEqual((await call('invite_info', { p_code: oldInvite })).names, ['Lena']);
  assert.equal((await call('leave', { p_token: tom })).stamps.length, 2, 'allein gehen ändert nichts');

  // Wer allein wechselt, nimmt den Gratis-Kaffee mit
  s = await call('join', { p_token: lena, p_code: (await me(tom)).invite_code });
  assert.deepEqual([s.stamps.length, s.rewards, s.members.length], [2, 1, 2]);

  // Höchstens 6 Personen
  for (const n of ['Ada', 'Ben', 'Cem', 'Dana']) await call('join', { p_token: await reg(n), p_code: s.invite_code });
  await fails(call('join', { p_token: await reg('Emil'), p_code: s.invite_code }), 'card_full');
  assert.equal((await call('invite_info', { p_code: s.invite_code })).full, true);

  // Schneeball: Extra-Stempel beim zweiten Kaffee, nur für die direkte Einladung
  const invited = async (n, code) => (await call('register', { p_name: n, p_password: 'geheim1', p_chip: chip, p_invite: code })).token;
  const uma = await reg('Uma');
  const vic = await invited('Vic', (await me(uma)).invite_code);
  s = await buy(vic);
  assert.deepEqual([s.invited_by, s.members.length, s.stamps.length], ['Uma', 2, 1]);
  assert.deepEqual((await me(uma)).snowball, { friends: 1, total: 1, waiting: 1, bonus_left: 5 });
  s = await buy(vic);
  assert.deepEqual(s.stamps.map((x) => [x.name, x.bonus]), [['Vic', false], ['Vic', false], ['Vic', true], ['Uma', true]]);
  assert.equal((await buy(vic)).stamps.length, 5, 'Bonus nur einmal');
  const wen = await invited('Wen', s.invite_code);
  await buy(wen, 2);
  assert.deepEqual((await me(uma)).snowball, { friends: 1, total: 2, waiting: 0, bonus_left: 4 });
  s = await me(vic);
  assert.deepEqual([s.stamps.length, s.coffees, s.snowball.bonus_left], [9, 3, 4]);
  assert.deepEqual(s.stamps.slice(5).map((x) => x.name), ['Wen', 'Wen', 'Wen', 'Vic'], 'Uma bekommt für Wen nichts');
  // Volle Karte: eigene Karte, zählt trotzdem. Nach 5 Extra-Stempeln ist Schluss.
  for (let i = 0; i < 5; i++) s = await buy(await invited(`Gast ${i}`, (await me(uma)).invite_code), 2);
  assert.deepEqual([s.members.length, s.stamps.length], [1, 3]);
  assert.deepEqual((await me(uma)).snowball, { friends: 6, total: 7, waiting: 0, bonus_left: 0 });
  assert.equal(s.invited_by, 'Uma');
  // Nach 4 Wochen Pause gibt es beim Wiederkommen einen Extra-Stempel
  assert.equal((await me(vic)).comeback, false);
  assert.equal((await call('staff_state', { p_token: staff })).today_free, 1);
  await fourWeeks();
  assert.deepEqual([(await me(vic)).comeback, (await me(uma)).comeback], [true, false], 'Uma war noch nie da');
  const solo = await call('leave', { p_token: vic });
  s = await buy(vic);
  assert.deepEqual([s.stamps.length, s.stamps.at(-1).bonus, s.comeback], [solo.stamps.length + 2, true, false]);
  assert.equal((await buy(vic)).stamps.length, solo.stamps.length + 3);

  await ask(uma);
  const [open] = (await call('staff_state', { p_token: staff })).requests;
  assert.deepEqual([open.name, open.coffees, open.invited_by], ['Uma', 0, null]);
  await decide(true);

  // Passwörter
  const zoe = await reg('Zoë Ünal');
  await fails(call('change_password', { p_token: zoe, p_old: 'falsch', p_new: 'neues123' }), 'password_wrong');
  await call('change_password', { p_token: zoe, p_old: 'geheim1', p_new: 'neues123' });
  await call('login', { p_name: 'zoë ünal', p_password: 'neues123' });
  const reset = await call('staff_reset_password', { p_token: staff, p_name: 'Zoë Ünal' });
  await fails(me(zoe), 'session');
  const again = (await call('login', { p_name: 'Zoë Ünal', p_password: reset.password })).token;
  await fails(call('staff_reset_password', { p_token: staff, p_name: 'Niemand' }), 'name_unknown');

  // Löschen: Stempel in der Gruppe bleiben, Konto ist weg
  await newVisit();
  await ask(tom);
  await call('delete_account', { p_token: tom });
  await fails(me(tom), 'session');
  s = await me(lena);
  assert.deepEqual([s.stamps.length, s.stamps[0].name, s.members.length], [2, null, 5]);
  await call('delete_account', { p_token: again });
  const end = await call('staff_state', { p_token: staff });
  assert.deepEqual([end.requests.length, end.today_free, end.customers], [0, 0, 14]);
  await call('logout', { p_token: lena });
  await fails(me(lena), 'session');
}

test('Demo', () => {
  const call = demoCall(memory());
  return scenario(call, DEMO_STAFF_PASSWORD, () => call('demo_new_visit'), () => call('demo_four_weeks'));
});

test('supabase.sql', { skip: !process.env.DATABASE_URL && 'DATABASE_URL fehlt' }, async () => {
  const { default: pg } = await import('pg');
  const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
  try {
    await pool.query(`do $$ begin create role anon; exception when duplicate_object then null; end $$`);
    const sql = readFileSync(new URL('../supabase.sql', import.meta.url), 'utf8');
    const password = (await pool.query(sql)).at(-1).rows[0].theken_passwort;
    assert.match(password, /^[a-z0-9]{10}$/);
    assert.match((await pool.query(sql)).at(-1).rows[0].theken_passwort, /schon eingerichtet/);

    // Wie die Webseite: nur als Rolle "anon", nur über die Funktionen
    const call = async (fn, args = {}) => {
      const keys = Object.keys(args), c = await pool.connect();
      try {
        await c.query('begin; set local role anon');
        const { rows } = await c.query(
          `select public.kaffee_${fn}(${keys.map((k, i) => `${k} => $${i + 1}`).join(', ')}) as r`, keys.map((k) => args[k]));
        await c.query('commit');
        if (rows[0].r.error) throw new ApiError(rows[0].r.error);
        return rows[0].r;
      } catch (e) {
        await c.query('rollback');
        throw e instanceof ApiError ? e : new ApiError(e.message);
      } finally { c.release(); }
    };
    // Neuer Besuch: 3 Stunden vergehen lassen
    await scenario(call, password, () => pool.query(`update kaffee.requests set decided_at = decided_at - interval '3 hours'
      where kind = 'stamp'`), () => pool.query(`update kaffee.requests set decided_at = decided_at - interval '29 days'`));

    // Sperre nach 8 falschen Passwörtern
    for (let i = 0; i < 8; i++) await fails(call('login', { p_name: 'Ada', p_password: 'falsch!' }), 'login_wrong');
    await fails(call('login', { p_name: 'Ada', p_password: 'geheim1' }), 'login_locked');

    // Tabellen und interne Funktionen sind für die Webseite tabu
    for (const q of ['select * from kaffee.members', 'select kaffee.new_staff_password()', 'select kaffee.new_session(null)']) {
      const c = await pool.connect();
      try {
        await c.query('begin; set local role anon');
        await assert.rejects(c.query(q), /permission denied/);
      } finally { await c.query('rollback'); c.release(); }
    }

    // Gleichzeitig: 12 Doppelklicks ergeben eine Anfrage, doppeltes Bestätigen einen Stempel
    const staff = (await call('staff_login', { p_password: password })).token;
    const { chip_code } = await call('staff_state', { p_token: staff });
    const { token } = await call('register', { p_name: 'Race', p_password: 'geheim1', p_chip: chip_code });
    const ok = (rs) => rs.filter((r) => r.status === 'fulfilled').length;
    assert.equal(ok(await Promise.allSettled(Array.from({ length: 12 }, () =>
      call('request', { p_token: token, p_kind: 'stamp', p_chip: chip_code })))), 1);
    const [{ id }] = (await call('staff_state', { p_token: staff })).requests;
    assert.equal(ok(await Promise.allSettled(Array.from({ length: 12 }, () =>
      call('staff_decide', { p_token: staff, p_id: id, p_ok: true })))), 1);
    assert.equal((await call('me', { p_token: token })).stamps.length, 1);
  } finally { await pool.end(); }
});
