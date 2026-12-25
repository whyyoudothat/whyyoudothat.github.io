import config from './config.js';
import { createApi, errorText } from './api.js';
import { $, el, toast, cup, initials, copy } from './ui.js';

const api = createApi(config);
const TOKEN = 'kaffee-token', CHIP = 'kaffee-chip', INVITE = 'kaffee-einladung';
const CHIP_MS = 30 * 60_000;  // so lange bleibt die Seite nach einem Scan offen

let token = localStorage.getItem(TOKEN);
let state = null;       // letzter Stand vom Server
let invite = null;      // { code, names, full }
let registering = true;
let waitingFor = null;  // id der offenen Anfrage
let poll;

// Chip-Code und Einladung merken und aus der Adresse nehmen, damit sie nicht im Lesezeichen landen.
const params = new URLSearchParams(location.search);
const scanned = params.has('chip');
if (scanned) localStorage.setItem(CHIP, JSON.stringify({ code: params.get('chip'), at: Date.now() }));
if (params.has('einladung')) localStorage.setItem(INVITE, params.get('einladung'));
if (params.size) history.replaceState(null, '', location.pathname);

const chip = () => {
  const c = JSON.parse(localStorage.getItem(CHIP) ?? 'null');
  return c && Date.now() - c.at < CHIP_MS ? c.code : null;
};

async function call(fn, args) {
  try {
    return await api.call(fn, { p_token: token, ...args });
  } catch (e) {
    if (e.code === 'session') signOut();
    if (e.code === 'chip_invalid') localStorage.removeItem(CHIP);
    throw e;
  }
}

// Knopf sperren, solange die Anfrage läuft, und Fehler anzeigen.
function onClick(id, action) {
  $(id).addEventListener('click', async () => {
    $(id).disabled = true;
    try { await action(); } catch (e) { toast(errorText(e)); if (token) refresh(); }
    finally { $(id).disabled = false; }
  });
}

function signOut() {
  localStorage.removeItem(TOKEN);
  token = null; state = null; waitingFor = null;
  render();
}

function update(next) {
  const before = state;
  state = next;
  if (state.pending) waitingFor = state.pending.id;
  else if (waitingFor) {
    if (state.last?.id === waitingFor) announce(state.last);
    waitingFor = null;
  }
  render(before);
  clearTimeout(poll);
  if (state.pending) poll = setTimeout(refresh, 2000);
}

function announce(done) {
  navigator.vibrate?.(done.status === 'ok' ? [60, 60, 120] : 200);
  if (done.status === 'no') toast('Die Theke hat das nicht bestätigt. Frag kurz nach.');
  else toast(done.kind === 'redeem' ? 'Bestätigt. Lass dir deinen Gratis-Kaffee schmecken!' : 'Gestempelt!');
}

async function refresh() {
  if (!token) return;
  try { update(await call('me')); }
  catch (e) {
    if (e.code !== 'network') return toast(errorText(e));
    if (!state) toast(errorText(e));
    clearTimeout(poll);
    poll = setTimeout(refresh, 5000);
  }
}

// ---------------------------------------------------------------- Anzeige

function render(before) {
  const on = !!state, others = state?.members.filter((m) => !m.me) ?? [];
  const foreign = invite && invite.code !== state?.invite_code;

  // Tür: ohne frischen Chip-Scan ist alles zu (eine offene Anfrage darf man noch abwarten)
  const open = !!chip() || !!state?.pending;
  $('gate').hidden = open;
  $('card').hidden = !open;
  $('gate-invite').hidden = !foreign || invite.full;
  if (invite) $('gate-invite').textContent = `Du bist eingeladen, mit ${invite.names.join(', ')} eine Karte zu füllen. Die Einladung ist auf diesem Handy gemerkt.`;
  $('demo-fill').hidden = !on || !open;

  // Karte
  const stamps = state?.stamps ?? [], had = before ? before.stamps.length : stamps.length;
  const isNew = (i) => before && (state.rewards > before.rewards || i >= had);
  $('slots').replaceChildren(...Array.from({ length: 10 }, (_, i) => {
    const s = stamps[i];
    const c = s ? cup(initials(s.name), s.me ? 'mine' : 'theirs') : cup(i + 1, 'free');
    if (s && isNew(i)) c.classList.add('new');
    return el('li', { ariaLabel: s ? `Kaffee ${i + 1}, ${s.me ? 'von dir' : `von ${s.name ?? 'früher'}`}` : `Platz ${i + 1}, noch frei` }, c);
  }));
  $('card-title').textContent = others.length ? 'Eure Karte' : 'Deine Karte';
  $('count').textContent = `${stamps.length} von 10`;
  const n = state?.rewards ?? 0, left = 10 - stamps.length;
  $('coupon').classList.toggle('won', n > 0);
  $('coupon-text').textContent = n > 1 ? `${n} Kaffees gratis!` : n === 1 ? '1 Kaffee gratis!'
    : on && stamps.length ? `Noch ${left}, dann ist einer gratis` : 'Der 11. ist gratis';
  $('redeem').hidden = !n || !!state.pending;

  // Aktion
  $('act').hidden = !on || !open;
  if (on) {
    const p = state.pending;
    $('act-wait').hidden = !p;
    $('act-buy').hidden = !!p || state.stamped;
    $('act-done').hidden = !!p || !state.stamped;
    if (p) $('wait-title').textContent = p.kind === 'redeem' ? 'Gratis-Kaffee: wartet auf die Theke'
      : 'Dein Kaffee: wartet auf die Theke';
  }

  // Einladung
  $('invite').hidden = !(on && foreign && open);
  if (on && foreign) {
    const who = invite.names.join(', ');
    $('invite-title').textContent = `Mit ${who} sammeln?`;
    $('invite-text').textContent = invite.full ? 'Diese Karte ist leider schon voll besetzt.'
      : others.length ? 'Du verlässt dafür deine jetzige Gruppe. Deine eigenen Stempel kommen mit, offene Gratis-Kaffees bleiben dort.'
        : 'Ihr füllt dann eine gemeinsame Karte. Deine Stempel und Gratis-Kaffees kommen mit.';
    $('invite-yes').hidden = invite.full;
  }

  // Anmelden
  $('auth').hidden = on || !!token || !open;
  $('auth-title').textContent = registering ? 'Karte anlegen' : 'Anmelden';
  $('auth-text').hidden = !invite;
  if (invite) $('auth-text').textContent = invite.full
    ? `Die Karte von ${invite.names.join(', ')} ist leider schon voll besetzt. Du kannst eine eigene anfangen.`
    : `Danach sammelst du zusammen mit ${invite.names.join(', ')}.`;
  $('auth-hint').hidden = !registering;
  $('auth-submit').textContent = registering ? 'Karte anlegen' : 'Anmelden';
  $('auth-switch').textContent = registering ? 'Ich habe schon eine Karte' : 'Neu hier? Karte anlegen';
  $('auth-form').password.autocomplete = registering ? 'new-password' : 'current-password';

  // Freunde und Konto
  $('friends').hidden = $('account').hidden = !on || !open;
  if (on) {
    const room = state.max_members - state.members.length;
    $('friends-text').textContent = others.length
      ? 'Alle Kaffees landen auf eurer Karte. Den Gratis-Kaffee kann jeder von euch einlösen, also sprecht euch ab.'
      : `Zusammen geht’s schneller: Lade bis zu ${room} Freunde ein und füllt eine Karte gemeinsam. Deine Stempel behältst du.`;
    $('members').hidden = !others.length;
    $('members').replaceChildren(...state.members.map((m) => el('li', {},
      cup(initials(m.name), m.me ? 'mine' : 'theirs'),
      el('span', { textContent: m.me ? `${m.name} (du)` : m.name }),
      el('span', { className: 'num', textContent: `${m.stamps} Stempel` }))));
    $('share').hidden = room < 1;
    $('leave').hidden = !others.length;
    $('pw-form').username.value = state.name;
  }
}

// ---------------------------------------------------------------- Aktionen

onClick('buy', async () => update(await call('request', { p_kind: 'stamp', p_chip: chip() })));
onClick('redeem', async () => {
  update(await call('request', { p_kind: 'redeem', p_chip: chip() }));
  $('act').scrollIntoView({ block: 'center', behavior: 'smooth' });
});
onClick('cancel', async () => { waitingFor = null; update(await call('cancel')); });

onClick('share', async () => {
  const url = `${location.origin}${location.pathname}?einladung=${state.invite_code}`;
  const text = `Sammel mit mir Kaffee-Stempel (${config.cafeName}): zehn trinken, der elfte ist gratis.`;
  if (navigator.share) {
    try { return await navigator.share({ text, url }); }
    catch (e) { if (e.name === 'AbortError') return; }
  }
  if (await copy(url)) toast('Einladungslink kopiert. Schick ihn deinen Freunden.');
});
onClick('leave', async () => {
  if (!confirm('Karte verlassen? Deine eigenen Stempel nimmst du mit, offene Gratis-Kaffees bleiben bei der Gruppe.')) return;
  update(await call('leave'));
});

function forgetInvite() { invite = null; localStorage.removeItem(INVITE); }
onClick('invite-yes', async () => {
  const next = await call('join', { p_code: invite.code });
  forgetInvite();
  update(next);
  toast('Ihr sammelt jetzt zusammen.');
});
$('invite-no').addEventListener('click', () => { forgetInvite(); render(); });

$('auth-switch').addEventListener('click', () => { registering = !registering; $('auth-error').textContent = ''; render(); });
$('auth-form').addEventListener('submit', async (ev) => {
  ev.preventDefault();
  const form = ev.target, isNew = registering;
  $('auth-error').textContent = '';
  $('auth-submit').disabled = true;
  try {
    const r = await api.call(isNew ? 'register' : 'login', { p_name: form.name.value, p_password: form.password.value, ...(isNew && { p_chip: chip() }) });
    token = r.token;
    localStorage.setItem(TOKEN, token);
    form.reset();
    // Wer über eine Einladung neu dazukommt, ist direkt mit auf der Karte.
    if (isNew && invite && !invite.full) {
      try { await call('join', { p_code: invite.code }); } catch (e) { toast(errorText(e)); }
      forgetInvite();
    }
    await refresh();
  } catch (e) {
    if (e.code === 'chip_invalid') { localStorage.removeItem(CHIP); render(); toast(errorText(e)); }
    else $('auth-error').textContent = errorText(e);
  } finally {
    $('auth-submit').disabled = false;
  }
});

$('pw-form').addEventListener('submit', async (ev) => {
  ev.preventDefault();
  const form = ev.target;
  try {
    await call('change_password', { p_old: form.old.value, p_new: form.new.value });
    form.reset();
    toast('Passwort geändert.');
  } catch (e) { toast(errorText(e)); }
});
onClick('logout', async () => { await call('logout'); signOut(); });
onClick('delete', async () => {
  if (!confirm('Konto wirklich löschen? Das lässt sich nicht rückgängig machen. Sammelst du allein, sind auch deine Stempel und Gratis-Kaffees weg.')) return;
  await call('delete_account');
  signOut();
  toast('Dein Konto ist gelöscht.');
});

// ---------------------------------------------------------------- Start

$('demo').hidden = !api.demo;
if (config.operator) { $('operator').textContent = `Verantwortlich: ${config.operator}`; $('operator').hidden = false; }
if (config.imprintUrl) { $('imprint').href = config.imprintUrl; $('imprint').hidden = false; }
if (config.address) { $('gate-address').textContent = config.address; $('gate-address').hidden = false; }
document.addEventListener('visibilitychange', () => { if (!document.hidden) { render(state); refresh(); } });
setInterval(() => { if (!chip() && $('gate').hidden) render(state); }, 30_000);

// In der Demo zählt jeder nachgespielte Scan als neuer Besuch.
if (api.demo && scanned) await api.call('demo_new_visit');
$('demo-fill').addEventListener('click', async (ev) => { ev.preventDefault(); update(await call('demo_fill')); });

render();
refresh();
const code = localStorage.getItem(INVITE);
if (code) {
  api.call('invite_info', { p_code: code })
    .then((info) => { invite = { code, ...info }; render(); })
    .catch((e) => { if (e.code === 'invite_invalid') localStorage.removeItem(INVITE); toast(errorText(e)); });
}
