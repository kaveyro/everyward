// Kopfloses Chrome verweigert Pointer Lock. Dieser Ersatz verhaelt sich wie das Original, damit der Test den Weg mit gefangener Maus gehen kann.
(() => { window.ERSATZ = 1; let e = null; const m = () => document.dispatchEvent(new Event('pointerlockchange')); Object.defineProperty(document, 'pointerLockElement', { get: () => e });
Element.prototype.requestPointerLock = function () { e = this; setTimeout(m); return Promise.resolve(); }; Document.prototype.exitPointerLock = () => { if (e) { e = null; setTimeout(m); } }; })();
