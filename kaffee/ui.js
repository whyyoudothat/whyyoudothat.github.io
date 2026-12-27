import config from './config.js';

export const $ = (id) => document.getElementById(id);

export function el(tag, props = {}, ...children) {
  const node = Object.assign(document.createElement(tag), props);
  node.append(...children);
  return node;
}

let timer;
export function toast(text) {
  $('toast').textContent = text;
  $('toast').classList.add('show');
  clearTimeout(timer);
  timer = setTimeout(() => $('toast').classList.remove('show'), 4500);
}

// Tasse von oben. label leer = noch frei.
export function cup(label, kind) {
  const c = el('span', { className: `cup ${kind}` });
  c.append(el('span', { className: 'cup-label', textContent: label }));
  return c;
}
export const initials = (name) => (name ? [...name].slice(0, 2).join('') : '·');

// Rang nach allen bestätigten Kaffees
const RANKS = [[0, 'Espresso'], [5, 'Macchiato'], [15, 'Cappuccino'], [30, 'Barista'], [60, 'Capo']];
export function rank(coffees) {
  const i = RANKS.filter(([from]) => coffees >= from).length - 1, next = RANKS[i + 1];
  return {
    name: RANKS[i][1], next: next?.[1], left: next && next[0] - coffees,
    progress: next ? (coffees - RANKS[i][0]) / (next[0] - RANKS[i][0]) : 1,
  };
}

export async function copy(text) {
  try { await navigator.clipboard.writeText(text); return true; }
  catch { window.prompt('Zum Kopieren markieren:', text); return false; }
}

for (const node of document.querySelectorAll('[data-cafe]')) node.alt = config.cafeName;
document.title = `${document.title} · ${config.cafeName}`;
