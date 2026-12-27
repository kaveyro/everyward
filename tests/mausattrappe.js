// Laeuft in jedem Testbrowser vor der Seite: Auch ein unsichtbares Chrome sperrt sonst die echte Maus des Rechners ein. Hier wird die Erfassung nur gespielt.
(() => { let w = null; const melde = () => setTimeout(() => document.dispatchEvent(new Event('pointerlockchange')), 0);
Element.prototype.requestPointerLock = function () { w = this; melde(); return Promise.resolve(); }; Document.prototype.exitPointerLock = function () { if (w) { w = null; melde(); } };
Object.defineProperty(Document.prototype, 'pointerLockElement', { configurable: true, get: () => w }); window.MAUSATTRAPPE = true; })();
