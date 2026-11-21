/* Velthir Ink - custom controls: select box, color picker, tooltip, slider fill.
 * Native select / color popups in the in-game browser do not match the server theme, so everything is drawn here.
 * The native element stays hidden and 'input' + 'change' events are dispatched to it whatever its value (existing code works unchanged).
 */
(function () {
  'use strict';

  const UI = (window.UI = {});
  let openPop = null;

  function closePop() {
    if (openPop) { openPop.close(); openPop = null; }
  }
  document.addEventListener('mousedown', (e) => {
    if (openPop && !openPop.contains(e.target)) closePop();
  }, true);
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && openPop) { closePop(); e.preventDefault(); e.stopImmediatePropagation(); }
  }, true);
  window.addEventListener('blur', closePop);

  function fire(el) {
    el.dispatchEvent(new Event('input', { bubbles: true }));
    el.dispatchEvent(new Event('change', { bubbles: true }));
  }

  function place(pop, anchor, width) {
    const r = anchor.getBoundingClientRect();
    pop.style.minWidth = (width || r.width) + 'px';
    document.body.appendChild(pop);
    const h = pop.offsetHeight;
    const below = window.innerHeight - r.bottom;
    const top = below >= h + 8 || below >= r.top ? r.bottom + 4 : Math.max(8, r.top - h - 4);
    pop.style.top = top + 'px';
    pop.style.left = Math.min(r.left, window.innerWidth - pop.offsetWidth - 8) + 'px';
  }

  /* ---------------- select box ---------------- */
  function enhanceSelect(sel) {
    if (sel._ui) return;
    sel._ui = true;
    const wrap = document.createElement('div');
    wrap.className = 'sel';
    const btn = document.createElement('button');
    btn.type = 'button';
    btn.className = 'sel-btn';
    btn.innerHTML = '<span></span>';
    sel.parentNode.insertBefore(wrap, sel);
    wrap.appendChild(btn);
    wrap.appendChild(sel);
    sel.style.display = 'none';

    const sync = () => {
      const o = sel.options[sel.selectedIndex];
      btn.firstChild.textContent = o ? o.textContent : '';
    };
    sel._sync = sync;
    sync();
    sel.addEventListener('change', sync);

    btn.addEventListener('click', () => {
      if (openPop && openPop.owner === btn) { closePop(); return; }
      closePop();
      const list = document.createElement('div');
      list.className = 'sel-list';
      Array.from(sel.options).forEach((o) => {
        const b = document.createElement('button');
        b.type = 'button';
        b.textContent = o.textContent;
        if (o.value === sel.value) b.className = 'on';
        b.addEventListener('click', () => {
          sel.value = o.value;
          sync();
          fire(sel);
          closePop();
        });
        list.appendChild(b);
      });
      place(list, btn);
      wrap.classList.add('open');
      openPop = {
        owner: btn,
        contains: (n) => list.contains(n) || btn.contains(n),
        close: () => { list.remove(); wrap.classList.remove('open'); },
      };
      const on = list.querySelector('.on');
      if (on) list.scrollTop = on.offsetTop - 60;
    });
  }

  /* ---------------- color picker ---------------- */
  const PALETTE = [
    '#000000', '#1a1a1a', '#333333', '#555555', '#7a7a7a', '#a8a8a8', '#d4d4d4', '#ffffff',
    '#3a0d0d', '#7a1313', '#b3261e', '#e04b3a', '#f2776a', '#f5a199', '#f7c9c4', '#fbe4e1',
    '#3b2410', '#6b4020', '#a05a1f', '#d18b3a', '#f2a06b', '#f5c07f', '#f7d9a8', '#fbecd0',
    '#0f2a1a', '#1f5133', '#2f7d4c', '#56b27a', '#86cba8', '#b4e0c9', '#14243d', '#1f3f73',
    '#2f62b5', '#5a8fe0', '#8fb5ee', '#c4d8f6', '#2c1840', '#552c80', '#8650bd', '#b38be0',
    '#dcc2f2', '#40142c', '#802856', '#bd4f85', '#e08bb5', '#f2c2d9', '#c9a45c', '#8a7a5a',
  ];

  function enhanceColor(inp) {
    if (inp._ui) return;
    inp._ui = true;
    const wrap = document.createElement('div');
    wrap.className = 'clr';
    const btn = document.createElement('button');
    btn.type = 'button';
    btn.className = 'clr-btn';
    inp.parentNode.insertBefore(wrap, inp);
    wrap.appendChild(btn);
    wrap.appendChild(inp);
    inp.style.display = 'none';
    const sync = () => { btn.style.background = inp.value; };
    sync();
    inp.addEventListener('change', sync);

    btn.addEventListener('click', () => {
      if (openPop && openPop.owner === btn) { closePop(); return; }
      closePop();
      const pop = document.createElement('div');
      pop.className = 'clr-pop';
      const grid = document.createElement('div');
      grid.className = 'clr-grid';
      PALETTE.forEach((c) => {
        const b = document.createElement('button');
        b.type = 'button';
        b.style.background = c;
        b.addEventListener('click', () => { inp.value = c; hex.value = c; sync(); fire(inp); });
        grid.appendChild(b);
      });
      const hex = document.createElement('input');
      hex.type = 'text';
      hex.value = inp.value;
      hex.maxLength = 7;
      hex.spellcheck = false;
      hex.addEventListener('input', () => {
        if (/^#[0-9a-fA-F]{6}$/.test(hex.value)) { inp.value = hex.value.toLowerCase(); sync(); fire(inp); }
      });
      pop.appendChild(grid);
      pop.appendChild(hex);
      place(pop, btn, 216);
      openPop = {
        owner: btn,
        contains: (n) => pop.contains(n) || btn.contains(n),
        close: () => pop.remove(),
      };
    });
  }

  /* ---------------- tooltip ---------------- */
  const tip = () => document.getElementById('tip');
  function tipify(root) {
    (root.querySelectorAll ? root.querySelectorAll('[title]') : []).forEach((el) => {
      el.dataset.tip = el.getAttribute('title');
      el.removeAttribute('title');
    });
    if (root.getAttribute && root.getAttribute('title')) {
      root.dataset.tip = root.getAttribute('title');
      root.removeAttribute('title');
    }
  }
  let tipTimer = null;
  document.addEventListener('mouseover', (e) => {
    const el = e.target.closest && e.target.closest('[data-tip]');
    clearTimeout(tipTimer);
    const t = tip();
    if (!el) { t.classList.add('hidden'); return; }
    tipTimer = setTimeout(() => {
      t.textContent = el.dataset.tip;
      t.classList.remove('hidden');
      const r = el.getBoundingClientRect();
      t.style.left = Math.max(8, Math.min(window.innerWidth - t.offsetWidth - 8, r.left)) + 'px';
      t.style.top = (r.bottom + 6 + t.offsetHeight > window.innerHeight ? r.top - t.offsetHeight - 6 : r.bottom + 6) + 'px';
    }, 350);
  });
  document.addEventListener('mousedown', () => { clearTimeout(tipTimer); tip().classList.add('hidden'); }, true);

  /* ---------------- slider fill ---------------- */
  function fill(r) {
    const min = parseFloat(r.min) || 0;
    const max = parseFloat(r.max) || 100;
    const v = ((parseFloat(r.value) - min) / (max - min)) * 100;
    r.style.setProperty('--fill', Math.max(0, Math.min(100, v)) + '%');
  }
  document.addEventListener('input', (e) => { if (e.target.type === 'range') fill(e.target); }, true);

  /* ---------------- bulk enhance ---------------- */
  UI.enhance = function (root) {
    root = root || document;
    if (root.matches) {
      if (root.matches('select')) enhanceSelect(root);
      if (root.matches('input[type=color]')) enhanceColor(root);
      if (root.matches('input[type=range]')) fill(root);
    }
    root.querySelectorAll('select').forEach(enhanceSelect);
    root.querySelectorAll('input[type=color]').forEach(enhanceColor);
    root.querySelectorAll('input[type=range]').forEach(fill);
    tipify(root);
  };
  UI.fill = fill;
  UI.closePop = closePop;

  new MutationObserver((list) => {
    for (const m of list) {
      m.addedNodes.forEach((n) => { if (n.nodeType === 1) UI.enhance(n); });
    }
  }).observe(document.documentElement, { childList: true, subtree: true });

  document.addEventListener('DOMContentLoaded', () => UI.enhance(document));
})();
