// Mengisi JWT_SECRET acak di .env. Kunci yang sudah ada tidak diganti.
const { randomBytes } = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');

const file = path.join(__dirname, '..', '.env');
const text = fs.existsSync(file) ? fs.readFileSync(file, 'utf8') : '';

if (/^JWT_SECRET=[ \t]*\S+/m.test(text)) {
  console.log('JWT_SECRET sudah ada, tidak diubah');
} else {
  const rest = text.replace(/^JWT_SECRET=.*(\r?\n|$)/gm, '').trimEnd();
  const line = `JWT_SECRET=${randomBytes(48).toString('hex')}`;
  fs.writeFileSync(file, `${rest ? `${rest}\n` : ''}${line}\n`);
  console.log('JWT_SECRET ditambahkan ke .env');
}
