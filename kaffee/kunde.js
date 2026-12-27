import config from './config.js';
import { createApi, errorText } from './api.js';
import { $, el, toast, cup, initials, copy, rank } from './ui.js';
import PAROLE from './parole.js';

const api = createApi(config);
const own = (key) => (api.demo ? `demo-${key}` : key);  // Demo und echte Karte nicht vermischen
const TOKEN = own('kaffee-token'), CHIP = own('kaffee-chip'), INVITE = own('kaffee-einladung');
const CHIP_MS = 30 * 60_000;  // so lange bleibt die Seite nach einem Scan offen

let token = localStorage.getItem(TOKEN);
let state = null;       // letzter Stand vom Server
let invite = null;      // { code, names, full }
let registering = true;
let waitingFor = null;  // id der offenen Anfrage
let justStamped = false;  // gerade eben bestätigt, nicht erst beim erneuten Scannen
let poll;

// Chip-Code und Einladung merken und aus der Adresse nehmen, damit sie nicht im Lesezeichen landen.
const params = new URLSearchParams(location.search);
const scanned = params.has('chip');
if (scanned) localStorage.setItem(CHIP, JSON.stringify({ code: params.get('chip'), at: Date.now() }));
if (params.has('einladung')) localStorage.setItem(INVITE, params.get('einladung'));
if (location.search) history.replaceState(null, '', location.pathname);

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
  if (before && state.rewards > before.rewards) beans();
  if (before && state.snowball.total > before.snowball.total) roll();
  clearTimeout(poll);
  if (state.pending) poll = setTimeout(refresh, 2000);
}

function announce(done) {
  justStamped = done.status === 'ok' && done.kind === 'stamp';
  navigator.vibrate?.(done.status === 'ok' ? [60, 60, 120] : 200);
  if (done.status === 'no') toast('Die Theke hat das nicht bestätigt. Frag kurz nach.');
  else toast(done.kind === 'redeem' ? 'Bestätigt. Lass dir deinen Gratis-Kaffee schmecken!' : 'Gestempelt!');
}

// Eine volle Karte wird gefeiert: Es regnet Kaffeebohnen.
function beans() {
  if (matchMedia('(prefers-reduced-motion: reduce)').matches) return;
  const rain = el('div', { className: 'beans' });
  rain.setAttribute('aria-hidden', 'true');
  for (let i = 0; i < 36; i++) {
    const bean = el('i');
    bean.style.cssText = `left:${Math.random() * 100}%;--turn:${Math.random() * 900 - 450}deg;--size:${0.8 + Math.random()}rem;`
      + `animation-delay:${Math.random() * 1.2}s;animation-duration:${1.6 + Math.random() * 1.4}s`;
    rain.append(bean);
  }
  document.body.append(rain);
  setTimeout(() => rain.remove(), 4500);
}
function roll() {
  const ball = $('ball').parentElement;
  ball.classList.remove('roll');
  void ball.offsetWidth;  // Animation neu starten
  ball.classList.add('roll');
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
  $('gate-invite').hidden = !foreign || (on && invite.full);
  if (invite) $('gate-invite').textContent = `Du bist eingeladen, mit ${invite.names.join(', ')} Kaffees zu sammeln. Die Einladung ist auf diesem Handy gemerkt.`;
  $('demo-more').hidden = !on || !open;
  $('wallet').hidden = !on || !open || !api.demo;

  // Karte
  const stamps = state?.stamps ?? [], had = before ? before.stamps.length : stamps.length;
  const isNew = (i) => before && (state.rewards > before.rewards || i >= had);
  const free = state?.rewards ?? 0;
  $('slots').replaceChildren(...Array.from({ length: 10 }, (_, i) => {
    const s = stamps[i];
    const c = s ? cup(s.bonus ? '+1' : initials(s.name), s.me ? 'mine' : 'theirs') : cup(i + 1, 'free');
    if (s && isNew(i)) c.classList.add('new');
    const li = el('li', {}, c);
    li.setAttribute('aria-label', s ? `${s.bonus ? 'Extra-Stempel' : 'Kaffee'} ${i + 1}, ${s.me ? 'von dir' : `von ${s.name ?? 'früher'}`}` : `Platz ${i + 1}, noch frei`);
    return li;
  }), el('li', { className: `free-cup${free ? ' won' : ''}`, textContent: 'Gratis' }));
  $('card-title').textContent = others.length ? 'Eure Karte' : 'Deine Karte';
  $('count').textContent = `${stamps.length}/10`;
  const n = state?.rewards ?? 0, left = 10 - stamps.length;
  $('coupon').classList.toggle('won', n > 0);
  $('coupon-text').textContent = n > 1 ? `${n} Caffè gratis` : '1 Caffè gratis';
  $('coupon-left').textContent = n ? 'Für dich, aufs Haus!' : left === 1 ? 'Nur noch 1 Stempel' : `Noch ${left} Stempel`;
  $('redeem').hidden = !n || !!state.pending;

  // Aktion
  $('act').hidden = !on || !open;
  if (on) {
    const p = state.pending;
    $('act-wait').hidden = !p;
    $('act-buy').hidden = !!p || state.stamped;
    $('act-done').hidden = !!p || !state.stamped;
    $('done-title').textContent = justStamped ? 'Dein Stempel ist drin' : 'Du hast schon gestempelt';
    $('done-text').textContent = justStamped ? 'Bis zum nächsten Mal!'
      : `Du kannst nur einmal in ${state.visit_hours} Stunden stempeln. Komm später wieder, dann gibt es den nächsten.`;
    $('buy-text').textContent = state.comeback ? 'Schön, dass du wieder da bist! Heute gibt es einen Stempel extra.' : 'Tippe hier und sag kurz an der Theke Bescheid.';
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
    ? `${invite.from} lädt dich ein. Die gemeinsame Karte ist schon voll besetzt, du fängst eine eigene an. Den Extra-Stempel gibt es trotzdem.`
    : `Danach sammelst du zusammen mit ${invite.names.join(', ')}.`;
  $('auth-hint').hidden = !registering;
  $('auth-submit').textContent = registering ? 'Karte anlegen' : 'Anmelden';
  $('auth-switch').textContent = registering ? 'Ich habe schon eine Karte' : 'Neu hier? Karte anlegen';
  $('auth-form').password.autocomplete = registering ? 'new-password' : 'current-password';

  // Rang, Freunde, Schneeball, Konto
  $('rank').hidden = $('snow').hidden = $('account').hidden = !on || !open;
  $('friends').hidden = !on || !open || !others.length;
  if (on) {
    const [it, de] = PAROLE[Math.max(state.coffees - 1, 0) % PAROLE.length];
    $('parola').textContent = it;
    $('parola-de').textContent = de;

    const r = rank(state.coffees);
    $('rank-name').textContent = r.name;
    $('rank-next').textContent = r.next ? `Noch ${r.left} ${r.left === 1 ? 'Kaffee' : 'Kaffees'} bis ${r.next}` : 'Höher geht’s nicht. Complimenti!';
    $('rank-bar').style.width = `${r.progress * 100}%`;

    $('members').replaceChildren(...state.members.map((m) => el('li', {},
      cup(initials(m.name), m.me ? 'mine' : 'theirs'),
      el('span', { textContent: m.me ? `${m.name} (du)` : m.name }),
      el('span', { className: 'num', textContent: `${m.stamps} Stempel` }))));

    const { friends, total, waiting, bonus_left: bonus } = state.snowball;
    $('ball').textContent = total || '';
    $('ball').parentElement.style.setProperty('--grow', Math.min(Math.sqrt(total / 25), 1));
    $('snow-text').textContent = total
      ? `${friends === 1 ? '1 Freund' : `${friends} Freunde`} von dir, ${total === 1 ? '1 Person' : `${total} Leute`} im ganzen Schneeball.`
      : 'Lade Freunde ein. Die laden ihre Freunde ein, und dein Schneeball wächst.';
    const left = bonus === 1 ? 'Einer ist für dich noch drin.' : `${bonus} sind für dich noch drin.`;
    $('snow-bonus').textContent = state.invited_by && state.coffees < 2
      ? `${state.invited_by} hat dich eingeladen. Bei deinem zweiten Kaffee bekommt ihr beide einen Stempel extra.`
      : !bonus ? 'Du hast dir alle Extra-Stempel geholt. Dein Schneeball wächst trotzdem weiter.'
        : waiting ? `${waiting === 1 ? '1 Freund war' : `${waiting} Freunde waren`} noch keine zweimal da. Beim zweiten Kaffee bekommt ihr beide einen Stempel extra.`
          : `Beide werden belohnt: Beim zweiten Kaffee deines Freundes bekommt ihr beide einen Stempel extra. ${left}`;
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
  const url = `${location.origin}${location.pathname}?${api.demo ? 'demo&' : ''}einladung=${state.invite_code}`;
  const text = `Sammel mit mir Kaffee-Stempel (${config.cafeName}): zehn trinken, der elfte ist gratis. Beim zweiten Besuch gibt es für uns beide einen Stempel extra.`;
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
    const r = await api.call(isNew ? 'register' : 'login', { p_name: form.name.value, p_password: form.password.value, ...(isNew && { p_chip: chip(), p_invite: localStorage.getItem(INVITE) }) });
    token = r.token;
    localStorage.setItem(TOKEN, token);
    form.reset();
    if (isNew) forgetInvite();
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
$('host').textContent = location.hostname.endsWith('.github.io') ? 'bei GitHub' : `auf ${location.hostname}`;
if (config.imprintUrl) { $('imprint').href = config.imprintUrl; $('imprint').hidden = false; }
if (config.address) { $('gate-address').textContent = config.address; $('gate-address').hidden = false; }
document.addEventListener('visibilitychange', () => { if (!document.hidden) { render(state); refresh(); } });
setInterval(() => { if (!chip() && $('gate').hidden) render(state); }, 30_000);

// In der Demo zählt jeder nachgespielte Scan als neuer Besuch.
if (api.demo && scanned) await api.call('demo_new_visit');
for (const [id, fn] of [['demo-fill', 'demo_fill'], ['demo-friend', 'demo_friend']]) {
  onClick(id, async () => update(await call(fn)));
}

// Handy-Vorschau für die Demo: Karte im Wallet und Nachricht nach 4 Wochen.
function showPhone(screen, note) {
  $('screen-wallet').hidden = screen !== 'wallet';
  $('screen-lock').hidden = screen !== 'lock';
  $('phone-note').textContent = note;
  $('phone').showModal();
}
$('wallet').addEventListener('click', () => {
  const card = $('card').cloneNode(true);
  for (const node of [card, ...card.querySelectorAll('*')]) { node.removeAttribute('id'); node.classList.remove('new'); }
  card.querySelector('button').remove();
  $('wallet-card').replaceChildren(card);
  showPhone('wallet', 'Vorschau: So liegt die Karte im Wallet auf dem Handy, ganz ohne App.');
});
onClick('demo-weeks', async () => {
  await api.call('demo_four_weeks');
  const day = new Date(Date.now() + 28 * 86400_000);
  $('lock-date').textContent = day.toLocaleDateString('de-DE', { weekday: 'long', day: 'numeric', month: 'long' });
  showPhone('lock', 'Vorschau: Wer 4 Wochen nicht da war, bekommt automatisch diese Nachricht. Tippe darauf.');
});
$('push').addEventListener('click', () => { $('phone').close(); location.search = '?demo&chip=demo'; });
$('phone-close').addEventListener('click', () => $('phone').close());
$('phone').addEventListener('close', refresh);

render();
refresh();
const code = localStorage.getItem(INVITE);
if (code) {
  api.call('invite_info', { p_code: code })
    .then((info) => { invite = { code, ...info }; render(); })
    .catch((e) => { if (e.code === 'invite_invalid') localStorage.removeItem(INVITE); toast(errorText(e)); });
}
