/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
(function () {
 'use strict';
 const config = window.KJT_VISUAL_EDITOR;
 if (!config) return;
 const panel = document.createElement('aside');
 panel.id = 'kjt-visual-picker';
 panel.setAttribute('aria-label', 'Visual style editor');
 panel.style.cssText = 'position:fixed;z-index:2147483647;right:16px;bottom:16px;width:min(360px,calc(100vw - 32px));max-height:85vh;overflow:auto;padding:16px;border:2px solid #70126f;border-radius:14px;background:#fff;color:#231726;box-shadow:0 16px 50px #0005;font:14px system-ui,sans-serif';
 panel.innerHTML = '<strong style="font-size:17px">Edit styles</strong><button type="button" data-kjt-close style="float:right">Close</button>' +
  '<p style="margin:8px 0">Click an element on this page. Choose its parent if you want to style the whole card or section.</p>' +
  '<div data-kjt-selection style="font-size:12px;word-break:break-word"></div>' +
  '<button type="button" data-kjt-parent style="margin:8px 0" disabled>Select parent</button>' +
  '<div data-kjt-controls style="display:none">' +
  '<label style="display:block;margin:8px 0"><input type="checkbox" data-kjt-enabled="background-color"> Background <input type="color" data-kjt-value="background-color" value="#ffffff"></label>' +
  '<label style="display:block;margin:8px 0"><input type="checkbox" data-kjt-enabled="color"> Text colour <input type="color" data-kjt-value="color" value="#231726"></label>' +
  '<label style="display:block;margin:8px 0"><input type="checkbox" data-kjt-enabled="border-color"> Border colour <input type="color" data-kjt-value="border-color" value="#e5dfe7"></label>' +
  '<label style="display:block;margin:8px 0"><input type="checkbox" data-kjt-enabled="font-size"> Text size <input type="number" data-kjt-value="font-size" min="8" max="96" style="width:64px"> px</label>' +
  '<label style="display:block;margin:8px 0"><input type="checkbox" data-kjt-enabled="border-radius"> Corner radius <input type="number" data-kjt-value="border-radius" min="0" max="100" style="width:64px"> px</label>' +
  '<label style="display:block;margin:12px 0"><input type="checkbox" data-kjt-global> Apply across the entire site (same element selector)</label>' +
  '<button type="button" data-kjt-save style="background:#70126f;color:white;border:0;border-radius:8px;padding:8px 14px">Save style</button></div>' +
  '<p data-kjt-message role="status" style="font-size:12px"></p>';
 document.body.append(panel);
 let selected = null;
 const message = panel.querySelector('[data-kjt-message]');
 const basic = text => /^[a-zA-Z_][a-zA-Z0-9_-]*$/.test(text);
 function selectorFor(element) {
  const parts = [];
  for (let node = element; node && node !== document.body && parts.length < 22; node = node.parentElement) {
   if (!node.tagName) break;
   let part = node.tagName.toLowerCase();
   if (node.id && basic(node.id)) { parts.unshift('#' + node.id); break; }
   const classes = [...node.classList].filter(basic).filter(c => !/^(hover|focus|group|transition|duration)/.test(c)).slice(0, 2);
   if (classes.length) part += classes.map(c => '.' + c).join('');
   const siblings = node.parentElement ? [...node.parentElement.children].filter(s => s.tagName === node.tagName) : [];
   if (siblings.length > 1) part += ':nth-of-type(' + (siblings.indexOf(node) + 1) + ')';
   parts.unshift(part);
   const candidate = parts.join(' > ');
   if (candidate.length > 300) return '';
   try { if (document.querySelectorAll(candidate).length === 1) break; } catch (_) { return ''; }
  }
  return parts.join(' > ');
 }
 function hex(value, fallback) {
  const match = value.match(/^rgba?\((\d+),\s*(\d+),\s*(\d+)/);
  return match ? '#' + match.slice(1,4).map(x => Math.min(255,+x).toString(16).padStart(2,'0')).join('') : fallback;
 }
 function choose(element) {
  if (!element || element === document.body || panel.contains(element)) return;
  if (selected) selected.style.outline = selected.dataset.kjtPreviousOutline || '';
  selected = element;
  selected.dataset.kjtPreviousOutline = selected.style.outline;
  selected.style.outline = '3px dashed #d9ad52';
  const selector = selectorFor(selected);
  panel.querySelector('[data-kjt-selection]').textContent = selector ? 'Selected: ' + selector : 'This element needs a shorter selector. Select its parent.';
  panel.querySelector('[data-kjt-controls]').style.display = selector ? 'block' : 'none';
  panel.querySelector('[data-kjt-parent]').disabled = !selected.parentElement || selected.parentElement === document.body;
  const style = getComputedStyle(selected);
  for (const property of ['color','background-color','border-color']) panel.querySelector('[data-kjt-value="'+property+'"]').value = hex(style.getPropertyValue(property), '#ffffff');
  for (const property of ['font-size','border-radius']) panel.querySelector('[data-kjt-value="'+property+'"]').value = Math.round(parseFloat(style.getPropertyValue(property))) || 0;
  panel.querySelectorAll('[data-kjt-enabled]').forEach(input => {input.checked = false;});
  message.textContent = '';
 }
 document.addEventListener('click', event => {
  if (panel.contains(event.target) || event.target.closest('#wpadminbar')) return;
  event.preventDefault(); event.stopImmediatePropagation(); choose(event.target);
 }, true);
 panel.querySelector('[data-kjt-parent]').addEventListener('click', () => choose(selected && selected.parentElement));
 panel.querySelector('[data-kjt-close]').addEventListener('click', () => {
  if (selected) selected.style.outline = selected.dataset.kjtPreviousOutline || '';
  const url = new URL(location.href); url.searchParams.delete('kjt_style_editor'); location.href = url.href;
 });
 panel.querySelectorAll('[data-kjt-value]').forEach(input => input.addEventListener('input', () => {
  if (!selected) return;
  const property = input.dataset.kjtValue;
  panel.querySelector('[data-kjt-enabled="'+property+'"]').checked = true;
  selected.style.setProperty(property, input.type === 'number' ? input.value + 'px' : input.value, 'important');
 }));
 panel.querySelector('[data-kjt-save]').addEventListener('click', async () => {
  if (!selected) return;
  const properties = {};
  panel.querySelectorAll('[data-kjt-enabled]:checked').forEach(box => {
   const property = box.dataset.kjtEnabled, input = panel.querySelector('[data-kjt-value="'+property+'"]');
   properties[property] = input.type === 'number' ? input.value + 'px' : input.value;
  });
  message.textContent = 'Saving…';
  try {
   const response = await fetch(config.endpoint, {method:'POST',credentials:'same-origin',headers:{'Content-Type':'application/json','X-WP-Nonce':config.nonce},
    body:JSON.stringify({selector:selectorFor(selected),page_id:panel.querySelector('[data-kjt-global]').checked?0:config.page,properties})});
   if (!response.ok) throw Error((await response.json()).message || 'Could not save.');
   message.textContent = 'Saved in WordPress. Reload the page to confirm.';
  } catch (error) { message.textContent = error.message; }
 });
})();
