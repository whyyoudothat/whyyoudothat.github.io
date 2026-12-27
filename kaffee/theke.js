import config from './config.js';
import { createApi, errorText } from './api.js';
import { renderSVG } from './qr.js';
import { $, el, toast, copy, rank } from './ui.js';

const api = createApi(config);
const TOKEN = api.demo ? 'demo-kaffee-theke' : 'kaffee-theke';
const title = document.title;
let token = localStorage.getItem(TOKEN);
let state = null, known = null, poll, audio;

async function call(fn, args) {
  try { return await api.call(fn, { p_token: token, ...args }); }
  catch (e) { if (e.code === 'session') signOut(); throw e; }
}
function signOut() {
  localStorage.removeItem(TOKEN);
  token = null; state = null; known = null;
  clearTimeout(poll);
  render();
}

async function refresh() {
  clearTimeout(poll);
  if (!token) return;
  try { update(await call('staff_state')); $('offline').hidden = true; }
  catch (e) { if (token) $('offline').hidden = false; }
  if (token) { clearTimeout(poll); poll = setTimeout(refresh, document.hidden ? 10_000 : 2500); }
}

function update(next) {
  state = next;
  if (known && next.requests.some((r) => !known.has(r.id))) ding();
  known = new Set(next.requests.map((r) => r.id));
  render();
}

// Kurzer Ton. Browser erlauben ihn erst, nachdem die Seite einmal angetippt wurde.
function ding() {
  if (audio?.state !== 'running') return;
  for (const [i, f] of [880, 1320].entries()) {
    const o = audio.createOscillator(), g = audio.createGain(), t = audio.currentTime + i * 0.12;
    o.frequency.value = f;
    g.gain.setValueAtTime(0.2, t);
    g.gain.exponentialRampToValueAtTime(0.001, t + 0.35);
    o.connect(g).connect(audio.destination);
    o.start(t); o.stop(t + 0.35);
  }
}
document.addEventListener('pointerdown', () => { audio = audio ?? new AudioContext(); audio.resume(); });

// Bildschirm anlassen, solange die Seite offen ist.
async function stayAwake() {
  try { if (token && !document.hidden) await navigator.wakeLock?.request('screen'); } catch { /* nicht unterstützt */ }
}

const rows = new Map();  // id -> li, damit Knöpfe beim Aktualisieren nicht unter dem Finger wegspringen
function row(r) {
  const what = r.kind === 'redeem' ? 'Gratis-Kaffee einlösen' : '1 Kaffee gekauft';
  const who = r.coffees ? `${rank(r.coffees).name}, ${r.coffees} ${r.coffees === 1 ? 'Kaffee' : 'Kaffees'} bisher`
    : r.invited_by ? `Neu, eingeladen von ${r.invited_by}` : 'Neu hier';
  const yes = el('button', { className: 'btn', type: 'button', textContent: r.kind === 'redeem' ? 'Ausgegeben' : 'Bezahlt' });
  const no = el('button', { className: 'btn quiet', type: 'button', textContent: 'Ablehnen' });
  yes.setAttribute('aria-label', `${r.name}, ${what}: ${yes.textContent}`);
  no.setAttribute('aria-label', `${r.name}, ${what}: ablehnen`);
  const decide = async (ok) => {
    yes.disabled = no.disabled = true;
    try { update(await call('staff_decide', { p_id: r.id, p_ok: ok })); }
    catch (e) { yes.disabled = no.disabled = false; toast(errorText(e)); refresh(); }
  };
  yes.addEventListener('click', () => decide(true));
  no.addEventListener('click', () => decide(false));
  return el('li', { className: r.kind },
    el('div', {}, el('b', { textContent: r.name }), el('span', { textContent: what }), el('small', { textContent: who })),
    el('div', { className: 'row' }, no, yes));
}

function render() {
  $('login').hidden = !!token;
  $('desk').hidden = !state;
  const requests = state?.requests ?? [];
  document.title = requests.length ? `(${requests.length}) ${title}` : title;
  if (!state) return;
  for (const [id, li] of rows) if (!requests.some((r) => r.id === id)) { li.remove(); rows.delete(id); }
  for (const r of requests) if (!rows.has(r.id)) { rows.set(r.id, row(r)); $('requests').append(rows.get(r.id)); }
  $('empty').hidden = requests.length > 0;
  $('today').textContent = state.today;
  $('today-free').textContent = state.today_free;
  $('customers').textContent = state.customers;
  if ($('chip-url').textContent !== chipUrl()) {
    $('chip-url').textContent = chipUrl();
    const svg = renderSVG(chipUrl(), { ecc: 'M', border: 4 });
    $('qr').innerHTML = $('sign-qr').innerHTML = svg;  // eigener Code, kein fremder Text
  }
}
const chipUrl = () => new URL(`./?${api.demo ? 'demo&' : ''}chip=${state.chip_code}`, location.href).href;

$('login-form').addEventListener('submit', async (ev) => {
  ev.preventDefault();
  $('login-error').textContent = '';
  try {
    token = (await api.call('staff_login', { p_password: ev.target.password.value })).token;
    localStorage.setItem(TOKEN, token);
    ev.target.reset();
    render();
    refresh();
    stayAwake();
  } catch (e) { $('login-error').textContent = errorText(e); }
});
$('logout').addEventListener('click', async () => {
  try { await call('logout'); signOut(); } catch (e) { toast(errorText(e)); }
});
$('reset-form').addEventListener('submit', async (ev) => {
  ev.preventDefault();
  $('reset-result').textContent = '';
  try {
    const r = await call('staff_reset_password', { p_name: ev.target.name.value });
    $('reset-result').replaceChildren(`Neues Passwort für ${r.name}: `, el('b', { textContent: r.password }), '. Der Kunde kann es unter „Dein Konto“ ändern.');
    ev.target.reset();
  } catch (e) { $('reset-result').textContent = errorText(e); }
});

$('print').addEventListener('click', () => window.print());
$('chip-copy').addEventListener('click', async () => { if (await copy(chipUrl())) toast('Adresse kopiert.'); });
if ('NDEFReader' in window) {
  $('chip-help').textContent = 'Tippe auf „Auf Chip schreiben“ und halte das Handy an den Chip. Teste ihn danach mit einem anderen Handy. Klappt alles, dann sperre ihn, sonst kann ihn jeder überschreiben.';
  $('chip-write').hidden = $('chip-lock').hidden = false;
  const nfc = (action, done) => async () => {
    toast('Halte das Handy jetzt an den Chip.');
    try { await action(new window.NDEFReader()); toast(done); }
    catch { toast('Das hat nicht geklappt. Ist NFC an und der Chip nicht gesperrt?'); }
  };
  $('chip-write').addEventListener('click', nfc((r) => r.write({ records: [{ recordType: 'url', data: chipUrl() }] }), 'Chip ist beschrieben.'));
  const lock = nfc((r) => r.makeReadOnly(), 'Chip ist gesperrt.');
  $('chip-lock').addEventListener('click', () => {
    if (confirm('Chip für immer sperren? Danach lässt sich die Adresse darauf nie mehr ändern.')) lock();
  });
}

$('demo').hidden = !api.demo;
document.addEventListener('visibilitychange', () => { if (!document.hidden) { refresh(); stayAwake(); } });
render();
refresh();
stayAwake();
