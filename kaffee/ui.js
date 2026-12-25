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

export async function copy(text) {
  try { await navigator.clipboard.writeText(text); return true; }
  catch { window.prompt('Zum Kopieren markieren:', text); return false; }
}

for (const node of document.querySelectorAll('[data-cafe]')) node.textContent = config.cafeName;
document.title = `${document.title} · ${config.cafeName}`;
