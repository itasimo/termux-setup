// qr.js — print a compact QR code for a string, but only if it fits the
// terminal. Usage:  node qr.js "<text>" [cols]
// Uses qrcode-terminal's `small` mode (half-height blocks). If the code would
// be wider than <cols> columns it would wrap and become unscannable, so we
// print nothing and exit 3 — the caller then shows the plain link instead.
const qrcode = require('qrcode-terminal');
const text = process.argv[2];
const cols = parseInt(process.argv[3] || '0', 10);
if (!text) process.exit(0);
qrcode.generate(text, { small: true }, function (out) {
  const width = out.split('\n').reduce((m, l) => Math.max(m, [...l].length), 0);
  if (cols && width > cols) process.exit(3); // too wide for this terminal
  process.stdout.write(out.replace(/\n$/, '') + '\n');
});
