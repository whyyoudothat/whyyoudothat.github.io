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
  chip_invalid: 'Halte dein Handy nochmal an den Chip an der Theke.',
  too_soon: 'Du hast gerade erst gestempelt. Warte ein paar Minuten.',
  day_limit: 'Für heute ist das Stempel-Limit erreicht.',
  no_reward: 'Auf dieser Karte ist kein Gratis-Kaffee mehr offen.',
  gone: 'Diese Anfrage ist nicht mehr offen.',
  name_unknown: 'Diesen Namen gibt es nicht.',
  network: 'Keine Verbindung. Prüf dein Internet und probier es nochmal.',
};
export const errorText = (e) => TEXTS[e?.code] ?? 'Das hat nicht geklappt. Probier es nochmal.';

export function createApi(config) {
  return config.supabaseUrl && config.supabaseKey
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
const MAX_MEMBERS = 6, WAIT_MS = 10 * 60_000, PER_DAY = 5;

export function demoCall(storage) {
  const KEY = 'kaffee-demo-db';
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
  const newCard = () => { const c = { id: id(), invite: code(10), rewards: 0 }; db.cards.push(c); return c; };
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
    if (crew(old).length) card(old).invite = code(10);
    else {
      for (const s of db.stamps) if (s.card === old) s.card = target;
      card(target).rewards += card(old).rewards;
      db.cards = db.cards.filter((c) => c.id !== old);
    }
    settle(target);
  }
  function fulfil(r) {
    const m = db.members.find((x) => x.id === r.member) ?? fail('gone');
    if (r.kind === 'stamp') {
      for (let i = 0; i < r.qty; i++) db.stamps.push({ card: m.card, member: m.id });
      settle(m.card);
    } else {
      if (card(m.card).rewards < 1) fail('no_reward');
      card(m.card).rewards--;
    }
    r.status = 'ok'; r.decided = Date.now();
  }
  function state(m) {
    const c = card(m.card), mine = db.requests.filter((r) => r.member === m.id);
    const pending = mine.findLast(isOpen), last = mine.findLast((r) => r.status === 'ok' || r.status === 'no');
    return {
      name: m.name, rewards: c.rewards, invite_code: c.invite, max_members: MAX_MEMBERS,
      stamps: db.stamps.filter((s) => s.card === c.id).map((s) => ({
        name: db.members.find((x) => x.id === s.member)?.name ?? null, me: s.member === m.id })),
      members: crew(c.id).sort((a, b) => (b === m) - (a === m) || a.id - b.id).map((x) => ({
        name: x.name, me: x === m, stamps: db.stamps.filter((s) => s.member === x.id).length })),
      pending: pending ? { id: pending.id, kind: pending.kind, qty: pending.qty } : null,
      last: last ? { id: last.id, kind: last.kind, qty: last.qty, status: last.status } : null,
    };
  }
  function staffState() {
    const done = db.requests.filter(today);
    return {
      auto: db.auto, chip_code: DEMO_CHIP,
      requests: db.requests.filter(isOpen).map((r) => ({
        id: r.id, name: db.members.find((m) => m.id === r.member).name, kind: r.kind, qty: r.qty })),
      today: done.filter((r) => r.kind === 'stamp').reduce((n, r) => n + r.qty, 0),
      today_free: done.filter((r) => r.kind === 'redeem').length,
      customers: db.members.length,
    };
  }

  const fns = {
    register({ p_name, hashed, p_password }) {
      const name = clean(p_name);
      if (name.length < 2 || name.length > 20 || /[<>\p{Cc}]/u.test(name)) fail('name_invalid');
      checkPassword(p_password);
      if (byName(name)) fail('name_taken');
      const m = { id: id(), name, password: hashed, card: newCard().id };
      db.members.push(m);
      return session(m.id);
    },
    login({ p_name, hashed }) {
      const m = byName(p_name);
      return m && m.password === hashed ? session(m.id) : fail('login_wrong');
    },
    logout({ p_token }) { delete db.sessions[p_token]; return {}; },
    me({ p_token }) { return state(auth(p_token)); },
    invite_info({ p_code }) {
      const c = db.cards.find((x) => x.invite === p_code) ?? fail('invite_invalid');
      return { names: crew(c.id).map((m) => m.name), full: crew(c.id).length >= MAX_MEMBERS };
    },
    join({ p_token, p_code }) {
      const m = auth(p_token), c = db.cards.find((x) => x.invite === p_code) ?? fail('invite_invalid');
      if (c.id !== m.card) move(m, c.id);
      return state(m);
    },
    leave({ p_token }) {
      const m = auth(p_token);
      if (crew(m.card).length > 1) move(m, newCard().id);
      return state(m);
    },
    request({ p_token, p_kind, p_qty, p_chip }) {
      const m = auth(p_token), mine = db.requests.filter((r) => r.member === m.id);
      if (mine.some(isOpen)) fail('already_pending');
      if (p_kind === 'stamp') {
        if (p_chip !== DEMO_CHIP) fail('chip_invalid');
        if (!(p_qty >= 1 && p_qty <= 5)) fail('qty_invalid');
        if (db.auto) {
          const ok = mine.filter((r) => r.kind === 'stamp' && r.status === 'ok');
          if (ok.some((r) => r.decided > Date.now() - WAIT_MS)) fail('too_soon');
          if (ok.filter(today).reduce((n, r) => n + r.qty, 0) + p_qty > PER_DAY) fail('day_limit');
        }
      } else if (p_kind !== 'redeem') fail('kind_invalid');
      else if (card(m.card).rewards < 1) fail('no_reward');
      const r = { id: id(), member: m.id, kind: p_kind, qty: p_kind === 'stamp' ? p_qty : 1, status: 'pending', at: Date.now() };
      db.requests.push(r);
      if (p_kind === 'stamp' && db.auto) fulfil(r);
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
    staff_auto({ p_token, p_auto }) { staff(p_token); db.auto = !!p_auto; return staffState(); },
    staff_reset_password({ p_token, p_name, p_new, hashedNew }) {
      staff(p_token);
      const m = byName(p_name) ?? fail('name_unknown');
      m.password = hashedNew;
      for (const t in db.sessions) if (db.sessions[t] === m.id) delete db.sessions[t];
      return { name: m.name, password: p_new };
    },
  };

  return async (fn, args = {}) => {
    const a = { ...args };
    if (fn === 'staff_reset_password') a.p_new = code(8);
    if (a.p_password) a.hashed = await hash(a.p_password);
    if (a.p_old) a.hashedOld = await hash(a.p_old);
    if (a.p_new) a.hashedNew = await hash(a.p_new);
    // Ab hier ohne await, damit zwei Tabs sich nicht gegenseitig überschreiben.
    db = JSON.parse(storage.getItem(KEY) ?? 'null')
      ?? { seq: 0, auto: false, cards: [], members: [], stamps: [], requests: [], sessions: {} };
    const result = fns[fn](a);
    storage.setItem(KEY, JSON.stringify(db));
    return result;
  };
}
