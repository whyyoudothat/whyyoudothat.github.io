// Eine Schnittstelle, zwei Varianten: Supabase (echt) und Demo (nur dieser Browser).
// Beide kennen dieselben Funktionen: call('me', { p_token }) usw.

export class ApiError extends Error {
  constructor(code) { super(code); this.code = code; }
}

const TEXTS = {
  session: 'Bitte melde dich neu an.',
  name_invalid: 'Der Name braucht 2 bis 20 Zeichen.',
  name_taken: 'Diesen Namen gibt es schon. Häng zum Beispiel eine Zahl an.',
  password_length: 'Das Passwort braucht mindestens 6 Zeichen.',
  password_wrong: 'Das Passwort stimmt nicht.',
  login_wrong: 'Name oder Passwort stimmt nicht.',
  login_locked: 'Zu viele Versuche. Probier es in 10 Minuten nochmal.',
  invite_invalid: 'Dieser Einladungslink gilt nicht mehr. Lass dir einen neuen schicken.',
  card_full: 'Diese Karte ist schon voll besetzt.',
  already_pending: 'Du hast schon eine offene Anfrage an der Theke.',
  chip_invalid: 'Halte dein Handy nochmal an den Chip oder scanne den QR-Code an der Theke.',
  one_per_visit: 'Du hast schon gestempelt. Bis zum nächsten Mal!',
  no_reward: 'Auf dieser Karte ist kein Gratis-Kaffee mehr offen.',
  gone: 'Diese Anfrage ist nicht mehr offen.',
  name_unknown: 'Diesen Namen gibt es nicht.',
  network: 'Keine Verbindung. Prüf dein Internet und probier es nochmal.',
};
export const errorText = (e) => TEXTS[e?.code] ?? 'Das hat nicht geklappt. Probier es nochmal.';

export function createApi(config) {
  // Mit ?demo in der Adresse bleibt der Tab in der Demo, auch wenn die echte Datenbank verbunden ist.
  if (new URLSearchParams(location.search).has('demo')) sessionStorage.setItem('kaffee-demo', '1');
  return config.supabaseUrl && config.supabaseKey && !sessionStorage.getItem('kaffee-demo')
    ? { demo: false, call: supabaseCall(config) }
    : { demo: true, call: demoCall(globalThis.localStorage) };
}

export function supabaseCall({ supabaseUrl, supabaseKey }) {
  const base = supabaseUrl.replace(/\/+$/, '');
  return async (fn, args = {}) => {
    let res, body;
    try {
      res = await fetch(`${base}/rest/v1/rpc/kaffee_${fn}`, {
        method: 'POST',
        headers: { apikey: supabaseKey, 'Content-Type': 'application/json' },
        body: JSON.stringify(args),
      });
      body = await res.json();
    } catch {
      throw new ApiError('network');
    }
    if (!res.ok) {
      console.error(`kaffee_${fn}`, body);
      throw new ApiError(body?.message ?? 'unknown');
    }
    if (body?.error) throw new ApiError(body.error);
    return body;
  };
}

// ---------------------------------------------------------------- Demo
// Bildet die Regeln aus supabase.sql nach. test/api.test.mjs prüft beide mit demselben Ablauf.

export const DEMO_STAFF_PASSWORD = 'demo';
export const DEMO_CHIP = 'demo';
const OPEN_MS = 10 * 60_000;
const MAX_MEMBERS = 6, BONUS_MAX = 5, VISIT_HOURS = 3, VISIT_MS = VISIT_HOURS * 3600_000, COMEBACK_MS = 28 * 86400_000;

export function demoCall(storage) {
  const KEY = 'kaffee-demo-db3';
  let db;
  const id = () => ++db.seq;
  const code = (n) => Array.from(crypto.getRandomValues(new Uint8Array(n)),
    (b) => 'abcdefghjkmnpqrstuvwxyz23456789'[b % 31]).join('');
  const hash = async (s) => Array.from(
    new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(s))),
    (b) => b.toString(16).padStart(2, '0')).join('');
  const fail = (c) => { throw new ApiError(c); };
  const clean = (s) => (s ?? '').trim().replace(/\s+/g, ' ');
  const byName = (n) => db.members.find((m) => m.name.toLowerCase() === clean(n).toLowerCase());
  const card = (cid) => db.cards.find((c) => c.id === cid);
  const crew = (cid) => db.members.filter((m) => m.card === cid);
  const isOpen = (r) => r.status === 'pending' && r.at > Date.now() - OPEN_MS;
  const session = (member) => { const t = code(24); db.sessions[t] = member; return { token: t }; };
  const auth = (t) => db.members.find((m) => m.id === db.sessions[t]) ?? fail('session');
  const staff = (t) => { if (db.sessions[t] !== 'staff') fail('session'); };
  const checkPassword = (p) => { if ((p ?? '').length < 6) fail('password_length'); };
  const checkChip = (c) => { if (c !== DEMO_CHIP) fail('chip_invalid'); };
  const stamped = (m) => db.requests.some((r) => r.member === m.id && r.kind === 'stamp' && r.status === 'ok'
    && !r.oldVisit && r.decided > Date.now() - VISIT_MS);
  const comeback = (m) => {
    const last = db.requests.filter((r) => r.member === m.id && r.kind === 'stamp' && r.status === 'ok').pop();
    return !!last && last.decided < Date.now() - COMEBACK_MS;
  };
  const byInvite = (c) => db.members.find((m) => m.invite === c);
  const newCard = () => { const c = { id: id(), rewards: 0 }; db.cards.push(c); return c; };
  const today = (r) => r.status === 'ok' && new Date(r.decided).toDateString() === new Date().toDateString();

  function settle(cid) {
    for (;;) {
      const s = db.stamps.filter((x) => x.card === cid);
      if (s.length < 10) return;
      const used = new Set(s.slice(0, 10));
      db.stamps = db.stamps.filter((x) => !used.has(x));
      card(cid).rewards++;
    }
  }
  function move(m, target) {
    const old = m.card;
    if (crew(target).length >= MAX_MEMBERS) fail('card_full');
    m.card = target;
    for (const s of db.stamps) if (s.member === m.id) s.card = target;
    if (!crew(old).length) {
      for (const s of db.stamps) if (s.card === old) s.card = target;
      card(target).rewards += card(old).rewards;
      db.cards = db.cards.filter((c) => c.id !== old);
    }
    settle(target);
  }
  function fulfil(r) {
    const m = db.members.find((x) => x.id === r.member) ?? fail('gone');
    if (r.kind === 'stamp') {
      db.stamps.push({ card: m.card, member: m.id });
      if (comeback(m)) db.stamps.push({ card: m.card, member: m.id, bonus: true });
      const inviter = ++m.coffees === 2 && db.members.find((x) => x.id === m.invitedBy);
      if (inviter) {
        db.stamps.push({ card: m.card, member: m.id, bonus: true });
        if (inviter.bonus < BONUS_MAX) {
          db.stamps.push({ card: inviter.card, member: inviter.id, bonus: true });
          inviter.bonus++;
          settle(inviter.card);
        }
      }
      settle(m.card);
    } else {
      if (card(m.card).rewards < 1) fail('no_reward');
      card(m.card).rewards--;
    }
    r.status = 'ok'; r.decided = Date.now();
  }
  const friendsOf = (m) => db.members.filter((x) => x.invitedBy === m.id);
  const ball = (m) => friendsOf(m).flatMap((f) => [f, ...ball(f)]);
  const nameOf = (mid) => db.members.find((x) => x.id === mid)?.name ?? null;

  function state(m) {
    const c = card(m.card), mine = db.requests.filter((r) => r.member === m.id);
    const pending = mine.filter(isOpen).pop(), last = mine.filter((r) => r.status === 'ok' || r.status === 'no').pop();
    return {
      name: m.name, rewards: c.rewards, invite_code: m.invite, coffees: m.coffees, invited_by: nameOf(m.invitedBy),
      snowball: { friends: friendsOf(m).length, total: ball(m).length,
        waiting: friendsOf(m).filter((f) => f.coffees < 2).length, bonus_left: Math.max(BONUS_MAX - m.bonus, 0) },
      max_members: MAX_MEMBERS, stamped: stamped(m), visit_hours: VISIT_HOURS, comeback: comeback(m),
      stamps: db.stamps.filter((s) => s.card === c.id).map((s) => ({
        name: nameOf(s.member), me: s.member === m.id, bonus: !!s.bonus })),
      members: crew(c.id).sort((a, b) => (b === m) - (a === m) || a.id - b.id).map((x) => ({
        name: x.name, me: x === m, stamps: db.stamps.filter((s) => s.member === x.id).length })),
      pending: pending ? { id: pending.id, kind: pending.kind } : null,
      last: last ? { id: last.id, kind: last.kind, status: last.status } : null,
    };
  }
  function staffState() {
    const done = db.requests.filter(today);
    return {
      chip_code: DEMO_CHIP,
      requests: db.requests.filter(isOpen).map((r) => ({
        id: r.id, name: nameOf(r.member), kind: r.kind, ...(({ coffees, invitedBy }) => ({
          coffees, invited_by: nameOf(invitedBy) }))(db.members.find((m) => m.id === r.member)) })),
      today: done.filter((r) => r.kind === 'stamp').length,
      today_free: done.filter((r) => r.kind === 'redeem').length,
      customers: db.members.length,
    };
  }

  const fns = {
    register({ p_name, hashed, p_password, p_chip, p_invite }) {
      checkChip(p_chip);
      const name = clean(p_name);
      if (name.length < 2 || name.length > 20 || /[<>\p{Cc}]/u.test(name)) fail('name_invalid');
      checkPassword(p_password);
      if (byName(name)) fail('name_taken');
      const m = { id: id(), name, password: hashed, card: newCard().id, invite: code(10), coffees: 0, bonus: 0 };
      const inviter = byInvite(p_invite);
      db.members.push(m);
      if (inviter) {
        m.invitedBy = inviter.id;
        if (crew(inviter.card).length < MAX_MEMBERS) move(m, inviter.card);
      }
      return session(m.id);
    },
    login({ p_name, hashed }) {
      const m = byName(p_name);
      return m && m.password === hashed ? session(m.id) : fail('login_wrong');
    },
    logout({ p_token }) { delete db.sessions[p_token]; return {}; },
    me({ p_token }) { return state(auth(p_token)); },
    invite_info({ p_code }) {
      const from = byInvite(p_code) ?? fail('invite_invalid'), all = crew(from.card);
      return { from: from.name, names: all.map((m) => m.name), full: all.length >= MAX_MEMBERS };
    },
    join({ p_token, p_code }) {
      const m = auth(p_token), target = (byInvite(p_code) ?? fail('invite_invalid')).card;
      if (target !== m.card) move(m, target);
      return state(m);
    },
    leave({ p_token }) {
      const m = auth(p_token);
      if (crew(m.card).length > 1) move(m, newCard().id);
      return state(m);
    },
    request({ p_token, p_kind, p_chip }) {
      const m = auth(p_token);
      checkChip(p_chip);
      if (db.requests.some((r) => r.member === m.id && isOpen(r))) fail('already_pending');
      if (p_kind === 'stamp') { if (stamped(m)) fail('one_per_visit'); }
      else if (p_kind !== 'redeem') fail('kind_invalid');
      else if (card(m.card).rewards < 1) fail('no_reward');
      db.requests.push({ id: id(), member: m.id, kind: p_kind, status: 'pending', at: Date.now() });
      return state(m);
    },
    cancel({ p_token }) {
      const m = auth(p_token);
      for (const r of db.requests) if (r.member === m.id && r.status === 'pending') r.status = 'cancelled';
      return state(m);
    },
    change_password({ p_token, hashedOld, hashedNew, p_new }) {
      const m = auth(p_token);
      if (m.password !== hashedOld) fail('password_wrong');
      checkPassword(p_new);
      m.password = hashedNew;
      for (const t in db.sessions) if (db.sessions[t] === m.id && t !== p_token) delete db.sessions[t];
      return {};
    },
    delete_account({ p_token }) {
      const m = auth(p_token);
      db.requests = db.requests.filter((r) => r.member !== m.id || r.status === 'ok');
      db.members = db.members.filter((x) => x !== m);
      if (crew(m.card).length) { for (const s of db.stamps) if (s.member === m.id) s.member = null; }
      else {
        db.stamps = db.stamps.filter((s) => s.card !== m.card);
        db.cards = db.cards.filter((c) => c.id !== m.card);
      }
      for (const t in db.sessions) if (db.sessions[t] === m.id) delete db.sessions[t];
      return {};
    },
    staff_login({ p_password }) { return p_password === DEMO_STAFF_PASSWORD ? session('staff') : fail('password_wrong'); },
    staff_state({ p_token }) { staff(p_token); return staffState(); },
    staff_decide({ p_token, p_id, p_ok }) {
      staff(p_token);
      const r = db.requests.find((x) => x.id === p_id && isOpen(x)) ?? fail('gone');
      if (p_ok) fulfil(r); else { r.status = 'no'; r.decided = Date.now(); }
      return staffState();
    },
    staff_reset_password({ p_token, p_name, p_new, hashedNew }) {
      staff(p_token);
      const m = byName(p_name) ?? fail('name_unknown');
      m.password = hashedNew;
      for (const t in db.sessions) if (db.sessions[t] === m.id) delete db.sessions[t];
      return { name: m.name, password: p_new };
    },
  };

  // Nur zum Vorführen, gibt es in der echten Datenbank nicht.
  Object.assign(fns, {
    demo_new_visit() { for (const r of db.requests) r.oldVisit = true; return {}; },
    demo_four_weeks() { for (const r of db.requests) { r.at -= COMEBACK_MS + 1; if (r.decided) r.decided -= COMEBACK_MS + 1; } return {}; },
    demo_fill({ p_token }) {
      const m = auth(p_token);
      while (db.stamps.filter((s) => s.card === m.card).length < 9) db.stamps.push({ card: m.card, member: m.id });
      return state(m);
    },
    // Jemand aus dem Schneeball bringt eine neue Person mit, die gleich zweimal Kaffee trinkt.
    demo_friend({ p_token }) {
      const m = auth(p_token), circle = [m, ...ball(m)];
      const from = circle[friendsOf(m).length < 2 ? 0 : Math.floor(Math.random() * circle.length)];
      const names = ['Giulia', 'Marco', 'Sofia', 'Luca', 'Elif', 'Jonas', 'Mia', 'Paul', 'Chiara', 'Emre', 'Nina', 'Ben'];
      let name = names[db.members.length % names.length];
      for (let i = 2; byName(name); i++) name = `${names[db.members.length % names.length]}${i}`;
      const f = { id: id(), name, password: '', card: newCard().id, invite: code(10), coffees: 0, bonus: 0, invitedBy: from.id };
      db.members.push(f);
      if (crew(from.card).length < MAX_MEMBERS) move(f, from.card);
      for (let i = 0; i < 2; i++) fulfil({ member: f.id, kind: 'stamp' });
      return state(m);
    },
  });

  return async (fn, args = {}) => {
    const a = { ...args };
    if (fn === 'staff_reset_password') a.p_new = code(8);
    if (a.p_password) a.hashed = await hash(a.p_password);
    if (a.p_old) a.hashedOld = await hash(a.p_old);
    if (a.p_new) a.hashedNew = await hash(a.p_new);
    // Ab hier ohne await, damit zwei Tabs sich nicht gegenseitig überschreiben.
    db = JSON.parse(storage.getItem(KEY) ?? 'null')
      ?? { seq: 0, cards: [], members: [], stamps: [], requests: [], sessions: {} };
    const result = fns[fn](a);
    storage.setItem(KEY, JSON.stringify(db));
    return result;
  };
}
