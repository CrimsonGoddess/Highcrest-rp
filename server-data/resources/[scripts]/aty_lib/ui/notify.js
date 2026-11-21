/* ───────────────────────────────────────────────────────────────────────────
   aty_lib — notification layer (aty_billing v3 theme)

   Plain ES2020, no build step: aty_lib ships no bundler. The Lua side is
   client/notify.lua; every message from it is { action: 'aty_notify', op, ... }.

   Text is only ever written with textContent: notifications carry player names,
   invoice reasons and other user-typed strings, and this frame can reach aty_lib's
   own NUI callbacks. The only markup interpreted is GTA colour codes (~r~ ~g~ …).
   ─────────────────────────────────────────────────────────────────────────── */
(() => {
  'use strict'

  const RES = typeof window.GetParentResourceName === 'function' ? window.GetParentResourceName() : 'aty_lib'
  const IN_GAME = !!window.invokeNative
  const docEl = document.documentElement
  const root = document.getElementById('aty-notify')

  // Flat icon set of the ATY UI kit — the exact paths aty_billing ships
  // (aty_billing/web/src/components/kit/icons.js). e = evenodd cut-outs.
  const ICONS = {
    'bell': { e: 0, d: '<path d="M12 1.9a6.6 6.6 0 0 0-6.6 6.6c0 3.5-.7 5.4-1.34 6.5-.62 1.07.16 2.4 1.4 2.4h13.08c1.24 0 2.02-1.33 1.4-2.4-.64-1.1-1.34-3-1.34-6.5A6.6 6.6 0 0 0 12 1.9ZM9.6 19.3a2.6 2.6 0 0 0 4.8 0Z"/>' },
    'briefcase': { e: 1, d: '<path d="M9.6 1.8A2.6 2.6 0 0 0 7 4.4v1.4H3.6A2.6 2.6 0 0 0 1 8.4v2.35h22V8.4a2.6 2.6 0 0 0-2.6-2.6H17V4.4a2.6 2.6 0 0 0-2.6-2.6Zm.1 4V4.5h4.6v1.3ZM1 13.1v6.3a2.6 2.6 0 0 0 2.6 2.6h16.8a2.6 2.6 0 0 0 2.6-2.6v-6.3Z"/>' },
    'calendar': { e: 1, d: '<path d="M7.4 1.6a1.3 1.3 0 0 1 1.3 1.3v1h6.6v-1a1.3 1.3 0 1 1 2.6 0v1h1.3A2.8 2.8 0 0 1 22 6.7v1.6H2V6.7a2.8 2.8 0 0 1 2.8-2.8h1.3v-1a1.3 1.3 0 0 1 1.3-1.3ZM2 10.7v8.1a2.8 2.8 0 0 0 2.8 2.8h14.4a2.8 2.8 0 0 0 2.8-2.8v-8.1Zm5 2.7a1.5 1.5 0 1 1 0 3 1.5 1.5 0 0 1 0-3Zm5 0a1.5 1.5 0 1 1 0 3 1.5 1.5 0 0 1 0-3Z"/>' },
    'camera': { e: 1, d: '<path d="M9.35 2.4a1.6 1.6 0 0 0-1.33.71L6.86 4.85H3.2A2.6 2.6 0 0 0 .6 7.45v11.35a2.6 2.6 0 0 0 2.6 2.6h17.6a2.6 2.6 0 0 0 2.6-2.6V7.45a2.6 2.6 0 0 0-2.6-2.6h-3.66l-1.16-1.74a1.6 1.6 0 0 0-1.33-.71Zm2.65 6.55a4.6 4.6 0 1 1 0 9.2 4.6 4.6 0 0 1 0-9.2Z"/>' },
    'card': { e: 1, d: '<path d="M3.4 4.4A2.6 2.6 0 0 0 .8 7v1.3h22.4V7a2.6 2.6 0 0 0-2.6-2.6ZM.8 10.9V17a2.6 2.6 0 0 0 2.6 2.6h17.2A2.6 2.6 0 0 0 23.2 17v-6.1Zm3.9 4.3h3.4a1.2 1.2 0 0 1 0 2.4H4.7a1.2 1.2 0 0 1 0-2.4Z"/>' },
    'cash': { e: 1, d: '<path d="M2.6 4.4A2 2 0 0 0 .6 6.4v11.2a2 2 0 0 0 2 2h18.8a2 2 0 0 0 2-2V6.4a2 2 0 0 0-2-2Zm9.4 3.4a4.2 4.2 0 1 1 0 8.4 4.2 4.2 0 0 1 0-8.4ZM4.2 9.9a1.7 1.7 0 1 1 0 3.4 1.7 1.7 0 0 1 0-3.4Zm15.6 0a1.7 1.7 0 1 1 0 3.4 1.7 1.7 0 0 1 0-3.4Z"/>' },
    'chart': { e: 0, d: '<path d="M3.4 1.9a1.4 1.4 0 0 1 1.4 1.4V19.2h16.1a1.4 1.4 0 0 1 0 2.8H3.4A1.4 1.4 0 0 1 2 20.6V3.3a1.4 1.4 0 0 1 1.4-1.4Zm16.35 3.35a1.4 1.4 0 0 1 .2 1.97l-5.05 6.2a1.4 1.4 0 0 1-1.96.22l-2.45-1.96-3.2 3.9a1.4 1.4 0 1 1-2.17-1.76l4.05-4.95a1.4 1.4 0 0 1 1.96-.22l2.45 1.96 4.2-5.16a1.4 1.4 0 0 1 1.97-.2Z"/>' },
    'check': { e: 0, d: '<path d="M9.4 18.6 3.2 12.4a1.8 1.8 0 0 1 2.55-2.55l3.65 3.65 9-9a1.8 1.8 0 0 1 2.55 2.55Z"/>' },
    'check-circle': { e: 1, d: '<path d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm4.85 6.9a1.4 1.4 0 0 1 .1 1.98l-5.3 5.85a1.4 1.4 0 0 1-2.02.06l-2.7-2.7a1.4 1.4 0 1 1 1.98-1.98l1.65 1.65 4.3-4.76a1.4 1.4 0 0 1 1.99-.1Z"/>' },
    'chevron': { e: 0, d: '<path d="M6.6 8.7h10.8a1.1 1.1 0 0 1 .83 1.83l-5.4 6.2a1.1 1.1 0 0 1-1.66 0l-5.4-6.2A1.1 1.1 0 0 1 6.6 8.7Z"/>' },
    'chevron-left': { e: 0, d: '<path d="M15.3 6.6v10.8a1.1 1.1 0 0 1-1.83.83l-6.2-5.4a1.1 1.1 0 0 1 0-1.66l6.2-5.4a1.1 1.1 0 0 1 1.83.83Z"/>' },
    'chevron-right': { e: 0, d: '<path d="M8.7 6.6v10.8a1.1 1.1 0 0 0 1.83.83l6.2-5.4a1.1 1.1 0 0 0 0-1.66l-6.2-5.4A1.1 1.1 0 0 0 8.7 6.6Z"/>' },
    'clock': { e: 1, d: '<path d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm0 3.9c.72 0 1.3.58 1.3 1.3v4.2l2.72 1.57a1.3 1.3 0 1 1-1.3 2.25l-3.37-1.95a1.3 1.3 0 0 1-.65-1.12V7.2c0-.72.58-1.3 1.3-1.3Z"/>' },
    'close': { e: 0, d: '<path d="M18.3 3.5a1.7 1.7 0 0 1 2.4 2.4L14.4 12l6.3 6.1a1.7 1.7 0 0 1-2.4 2.4L12 14.4l-6.3 6.1a1.7 1.7 0 0 1-2.4-2.4L9.6 12 3.3 5.9a1.7 1.7 0 0 1 2.4-2.4L12 9.6Z"/>' },
    'copy': { e: 0, d: '<path d="M4.6 2h9.6a2.6 2.6 0 0 1 2.6 2.6V5H9.4A4.4 4.4 0 0 0 5 9.4v7.4h-.4A2.6 2.6 0 0 1 2 14.2V4.6A2.6 2.6 0 0 1 4.6 2Z"/><path d="M9.4 6.6h9.8A2.8 2.8 0 0 1 22 9.4v9.8a2.8 2.8 0 0 1-2.8 2.8H9.4a2.8 2.8 0 0 1-2.8-2.8V9.4a2.8 2.8 0 0 1 2.8-2.8Z"/>' },
    'edit': { e: 0, d: '<path d="M17.4 1.7a2.9 2.9 0 0 1 2.05.85l1.9 1.9a2.9 2.9 0 0 1 0 4.1l-1.4 1.4-6-6 1.4-1.4a2.9 2.9 0 0 1 2.05-.85ZM12.2 5.55l6 6-9.3 9.3c-.2.2-.44.34-.7.42l-5.1 1.5a1.15 1.15 0 0 1-1.43-1.42l1.5-5.12c.08-.27.22-.51.42-.71Z"/>' },
    'export': { e: 0, d: '<path d="M12 1.6c.38 0 .74.15 1 .41l4 4a1.4 1.4 0 0 1-1.98 1.98L13.4 6.38V14a1.4 1.4 0 0 1-2.8 0V6.38L8.98 8A1.4 1.4 0 0 1 7 6.01l4-4c.26-.26.62-.41 1-.41Z"/><path d="M3.4 13.6A1.4 1.4 0 0 1 4.8 15v3.8c0 .44.36.8.8.8h12.8c.44 0 .8-.36.8-.8V15a1.4 1.4 0 0 1 2.8 0v3.8a3.6 3.6 0 0 1-3.6 3.6H5.6A3.6 3.6 0 0 1 2 18.8V15a1.4 1.4 0 0 1 1.4-1.4Z"/>' },
    'eye': { e: 1, d: '<path d="M12 4.4c-6.2 0-9.6 6.2-9.6 7.6s3.4 7.6 9.6 7.6 9.6-6.2 9.6-7.6S18.2 4.4 12 4.4Zm0 3.7a3.9 3.9 0 1 1 0 7.8 3.9 3.9 0 0 1 0-7.8Z"/>' },
    'gauge': { e: 1, d: '<path d="M12 3a10 10 0 0 0-8.42 15.4A1.6 1.6 0 0 0 4.94 19.1h14.12a1.6 1.6 0 0 0 1.36-.7A10 10 0 0 0 12 3Zm4.62 4.4a1.3 1.3 0 0 1 .1 1.82l-3.3 3.7a2.1 2.1 0 1 1-1.94-1.72l3.32-3.72a1.3 1.3 0 0 1 1.82-.1Z"/>' },
    'grid': { e: 0, d: '<rect x="2.6" y="2.6" width="8.2" height="8.2" rx="2.2"/><rect x="13.2" y="2.6" width="8.2" height="8.2" rx="2.2"/><rect x="2.6" y="13.2" width="8.2" height="8.2" rx="2.2"/><rect x="13.2" y="13.2" width="8.2" height="8.2" rx="2.2"/>' },
    'import': { e: 0, d: '<path d="M12 1.6A1.4 1.4 0 0 1 13.4 3v7.62L15.02 9A1.4 1.4 0 0 1 17 10.99l-4 4a1.4 1.4 0 0 1-1.98 0l-4-4A1.4 1.4 0 0 1 8.98 9l1.62 1.62V3A1.4 1.4 0 0 1 12 1.6Z"/><path d="M3.4 13.6A1.4 1.4 0 0 1 4.8 15v3.8c0 .44.36.8.8.8h12.8c.44 0 .8-.36.8-.8V15a1.4 1.4 0 0 1 2.8 0v3.8a3.6 3.6 0 0 1-3.6 3.6H5.6A3.6 3.6 0 0 1 2 18.8V15a1.4 1.4 0 0 1 1.4-1.4Z"/>' },
    'info': { e: 1, d: '<path d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm0 4a1.45 1.45 0 1 1 0 2.9A1.45 1.45 0 0 1 12 6Zm0 4.5c.77 0 1.4.63 1.4 1.4v4.2a1.4 1.4 0 0 1-2.8 0V11.9c0-.77.63-1.4 1.4-1.4Z"/>' },
    'key': { e: 1, d: '<path d="M15.6 2a6.4 6.4 0 0 0-6.1 8.36l-6.9 6.9a1.4 1.4 0 0 0-.4.99V20.6A1.4 1.4 0 0 0 3.6 22h3.1a1.4 1.4 0 0 0 1.4-1.4v-1.3h1.3a1.4 1.4 0 0 0 1.4-1.4v-1.3h1.32c.37 0 .73-.15 1-.41l1.16-1.16A6.4 6.4 0 1 0 15.6 2Zm1.5 3.2a1.9 1.9 0 1 1 0 3.8 1.9 1.9 0 0 1 0-3.8Z"/>' },
    'layers': { e: 0, d: '<path d="M11.37 1.75a1.4 1.4 0 0 1 1.26 0l9 4.6a1.4 1.4 0 0 1 0 2.5l-9 4.6a1.4 1.4 0 0 1-1.26 0l-9-4.6a1.4 1.4 0 0 1 0-2.5Zm-8.6 10.1 8.63 4.4 8.63-4.4 1.6.82a1.4 1.4 0 0 1 0 2.5l-9 4.6a1.4 1.4 0 0 1-1.26 0l-9-4.6a1.4 1.4 0 0 1 0-2.5Zm0 5.2 8.63 4.4 8.63-4.4 1.6.82a1.4 1.4 0 0 1 0 2.5l-9 4.6a1.4 1.4 0 0 1-1.26 0l-9-4.6a1.4 1.4 0 0 1 0-2.5Z"/>' },
    'list': { e: 0, d: '<circle cx="4" cy="6" r="1.9"/><circle cx="4" cy="12" r="1.9"/><circle cx="4" cy="18" r="1.9"/><rect x="8.6" y="4.7" width="13" height="2.6" rx="1.3"/><rect x="8.6" y="10.7" width="13" height="2.6" rx="1.3"/><rect x="8.6" y="16.7" width="13" height="2.6" rx="1.3"/>' },
    'lock': { e: 1, d: '<path d="M12 1.8A5.2 5.2 0 0 0 6.8 7v2.2H6A2.2 2.2 0 0 0 3.8 11.4v8.4A2.2 2.2 0 0 0 6 22h12a2.2 2.2 0 0 0 2.2-2.2v-8.4A2.2 2.2 0 0 0 18 9.2h-.8V7A5.2 5.2 0 0 0 12 1.8Zm2.6 7.4V7a2.6 2.6 0 1 0-5.2 0v2.2ZM12 13.4a1.6 1.6 0 0 1 .8 2.98v1.42a.8.8 0 0 1-1.6 0v-1.42A1.6 1.6 0 0 1 12 13.4Z"/>' },
    'minus': { e: 0, d: '<rect x="4.2" y="10.3" width="15.6" height="3.4" rx="1.7"/>' },
    'more': { e: 0, d: '<circle cx="5" cy="12" r="2"/><circle cx="12" cy="12" r="2"/><circle cx="19" cy="12" r="2"/>' },
    'percent': { e: 1, d: '<path d="M19.05 3.5a1.55 1.55 0 0 1 0 2.2L5.7 19.05a1.55 1.55 0 0 1-2.2-2.2L16.85 3.5a1.55 1.55 0 0 1 2.2 0ZM7.2 3.3a3.9 3.9 0 1 1 0 7.8 3.9 3.9 0 0 1 0-7.8Zm0 2.5a1.4 1.4 0 1 0 0 2.8 1.4 1.4 0 0 0 0-2.8Zm9.6 7.1a3.9 3.9 0 1 1 0 7.8 3.9 3.9 0 0 1 0-7.8Zm0 2.5a1.4 1.4 0 1 0 0 2.8 1.4 1.4 0 0 0 0-2.8Z"/>' },
    'pin': { e: 1, d: '<path d="M12 1.8a8.4 8.4 0 0 0-8.4 8.4c0 5.75 6.9 11.5 7.6 12.07.47.38 1.13.38 1.6 0 .7-.57 7.6-6.32 7.6-12.07A8.4 8.4 0 0 0 12 1.8Zm0 5.3a3.1 3.1 0 1 1 0 6.2 3.1 3.1 0 0 1 0-6.2Z"/>' },
    'plus': { e: 0, d: '<path d="M10.3 4.2a1.7 1.7 0 0 1 3.4 0v6.1h6.1a1.7 1.7 0 0 1 0 3.4h-6.1v6.1a1.7 1.7 0 0 1-3.4 0v-6.1H4.2a1.7 1.7 0 0 1 0-3.4h6.1Z"/>' },
    'power': { e: 0, d: '<path d="M12 1.9c.83 0 1.5.67 1.5 1.5v8.2a1.5 1.5 0 0 1-3 0V3.4c0-.83.67-1.5 1.5-1.5ZM7.6 4.44a1.5 1.5 0 0 1 .1 2.02A6.6 6.6 0 1 0 18.6 12a6.58 6.58 0 0 0-2.3-5 1.5 1.5 0 1 1 1.94-2.28A9.58 9.58 0 0 1 21.6 12a9.6 9.6 0 1 1-16.2-6.98 1.5 1.5 0 0 1 2.2-.58Z"/>' },
    'receipt': { e: 1, d: '<path d="M4.4 1.6a1.4 1.4 0 0 0-1.4 1.4v18a1.4 1.4 0 0 0 2.1 1.21l2.15-1.24 2.15 1.24a1.4 1.4 0 0 0 1.4 0l2.15-1.24 2.15 1.24a1.4 1.4 0 0 0 1.4 0l2.15-1.24 2.15 1.24A1.4 1.4 0 0 0 21 21V3a1.4 1.4 0 0 0-2.1-1.21l-2.15 1.24-2.15-1.24a1.4 1.4 0 0 0-1.4 0L11.05 3.03 8.9 1.79a1.4 1.4 0 0 0-1.4 0L5.35 3.03 4.4 1.6Zm3.3 5.3h8.6a1.15 1.15 0 0 1 0 2.3H7.7a1.15 1.15 0 0 1 0-2.3Zm0 4.4h6a1.15 1.15 0 0 1 0 2.3h-6a1.15 1.15 0 0 1 0-2.3Z"/>' },
    'refresh': { e: 0, d: '<path d="M12 2.6a9.4 9.4 0 0 1 6.4 2.5V3.5a1.4 1.4 0 0 1 2.8 0v5a1.4 1.4 0 0 1-1.4 1.4h-5a1.4 1.4 0 0 1 0-2.8h1.86A6.5 6.5 0 0 0 5.75 13.8a1.45 1.45 0 1 1-2.78.83A9.4 9.4 0 0 1 12 2.6Zm7.63 8.2a1.45 1.45 0 0 1 1.4 1.06 9.4 9.4 0 0 1-15.43 8.04V21.4a1.4 1.4 0 1 1-2.8 0v-5A1.4 1.4 0 0 1 4.2 15h5a1.4 1.4 0 1 1 0 2.8H7.34a6.5 6.5 0 0 0 10.91-4.62 1.45 1.45 0 0 1 1.38-1.38Z"/>' },
    'search': { e: 1, d: '<path d="M10.8 2.6a8.2 8.2 0 1 1-4.53 15.04l-2.6 2.6a1.5 1.5 0 0 1-2.12-2.12l2.6-2.6A8.2 8.2 0 0 1 10.8 2.6Zm0 3a5.2 5.2 0 1 0 0 10.4 5.2 5.2 0 0 0 0-10.4Z"/>' },
    'shield': { e: 0, d: '<path d="M11.3 2.28a1.2 1.2 0 0 1 1.4 0C14.5 3.6 17.05 4.9 19 4.9A1.1 1.1 0 0 1 20.1 6v7c0 5.3-3.72 8-7.98 9.5a.5.5 0 0 1-.24 0C7.62 21 3.9 18.3 3.9 13V6A1.1 1.1 0 0 1 5 4.9c1.95 0 4.5-1.3 6.3-2.62Z"/>' },
    'sliders': { e: 0, d: '<path d="M4.9 2.4a1.3 1.3 0 0 1 1.3 1.3v4.06a3.4 3.4 0 0 1 0 6.48V20.3a1.3 1.3 0 1 1-2.6 0v-6.06a3.4 3.4 0 0 1 0-6.48V3.7a1.3 1.3 0 0 1 1.3-1.3Zm14.2 0a1.3 1.3 0 0 1 1.3 1.3v1.86a3.4 3.4 0 0 1 0 6.48V20.3a1.3 1.3 0 0 1-2.6 0v-8.26a3.4 3.4 0 0 1 0-6.48V3.7a1.3 1.3 0 0 1 1.3-1.3ZM12 2.4a1.3 1.3 0 0 1 1.3 1.3v9.66a3.4 3.4 0 0 1 0 6.48v.46a1.3 1.3 0 0 1-2.6 0v-.46a3.4 3.4 0 0 1 0-6.48V3.7A1.3 1.3 0 0 1 12 2.4Z"/>' },
    'store': { e: 0, d: '<path d="M5.05 2.4h13.9a1.6 1.6 0 0 1 1.46.95l1.9 4.27c.08.18.12.38.12.58a3.05 3.05 0 0 1-5.62 1.65 3.05 3.05 0 0 1-5.12 0 3.05 3.05 0 0 1-5.12 0 3.05 3.05 0 0 1-5.62-1.65c0-.2.04-.4.12-.58l1.9-4.27a1.6 1.6 0 0 1 1.46-.95Zm-1.6 9.7c.63.28 1.32.43 2.05.43.94 0 1.83-.25 2.6-.7.77.45 1.66.7 2.6.7l.3-.01.3.01c.94 0 1.83-.25 2.6-.7.77.45 1.66.7 2.6.7.73 0 1.42-.15 2.05-.44V19.6a2.2 2.2 0 0 1-2.2 2.2h-2.9v-5.2H8.55v5.2h-2.9a2.2 2.2 0 0 1-2.2-2.2Z"/>' },
    'swap': { e: 0, d: '<path d="M14.06 3.14a1.4 1.4 0 0 1 1.98 0l4.06 4.06a1.4 1.4 0 0 1-.99 2.39H3.3a1.4 1.4 0 0 1 0-2.8h12.43l-1.67-1.67a1.4 1.4 0 0 1 0-1.98ZM3.5 14.4h16.2a1.4 1.4 0 0 1 .99 2.39l-4.06 4.06a1.4 1.4 0 1 1-1.98-1.98l1.67-1.67H3.5a1.4 1.4 0 0 1 0-2.8Z"/>' },
    'tag': { e: 1, d: '<path d="M12.9 2H4.4A2.4 2.4 0 0 0 2 4.4v8.5c0 .64.25 1.25.7 1.7l6.7 6.7a2.4 2.4 0 0 0 3.4 0l7.5-7.5a2.4 2.4 0 0 0 0-3.4l-6.7-6.7A2.4 2.4 0 0 0 12.9 2ZM7.6 5.9a1.8 1.8 0 1 1 0 3.6 1.8 1.8 0 0 1 0-3.6Z"/>' },
    'trash': { e: 0, d: '<path d="M9.5 1.8h5a1.6 1.6 0 0 1 1.6 1.6v1h4.1a1.25 1.25 0 0 1 0 2.5H3.8a1.25 1.25 0 0 1 0-2.5h4.1v-1a1.6 1.6 0 0 1 1.6-1.6ZM5.55 9.4h12.9l-.78 11.05A2.4 2.4 0 0 1 15.28 22.7H8.72a2.4 2.4 0 0 1-2.39-2.25Z"/>' },
    'trend-up': { e: 0, d: '<path d="M14.6 4.4h5.6a1.4 1.4 0 0 1 1.4 1.4v5.6a1.4 1.4 0 0 1-2.8 0V9.18l-5.31 5.31a1.4 1.4 0 0 1-1.98 0L9 11.98l-5.01 5a1.4 1.4 0 1 1-1.98-1.98l6-6a1.4 1.4 0 0 1 1.98 0l2.51 2.51 4.32-4.31H14.6a1.4 1.4 0 1 1 0-2.8Z"/>' },
    'user': { e: 0, d: '<path d="M12 2.6a4.7 4.7 0 1 1 0 9.4 4.7 4.7 0 0 1 0-9.4ZM4 20.2c0-3.55 3.58-6.4 8-6.4s8 2.85 8 6.4v.4a1.4 1.4 0 0 1-1.4 1.4H5.4A1.4 1.4 0 0 1 4 20.6Z"/>' },
    'users': { e: 0, d: '<path d="M9 3.1a4.2 4.2 0 1 1 0 8.4 4.2 4.2 0 0 1 0-8.4Zm8.4.9a3.5 3.5 0 1 1 0 7 3.5 3.5 0 0 1 0-7ZM9 13.1c3.9 0 7 2.5 7 5.6v.9A1.4 1.4 0 0 1 14.6 21H3.4A1.4 1.4 0 0 1 2 19.6v-.9c0-3.1 3.1-5.6 7-5.6Zm8.4-.7c2.9 0 4.6 1.66 4.6 4.3v1.3a1.4 1.4 0 0 1-1.4 1.4h-2.53c.2-.44.33-.94.33-1.5v-.9c0-1.86-.75-3.5-1.97-4.6Z"/>' },
    'wallet': { e: 1, d: '<path d="M4.6 2.6A3.2 3.2 0 0 0 1.4 5.8v12.4a3.2 3.2 0 0 0 3.2 3.2h14.6a3.2 3.2 0 0 0 3.2-3.2v-1.6h-4.9a3.6 3.6 0 0 1 0-7.2h4.9V7.8a3.2 3.2 0 0 0-3.2-3.2H4.9a1 1 0 0 1 0-2h13.5V2.6Zm12.9 8.8a2.2 2.2 0 1 0 0 4.4h5.1v-4.4Zm.8 1.15a1.05 1.05 0 1 1 0 2.1 1.05 1.05 0 0 1 0-2.1Z"/>' },
    'warn': { e: 1, d: '<path d="M10.27 3.4a2 2 0 0 1 3.46 0l8.1 13.9A2 2 0 0 1 20.1 20.4H3.9a2 2 0 0 1-1.73-3.1ZM12 7.9a1.25 1.25 0 0 0-1.25 1.35l.32 3.9a.94.94 0 0 0 1.86 0l.32-3.9A1.25 1.25 0 0 0 12 7.9Zm0 8.9a1.35 1.35 0 1 0 0-2.7 1.35 1.35 0 0 0 0 2.7Z"/>' },
    'x-circle': { e: 1, d: '<path d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20ZM8.9 7.9 12 11l3.1-3.1a1.4 1.4 0 0 1 1.98 1.98L13.98 13l3.1 3.1a1.4 1.4 0 0 1-1.98 1.98L12 15l-3.1 3.08A1.4 1.4 0 0 1 6.92 16.1L10 13 6.92 9.88A1.4 1.4 0 0 1 8.9 7.9Z"/>' },
    'zone': { e: 0, d: '<path d="M8.9 2.6v16.6l-4.12 1.9A1.3 1.3 0 0 1 3 19.9V6.5a1.3 1.3 0 0 1 .78-1.19ZM10.9 2.6l4.2 1.72v16.6l-4.2-1.72Zm6.2 1.72 3.12-1.44A1.3 1.3 0 0 1 22 4.06v13.4a1.3 1.3 0 0 1-.78 1.19l-4.12 1.9Z"/>' },
    'sort': { e: 0, d: '<path d="M7 2.6a1.3 1.3 0 0 1 1.3 1.3v13.36l2-2a1.3 1.3 0 0 1 1.84 1.84l-4.22 4.22a1.3 1.3 0 0 1-1.84 0L1.86 17.1A1.3 1.3 0 0 1 3.7 15.26l2 2V3.9A1.3 1.3 0 0 1 7 2.6Zm10 18.8a1.3 1.3 0 0 1-1.3-1.3V6.74l-2 2a1.3 1.3 0 1 1-1.84-1.84l4.22-4.22a1.3 1.3 0 0 1 1.84 0l4.22 4.22A1.3 1.3 0 0 1 20.3 8.74l-2-2V20.1a1.3 1.3 0 0 1-1.3 1.3Z"/>' },
    'star': { e: 0, d: '<path d="M11.1 2.4a1 1 0 0 1 1.8 0l2.53 5.13 5.66.83a1 1 0 0 1 .56 1.7l-4.1 4 .97 5.64a1 1 0 0 1-1.45 1.05L12 18.1l-5.07 2.65a1 1 0 0 1-1.45-1.05l.97-5.64-4.1-4a1 1 0 0 1 .56-1.7l5.66-.83Z"/>' },
    'heart': { e: 0, d: '<path d="M12 21.2c-.3 0-.58-.11-.8-.32l-7.1-6.9C2.5 12.4 1.8 10.6 1.8 8.8A5.9 5.9 0 0 1 7.7 2.9c1.9 0 3.2.55 4.3 1.8 1.1-1.25 2.4-1.8 4.3-1.8a5.9 5.9 0 0 1 5.9 5.9c0 1.8-.7 3.6-2.3 5.18l-7.1 6.9c-.22.21-.5.32-.8.32Z"/>' },
    'heart-filled': { e: 0, d: '<path d="M12 21.2c-.3 0-.58-.11-.8-.32l-7.1-6.9C2.5 12.4 1.8 10.6 1.8 8.8A5.9 5.9 0 0 1 7.7 2.9c1.9 0 3.2.55 4.3 1.8 1.1-1.25 2.4-1.8 4.3-1.8a5.9 5.9 0 0 1 5.9 5.9c0 1.8-.7 3.6-2.3 5.18l-7.1 6.9c-.22.21-.5.32-.8.32Z"/>' },
    'flag': { e: 0, d: '<path d="M4.2 2a1.3 1.3 0 0 1 1.3 1.3v.15c1.9-1.05 3.7-.9 6.05-.2 2.55.76 4.15 1.1 5.75.4a1.6 1.6 0 0 1 2.25 1.46v7.4a1.6 1.6 0 0 1-.95 1.46c-2.35 1.04-4.5.52-7.05-.24-2.05-.62-3.9-.9-6.05.16v7.01a1.3 1.3 0 0 1-2.6 0V3.3A1.3 1.3 0 0 1 4.2 2Z"/>' },
    'avatar': { e: 1, d: '<path d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm0 4a3.4 3.4 0 1 1 0 6.8A3.4 3.4 0 0 1 12 6Zm-5.6 12.3c1.1-1.9 3.2-3.1 5.6-3.1s4.5 1.2 5.6 3.1a7.96 7.96 0 0 1-11.2 0Z"/>' },
    'car': { e: 1, d: '<path d="M6.4 4.6A2.4 2.4 0 0 0 4.2 6.1L2.5 10.3A2.6 2.6 0 0 0 1 12.66V16a1.6 1.6 0 0 0 1.6 1.6h.62a3.3 3.3 0 0 1 6.56 0h4.44a3.3 3.3 0 0 1 6.56 0h1.02A1.6 1.6 0 0 0 23 16v-2.9c0-1.3-.9-2.42-2.16-2.72l-3.7-.9-2.4-2.9a2.4 2.4 0 0 0-1.85-.88Zm.4 2.6h4.3v3.3H5.47Zm6.5 0h1.32c.24 0 .46.1.6.28l2.5 3.02h-4.42Z"/><circle cx="6.5" cy="17.9" r="2.1"/><circle cx="17.5" cy="17.9" r="2.1"/>' },
    'road': { e: 0, d: '<path d="M8.6 2.4h2.1v3.4H8.6ZM13.3 2.4h2.1v3.4h-2.1ZM8 2.4 5.36 20.4A1.4 1.4 0 0 0 6.74 22h.86a1.4 1.4 0 0 0 1.4-1.4V2.4Zm8 0v18.2A1.4 1.4 0 0 0 17.4 22h.86a1.4 1.4 0 0 0 1.38-1.6L17 2.4ZM10.95 8.2h2.1v3.6h-2.1Zm0 6h2.1v3.6h-2.1Z"/>' },
    'fuel': { e: 1, d: '<path d="M5.6 1.9A2.4 2.4 0 0 0 3.2 4.3v16.3H2.4a1.2 1.2 0 0 0 0 2.4h12a1.2 1.2 0 0 0 0-2.4h-.8V4.3a2.4 2.4 0 0 0-2.4-2.4Zm.2 2.9h5.2v3.4H5.8Zm9 1.55 2.55 2.5c.16.16.25.37.25.6V16a2.9 2.9 0 0 0 5.8 0v-2.5a1.2 1.2 0 0 0-2.4 0V16a.5.5 0 0 1-1 0v-6.55c0-.86-.35-1.7-.96-2.3l-2.55-2.5Z"/>' },
    'engine': { e: 0, d: '<path d="M9.6 2.4h4.8a1.1 1.1 0 0 1 0 2.2h-1.3v1.9h1.02c.66 0 1.29.26 1.75.73l1.13 1.13h1.9a1.4 1.4 0 0 1 1.4 1.4v1.32h.9a1.1 1.1 0 0 1 1.1 1.1v2.5a1.1 1.1 0 0 1-1.1 1.1h-.9v2.3a1.4 1.4 0 0 1-1.4 1.4h-3.03l-1.53 1.53c-.34.34-.8.53-1.28.53H10.2c-.48 0-.94-.19-1.28-.53L7.4 19.5H5.2a1.4 1.4 0 0 1-1.4-1.4v-2.1H2.6a1.1 1.1 0 0 1-1.1-1.1V9.7a1.1 1.1 0 0 1 1.1-1.1h1.2V7.5a1.4 1.4 0 0 1 1.4-1.4h5.1V4.6H9.6a1.1 1.1 0 1 1 0-2.2Z"/>' },
    'door': { e: 1, d: '<path d="M6.8 2A1.6 1.6 0 0 0 5.2 3.6V20H3.7a1.15 1.15 0 0 0 0 2.3h16.6a1.15 1.15 0 0 0 0-2.3h-1.5V3.6A1.6 1.6 0 0 0 17.2 2Zm8.3 9.1a1.4 1.4 0 1 1 0 2.8 1.4 1.4 0 0 1 0-2.8Z"/>' },
    'rotate': { e: 0, d: '<path d="M12 2.6a9.4 9.4 0 1 1-9.03 12.03 1.45 1.45 0 1 1 2.78-.82A6.5 6.5 0 1 0 7.5 7.06h1.86a1.4 1.4 0 0 1 0 2.8H4.3A1.4 1.4 0 0 1 2.9 8.46V3.5a1.4 1.4 0 0 1 2.8 0v1.44A9.36 9.36 0 0 1 12 2.6Z"/>' },
    'cart': { e: 0, d: '<path d="M1.4 2.2h2.4a1.4 1.4 0 0 1 1.37 1.11L5.42 5H21.1a1.4 1.4 0 0 1 1.37 1.7l-1.7 7.6a2.4 2.4 0 0 1-2.34 1.88H8.36a2.4 2.4 0 0 1-2.35-1.9L3.36 4.9l-.1-.3H1.4a1.2 1.2 0 0 1 0-2.4Z"/><circle cx="9" cy="20" r="1.9"/><circle cx="18" cy="20" r="1.9"/>' },
    'dollar': { e: 1, d: '<path d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm0 3.1c.6 0 1.1.5 1.1 1.1v.6h2.15a1.2 1.2 0 0 1 0 2.4H10.4a1 1 0 0 0 0 2h3.1a3.4 3.4 0 0 1 0 6.8h-.4v.6a1.1 1.1 0 0 1-2.2 0v-.6H8.75a1.2 1.2 0 0 1 0-2.4h4.75a1 1 0 1 0 0-2h-3.1a3.4 3.4 0 0 1 0-6.8h.5v-.6c0-.6.5-1.1 1.1-1.1Z"/>' },
    'hand-coins': { e: 1, d: '<path d="M17.2 1.6a3.7 3.7 0 1 1 0 7.4 3.7 3.7 0 0 1 0-7.4ZM4.5 12.6a1.4 1.4 0 0 1 .86.3L9.1 15.7h3.5a2 2 0 0 1 0 4h-2.7a1.05 1.05 0 0 1 0-2.1h2.7a.6.6 0 0 0 0-1.2H8.6a1.4 1.4 0 0 1-.86-.3L5 13.9v6.5a1.4 1.4 0 0 1-2.8 0V14a1.4 1.4 0 0 1 1.4-1.4Zm14.9 2.1a2.3 2.3 0 0 1 1.32 4.18L11.5 22.3a1.4 1.4 0 0 1-1.1-.02L7.2 20.9a1.4 1.4 0 0 1 1.14-2.56l2.62 1.16 8.03-2.6a.35.35 0 0 0-.2-.66l-4.86 1.53a1.4 1.4 0 1 1-.84-2.67l5.02-1.58c.1-.03.2-.05.29-.05Z"/>' },
    'truck': { e: 1, d: '<path d="M2.6 4.2A2.2 2.2 0 0 0 .4 6.4v9.4a2.2 2.2 0 0 0 2.2 2.2h.35a3.35 3.35 0 0 1 6.6 0h3.75V4.2Zm12.7 4h2.72c.7 0 1.36.33 1.78.9l2.42 3.28c.3.4.46.9.46 1.4v1.98a2.2 2.2 0 0 1-2.2 2.2h-.03a3.35 3.35 0 0 0-6.6 0h-.55v-9.4a.36.36 0 0 1 0-.36Zm1.9 2.2v2.5h3.05l-1.85-2.5Z"/><circle cx="6.25" cy="18.5" r="2.15"/><circle cx="17.75" cy="18.5" r="2.15"/>' },
    'gavel': { e: 0, d: '<path d="M15.9 1.5a1.4 1.4 0 0 1 1 .41l5.2 5.2a1.4 1.4 0 0 1 0 1.98l-2.1 2.1a1.4 1.4 0 0 1-1.98 0l-5.2-5.2a1.4 1.4 0 0 1 0-1.98l2.1-2.1a1.4 1.4 0 0 1 .98-.41ZM11.3 8.7l4 4-7.85 7.86a2.83 2.83 0 0 1-4-4Zm-8.1 11.1h9.5a1.1 1.1 0 0 1 0 2.2H3.2a1.1 1.1 0 0 1 0-2.2Z"/>' },
    'trend-down': { e: 0, d: '<path d="M20.2 8.2a1.4 1.4 0 0 1 1.4 1.4v5.6a1.4 1.4 0 0 1-1.4 1.4h-5.6a1.4 1.4 0 0 1 0-2.8h2.22l-4.32-4.31-2.51 2.51a1.4 1.4 0 0 1-1.98 0l-6-6a1.4 1.4 0 0 1 1.98-1.98l5.01 5 2.51-2.51a1.4 1.4 0 0 1 1.98 0l5.31 5.31V9.6a1.4 1.4 0 0 1 1.4-1.4Z"/>' },
    'cube': { e: 0, d: '<path d="M11.36 1.72a1.4 1.4 0 0 1 1.28 0l8.2 4.36-9 4.75-8.68-4.75Zm-8.86 6.6 8.1 4.43v9.2l-7.35-3.9A1.4 1.4 0 0 1 2.5 16.8Zm19 0v8.48a1.4 1.4 0 0 1-.75 1.24l-7.35 3.9v-9.2Z"/>' },
    'settings': { e: 1, d: '<path d="M10.4 1.6a1.8 1.8 0 0 0-1.77 1.48l-.2 1.13a8.4 8.4 0 0 0-1.5.87l-1.08-.4a1.8 1.8 0 0 0-2.18.8l-1.6 2.76a1.8 1.8 0 0 0 .4 2.28l.88.73a8.5 8.5 0 0 0 0 1.7l-.88.73a1.8 1.8 0 0 0-.4 2.28l1.6 2.77a1.8 1.8 0 0 0 2.18.79l1.08-.4c.47.34.97.63 1.5.87l.2 1.13a1.8 1.8 0 0 0 1.77 1.48h3.2a1.8 1.8 0 0 0 1.77-1.48l.2-1.13c.53-.24 1.03-.53 1.5-.87l1.08.4a1.8 1.8 0 0 0 2.18-.79l1.6-2.77a1.8 1.8 0 0 0-.4-2.28l-.88-.73a8.5 8.5 0 0 0 0-1.7l.88-.73a1.8 1.8 0 0 0 .4-2.28l-1.6-2.77a1.8 1.8 0 0 0-2.18-.79l-1.08.4a8.4 8.4 0 0 0-1.5-.87l-.2-1.13A1.8 1.8 0 0 0 13.6 1.6Zm1.6 6.9a3.5 3.5 0 1 1 0 7 3.5 3.5 0 0 1 0-7Z"/>' },
    'code': { e: 0, d: '<path d="M15.55 3.06a1.4 1.4 0 0 1 1.98 0l6 6a1.4 1.4 0 0 1 0 1.98l-6 6a1.4 1.4 0 0 1-1.98-1.98l5-5-5-5.02a1.4 1.4 0 0 1 0-1.98Zm-7.1 0a1.4 1.4 0 0 1 0 1.98l-5 5.02 5 5a1.4 1.4 0 1 1-1.98 1.98l-6-6a1.4 1.4 0 0 1 0-1.98l6-6a1.4 1.4 0 0 1 1.98 0Z" transform="translate(0 2)"/>' },
    'palette': { e: 1, d: '<path d="M12 1.8C6.37 1.8 1.8 6.37 1.8 12S6.37 22.2 12 22.2c1.5 0 2.7-1.2 2.7-2.7 0-.7-.27-1.33-.7-1.8a2.6 2.6 0 0 1 1.9-4.4h2.2a4.1 4.1 0 0 0 4.1-4.1c0-4.05-4.5-7.2-10.2-7.2ZM7.3 12.9a1.7 1.7 0 1 1 0 3.4 1.7 1.7 0 0 1 0-3.4Zm-.6-5.3a1.7 1.7 0 1 1 0 3.4 1.7 1.7 0 0 1 0-3.4Zm4.6-2.5a1.7 1.7 0 1 1 0 3.4 1.7 1.7 0 0 1 0-3.4Zm5.2.5a1.7 1.7 0 1 1 0 3.4 1.7 1.7 0 0 1 0-3.4Z"/>' },
    'wrench': { e: 0, d: '<path d="M16.9 1.7a6.9 6.9 0 0 0-6.34 9.63L2.5 19.4a2.8 2.8 0 0 0 3.96 3.96l8.07-8.07A6.9 6.9 0 0 0 22.7 6.15L19.4 9.44a1.6 1.6 0 0 1-2.26 0l-2.58-2.58a1.6 1.6 0 0 1 0-2.26l3.29-3.29a6.9 6.9 0 0 0-.95-.07Z" transform="translate(0 -1)"/>' },
    'lightbulb': { e: 0, d: '<path d="M12 1.6a7.6 7.6 0 0 0-4.4 13.8v1.1a1.4 1.4 0 0 0 1.4 1.4h6a1.4 1.4 0 0 0 1.4-1.4v-1.1A7.6 7.6 0 0 0 12 1.6ZM8.8 19.2h6.4a1.15 1.15 0 0 1 0 2.3H8.8a1.15 1.15 0 0 1 0-2.3Zm1.3 3.3h3.8a1.9 1.9 0 0 1-3.8 0Z"/>' },
    'link': { e: 0, d: '<path d="M14.1 3.6a5.5 5.5 0 0 1 7.78 7.78l-2.6 2.6a1.5 1.5 0 0 1-2.12-2.12l2.6-2.6a2.5 2.5 0 0 0-3.54-3.54l-2.6 2.6a1.5 1.5 0 1 1-2.12-2.12ZM9.9 20.4a5.5 5.5 0 0 1-7.78-7.78l2.6-2.6a1.5 1.5 0 0 1 2.12 2.12l-2.6 2.6a2.5 2.5 0 0 0 3.54 3.54l2.6-2.6a1.5 1.5 0 0 1 2.12 2.12ZM9.3 16.2a1.5 1.5 0 0 1 0-2.12l4.78-4.78a1.5 1.5 0 0 1 2.12 2.12L11.42 16.2a1.5 1.5 0 0 1-2.12 0Z"/>' },
    'grip': { e: 0, d: '<circle cx="9" cy="5" r="1.8"/><circle cx="15" cy="5" r="1.8"/><circle cx="9" cy="12" r="1.8"/><circle cx="15" cy="12" r="1.8"/><circle cx="9" cy="19" r="1.8"/><circle cx="15" cy="19" r="1.8"/>' },
    'eye-off': { e: 1, d: '<path d="M2.7 1.7a1.4 1.4 0 0 0-2 2l3.3 3.3C2.4 8.5 1.4 10.3 1 11.4a1.7 1.7 0 0 0 0 1.2c1 2.6 4.6 7 11 7 2 0 3.7-.42 5.16-1.06l3.14 3.14a1.4 1.4 0 0 0 2-2Zm5.8 9 4.8 4.8a3.9 3.9 0 0 1-4.8-4.8Z"/><path d="M12 4.4c-1.3 0-2.45.18-3.47.48l2.9 2.9A3.9 3.9 0 0 1 16.1 12c0 .22-.02.44-.05.65l3.5 3.5c1.6-1.5 2.6-3.3 3-4.4a1.7 1.7 0 0 0 0-1.2c-1-2.6-4.6-6.15-10.55-6.15Z"/>' },
    'folder': { e: 0, d: '<path d="M4 3.4h5.1c.66 0 1.28.32 1.66.86l1.2 1.74H20A2.4 2.4 0 0 1 22.4 8.4v10.2A2.4 2.4 0 0 1 20 21H4a2.4 2.4 0 0 1-2.4-2.4V5.8A2.4 2.4 0 0 1 4 3.4Z"/>' },
    'undo': { e: 0, d: '<path d="M4.4 4a1.4 1.4 0 0 1 1.4 1.4v1.44A9.4 9.4 0 1 1 2.97 14.63a1.45 1.45 0 1 1 2.78.82A6.5 6.5 0 1 0 7.5 8.46H9.2a1.4 1.4 0 0 1 0 2.8H4.3a1.4 1.4 0 0 1-1.4-1.4V5.4A1.4 1.4 0 0 1 4.4 4Z"/>' },
  }

  // short names scripts already use (aty_billing app names, Lucide/FontAwesome habits)
  const ALIAS = {
    checkCircle: 'check-circle',
    success: 'check-circle',
    xCircle: 'x-circle',
    error: 'x-circle',
    alert: 'warn',
    warning: 'warn',
    x: 'close',
    times: 'close',
    money: 'cash',
    bank: 'card',
    creditCard: 'card',
    inbox: 'import',
    download: 'import',
    send: 'export',
    upload: 'export',
    transfer: 'swap',
    building: 'briefcase',
    shop: 'store',
    time: 'clock',
    location: 'pin',
    map: 'zone',
    vehicle: 'car',
    garage: 'car',
    repair: 'wrench',
    tool: 'wrench',
    trophy: 'star',
    achievement: 'star',
    reward: 'star',
    favorite: 'heart',
    home: 'door',
    house: 'door',
    delivery: 'truck',
    police: 'shield',
    law: 'gavel',
    idea: 'lightbulb',
    box: 'cube',
    package: 'cube',
    filter: 'sliders',
    trend: 'trend-up',
    signal: 'gauge',
    dots: 'more',
    image: 'camera',
    photo: 'camera',
    globe: 'zone',
    hash: 'tag',
    pen: 'edit',
    down: 'chevron',
    right: 'chevron-right',
    left: 'chevron-left',
    users: 'users',
    userPlus: 'users',
  }

  // type → default icon. Tones live in notify.css (.k-<type>).
  const TYPE_ICON = {
    success: 'check-circle',
    error: 'x-circle',
    warning: 'warn',
    info: 'info',
    accent: 'bell',
  }

  const POSITIONS = new Set([
    'top-right',
    'top-left',
    'top-center',
    'bottom-right',
    'bottom-left',
    'bottom-center',
    'center-right',
    'center-left',
  ])

  const IMAGE_SRC = /^(nui:\/\/|https?:\/\/|data:image\/)/i
  const SVGNS = 'http://www.w3.org/2000/svg'

  const cfg = { position: 'top-right', maxVisible: 5 }
  const toasts = new Map() // id → toast, insertion order = oldest first
  const aliases = new Map() // id merged into another toast → that toast's id
  const stacks = {}
  let paused = false
  let wasActive = false

  // ── NUI bridge ───────────────────────────────────────────────────────────

  function post(name, body) {
    if (!IN_GAME) return
    fetch(`https://${RES}/${name}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify(body || {}),
    }).catch(() => {})
  }

  // Lua runs the pause-menu watcher only while something is on screen.
  function report() {
    const on = toasts.size > 0
    if (on === wasActive) return
    wasActive = on
    post('notifyActive', { active: on })
  }

  // ── helpers ──────────────────────────────────────────────────────────────

  function rescale() {
    // aty_billing's stage rule, floored so 720p stays readable
    const s = Math.min(window.innerWidth / 1920, window.innerHeight / 1080) || 1
    docEl.style.setProperty('--s', String(Math.min(2, Math.max(0.75, s))))
  }

  function hexRgb(hex) {
    const m = /^#?([a-f\d]{2})([a-f\d]{2})([a-f\d]{2})$/i.exec(typeof hex === 'string' ? hex : '')
    return m ? `${parseInt(m[1], 16)}, ${parseInt(m[2], 16)}, ${parseInt(m[3], 16)}` : null
  }

  function str(v, max) {
    if (v === undefined || v === null || v === false) return ''
    const s = String(v).trim()
    return s.length > max ? s.slice(0, max - 1) + '…' : s
  }

  function resolve(id) {
    const key = String(id)
    return aliases.get(key) || key
  }

  // GTA colour codes → spans. ~s~ resets, ~w~ back to white, ~h~ toggles bold,
  // ~n~ breaks the line; every other ~x~ token is dropped.
  const CODE = /~([a-zA-Z])~/g
  function fill(el, text) {
    el.textContent = ''
    if (!text) return
    if (text.indexOf('~') === -1) {
      el.textContent = text
      return
    }
    let color = null
    let bold = false
    let last = 0
    const push = (chunk) => {
      if (!chunk) return
      if (!color && !bold) {
        el.appendChild(document.createTextNode(chunk))
        return
      }
      const span = document.createElement('span')
      if (color) span.className = 'c-' + color
      if (bold) span.classList.add('is-b')
      span.textContent = chunk
      el.appendChild(span)
    }
    CODE.lastIndex = 0
    let m
    while ((m = CODE.exec(text))) {
      push(text.slice(last, m.index))
      last = CODE.lastIndex
      const k = m[1].toLowerCase()
      if (k === 'n') push('\n')
      else if (k === 'h') bold = !bold
      else if (k === 's') {
        color = null
        bold = false
      } else if (k === 'w') color = null
      else if ('rgbyopqcm'.indexOf(k) !== -1) color = k
    }
    push(text.slice(last))
  }

  function iconName(t) {
    if (typeof t.icon === 'string') {
      const n = ALIAS[t.icon] || t.icon
      if (ICONS[n]) return n
    }
    return TYPE_ICON[t.type] || 'info'
  }

  function svg(name) {
    const ic = ICONS[name] || ICONS.info
    const el = document.createElementNS(SVGNS, 'svg')
    el.setAttribute('viewBox', '0 0 24 24')
    el.setAttribute('fill', 'currentColor')
    el.setAttribute('aria-hidden', 'true')
    if (ic.e) {
      el.setAttribute('fill-rule', 'evenodd')
      el.setAttribute('clip-rule', 'evenodd')
    }
    el.innerHTML = ic.d // constant kit markup, never caller text
    return el
  }

  // ── toast model ──────────────────────────────────────────────────────────

  // Copies the fields a caller may set. `full` = replace (unset fields reset).
  function assign(t, n, full) {
    const has = (k) => full || Object.prototype.hasOwnProperty.call(n, k)
    if (has('type')) t.type = TYPE_ICON[n.type] ? n.type : 'info'
    if (has('title')) t.title = str(n.title, 120)
    if (has('message')) t.message = str(n.message, 600)
    if (has('icon')) t.icon = n.icon === false ? false : typeof n.icon === 'string' ? n.icon : null
    if (has('image')) t.image = typeof n.image === 'string' && IMAGE_SRC.test(n.image) ? n.image : null
    if (has('color')) {
      const rgb = hexRgb(n.color)
      t.color = rgb ? { hex: '#' + String(n.color).replace('#', ''), rgb } : null
    }
    if (has('progress')) {
      const p = n.progress
      t.progress = p === true ? true : typeof p === 'number' && isFinite(p) ? Math.max(0, Math.min(100, p)) : null
    }
    if (has('persistent') || has('duration')) {
      const d = Number(n.duration)
      t.persistent = n.persistent === true || (has('duration') && d === 0)
      t.duration = t.persistent ? 0 : isFinite(d) && d > 0 ? Math.max(1000, Math.min(60000, d)) : t.duration || 5000
    }
  }

  function keyOf(t) {
    return `${t.pos}|${t.type}|${t.title}|${t.message}|${t.icon || ''}`
  }

  function build(t) {
    const slot = document.createElement('div')
    slot.className = 'an-slot'
    const el = document.createElement('div')
    el.className = 'an-toast is-enter'
    const chip = document.createElement('span')
    chip.className = 'an-chip'
    const tx = document.createElement('div')
    tx.className = 'an-tx'
    const head = document.createElement('div')
    head.className = 'an-head'
    const title = document.createElement('div')
    title.className = 'an-title'
    const cnt = document.createElement('span')
    cnt.className = 'an-cnt'
    cnt.hidden = true
    const desc = document.createElement('div')
    desc.className = 'an-desc'
    const prog = document.createElement('div')
    prog.className = 'an-prog'
    prog.hidden = true
    const bar = document.createElement('i')
    prog.appendChild(bar)
    head.append(title, cnt)
    tx.append(head, desc, prog)
    el.append(chip, tx)
    slot.appendChild(el)
    t.slot = slot
    t.el = el
    t.r = { chip, title, cnt, desc, prog, bar, timer: null }
  }

  function paintChip(t) {
    const chip = t.r.chip
    if (t.icon === false && !t.image) {
      chip.hidden = true
      chip.dataset.k = ''
      return
    }
    chip.hidden = false
    const k = t.image ? 'img:' + t.image : 'ico:' + iconName(t)
    if (chip.dataset.k === k) return
    chip.dataset.k = k
    chip.textContent = ''
    if (t.image) {
      const img = new Image()
      img.alt = ''
      img.decoding = 'async'
      // a missing item picture falls back to the type icon instead of an empty tile
      img.onerror = () => {
        t.image = null
        paintChip(t)
      }
      img.src = t.image
      chip.appendChild(img)
    } else {
      chip.appendChild(svg(iconName(t)))
    }
  }

  function paint(t) {
    const { el, r } = t
    for (const c of Array.from(el.classList)) if (c.startsWith('k-')) el.classList.remove(c)
    el.classList.add('k-' + t.type)
    if (t.color) {
      el.style.setProperty('--c', t.color.hex)
      el.style.setProperty('--ci', t.color.rgb)
    } else {
      el.style.removeProperty('--c')
      el.style.removeProperty('--ci')
    }
    paintChip(t)
    // No title: the message is the headline (aty_billing title-only toasts).
    fill(r.title, t.title || t.message)
    const sub = t.title ? t.message : ''
    r.desc.hidden = !sub
    fill(r.desc, sub)
    r.cnt.hidden = t.count < 2
    r.cnt.textContent = t.count > 99 ? '99+' : '×' + t.count
    if (t.progress === null || t.progress === undefined) {
      r.prog.hidden = true
    } else {
      r.prog.hidden = false
      r.prog.classList.toggle('is-busy', t.progress === true)
      if (t.progress !== true) r.bar.style.width = t.progress + '%'
    }
  }

  // ── timers ───────────────────────────────────────────────────────────────

  function arm(t, restart) {
    clearTimeout(t.timer)
    t.timer = null
    if (restart) t.remaining = t.duration
    if (!t.duration || paused || t.leaving) return
    t.startedAt = Date.now()
    t.timer = setTimeout(() => remove(t.id), Math.max(0, t.remaining))
  }

  // the draining line under the card, restarted from full
  function drain(t) {
    if (t.r.timer) t.r.timer.remove()
    t.r.timer = null
    if (!t.duration) return
    const line = document.createElement('i')
    line.className = 'an-timer'
    line.style.animationDuration = t.duration + 'ms'
    t.el.appendChild(line)
    t.r.timer = line
  }

  function setPaused(p) {
    if (p === paused) return
    paused = p
    root.classList.toggle('is-paused', p)
    for (const t of toasts.values()) {
      if (p) {
        if (t.timer) {
          clearTimeout(t.timer)
          t.timer = null
          t.remaining -= Date.now() - t.startedAt
        }
      } else {
        arm(t, false)
      }
    }
  }

  // ── stack ────────────────────────────────────────────────────────────────

  function stackFor(pos) {
    let s = stacks[pos]
    if (!s) {
      s = document.createElement('div')
      s.className = 'an-stack'
      s.dataset.pos = pos
      root.appendChild(s)
      stacks[pos] = s
    }
    return s
  }

  // Keeps a position under cfg.maxVisible: oldest timed toast goes first,
  // a wall of persistent ones gives up its oldest.
  function makeRoom(pos) {
    const live = Array.from(toasts.values()).filter((t) => t.pos === pos)
    let over = live.length - cfg.maxVisible + 1
    for (const t of live) {
      if (over <= 0) return
      if (!t.persistent) {
        remove(t.id)
        over--
      }
    }
    for (const t of live) {
      if (over <= 0) return
      if (toasts.has(t.id)) {
        remove(t.id)
        over--
      }
    }
  }

  function enter(t) {
    const slot = t.slot
    const h = slot.offsetHeight
    slot.classList.add('is-sizing')
    slot.style.height = '0px'
    slot.style.paddingTop = '0px'
    slot.style.paddingBottom = '0px'
    void slot.offsetHeight
    slot.style.height = h + 'px'
    slot.style.paddingTop = ''
    slot.style.paddingBottom = ''
    t.el.classList.remove('is-enter')
    // timers, not transitionend: a frame that renders nothing never fires it
    setTimeout(() => {
      if (t.leaving) return
      slot.style.height = ''
      slot.classList.remove('is-sizing')
    }, 280)
  }

  function bump(t) {
    t.el.classList.remove('is-bump')
    void t.el.offsetWidth
    t.el.classList.add('is-bump')
  }

  // ── operations ───────────────────────────────────────────────────────────

  // One more of the same: the badge counts up, the card pulses and its countdown starts over.
  function repeat(t) {
    t.count += 1
    paint(t)
    arm(t, true)
    drain(t)
    bump(t)
  }

  function add(n) {
    const id = String(n.id)
    const live = toasts.get(resolve(id))
    if (live) {
      // Same id again. Unchanged = the event happened once more, count it; changed =
      // a new state of that card (Uploading 40% → 60%), replace it in place.
      const probe = { duration: live.duration }
      assign(probe, n, true)
      probe.pos = live.pos
      if (n.dedupe !== false && probe.progress === null && live.progress === null && keyOf(probe) === live.key) {
        repeat(live)
      } else {
        update(live.id, n, true)
      }
      return
    }

    const t = { id, count: 1, leaving: false, timer: null, duration: 5000, resource: n.resource || null }
    assign(t, n, true)
    if (!t.title && !t.message && t.progress === null) return
    t.pos = POSITIONS.has(n.position) ? n.position : cfg.position
    t.key = keyOf(t)

    // The same notification while it is still up — from any script — is stacked onto
    // that card (×2, ×3 …) instead of pushing a copy down the column. Progress cards are
    // states of one job, never repeats; a caller that wants copies passes dedupe = false.
    if (n.auto && n.dedupe !== false && t.progress === null) {
      for (const o of toasts.values()) {
        if (o.key === t.key && o.progress === null) {
          aliases.set(id, o.id)
          repeat(o)
          return
        }
      }
    }

    build(t)
    paint(t)
    makeRoom(t.pos)
    stackFor(t.pos).appendChild(t.slot)
    toasts.set(id, t)
    enter(t)
    drain(t)
    arm(t, true)
    report()
  }

  function update(id, patch, full) {
    const t = toasts.get(resolve(id))
    if (!t || t.leaving || !patch) return
    const timing = full || 'duration' in patch || 'persistent' in patch
    assign(t, patch, full)
    if (full) {
      t.count = 1
      t.resource = patch.resource || t.resource
    }
    t.key = keyOf(t)
    paint(t)
    if (timing) {
      arm(t, true)
      drain(t)
    }
    if (full) bump(t)
  }

  function remove(id) {
    const t = toasts.get(resolve(id))
    if (!t || t.leaving) return
    t.leaving = true
    clearTimeout(t.timer)
    toasts.delete(t.id)
    for (const [a, b] of aliases) if (b === t.id) aliases.delete(a)

    const slot = t.slot
    slot.style.height = slot.offsetHeight + 'px'
    slot.classList.add('is-sizing')
    t.el.classList.add('is-leave')
    setTimeout(() => {
      slot.style.height = '0px'
      slot.style.paddingTop = '0px'
      slot.style.paddingBottom = '0px'
    }, 110)
    setTimeout(() => slot.remove(), 400)
    report()
  }

  function clear(resource) {
    for (const t of Array.from(toasts.values())) {
      if (!resource || t.resource === resource) remove(t.id)
    }
  }

  function configure(c) {
    if (POSITIONS.has(c.position)) cfg.position = c.position
    const max = Number(c.maxVisible)
    if (isFinite(max) && max >= 1) cfg.maxVisible = Math.min(10, Math.floor(max))
    const rgb = hexRgb(c.accent)
    if (rgb) {
      docEl.style.setProperty('--accent', '#' + String(c.accent).replace('#', ''))
      docEl.style.setProperty('--accent-rgb', rgb)
    }
  }

  window.addEventListener('message', (e) => {
    const d = e.data
    if (!d || d.action !== 'aty_notify') return
    switch (d.op) {
      case 'add':
        if (d.n && d.n.id !== undefined) add(d.n)
        break
      case 'update':
        update(d.id, d.patch, false)
        break
      case 'remove':
        remove(d.id)
        break
      case 'clear':
        clear(d.resource)
        break
      case 'visible':
        root.classList.toggle('is-hidden', d.visible === false)
        setPaused(d.visible === false)
        break
      case 'config':
        configure(d.cfg || {})
        break
    }
  })

  window.addEventListener('resize', rescale)
  rescale()
  post('notifyReady', {})

  // ── browser preview: open ui/index.html?demo ─────────────────────────────
  if (!IN_GAME && /[?&]demo\b/.test(location.search)) {
    docEl.classList.add('an-dev')
    const say = (n) => window.postMessage({ action: 'aty_notify', op: 'add', n }, '*')
    let seq = 0
    const demo = [
      { type: 'success', title: 'Fatura ödendi', message: 'INV-2041 · $1,250 hesabınızdan çekildi' },
      { type: 'error', message: 'Yeterli paran yok.' },
      { type: 'warning', title: 'Gecikme', message: 'INV-1987 için son ödeme ~y~yarın~s~.' },
      { type: 'info', title: 'Yeni fatura', message: 'Los Santos Customs size bir fatura gönderdi.' },
      { type: 'accent', icon: 'receipt', title: 'Fatura iptal edildi', message: 'INV-2002' },
    ]
    demo.forEach((n, i) => setTimeout(() => say({ id: 'demo' + ++seq, auto: true, duration: 60000, ...n }), 250 + i * 220))
    setTimeout(() => say({ id: 'demo-up', title: 'Yükleniyor', message: 'Ekran görüntüsü gönderiliyor', progress: 35, persistent: true, icon: 'camera' }), 1600)
    setTimeout(() => say({ id: 'demo' + ++seq, auto: true, type: 'error', message: 'Yeterli paran yok.' }), 2000)
  }
})()
