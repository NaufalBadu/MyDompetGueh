# Backend DompetKos

REST API (Node.js, Express, MySQL). Butuh Node.js 20 ke atas dan MySQL atau
MariaDB yang sedang jalan (XAMPP juga bisa).

```
cd backend
npm install
copy .env.example .env    (Linux/macOS: cp .env.example .env)
npm run db:setup
npm run secret
npm start
```

Buka http://localhost:3000/api/health. Hasil yang benar:

```
{"status":"ok","database":"connected"}
```

Tes (tidak butuh MySQL): `npm test`

## Akun

| Method | Endpoint | Isi JSON | Balasan |
|---|---|---|---|
| POST | `/api/auth/register` | `name`, `email`, `password` | 201, `token` dan `user` |
| POST | `/api/auth/login` | `email`, `password` | 200, `token` dan `user` |

Kata sandi 8 sampai 72 karakter. Token berlaku 30 hari dan dikirim lewat
header `Authorization: Bearer <token>`. Tanpa token yang sah, `/api/backups`
dibalas 401. Daftar dan login dibatasi 20 percobaan gagal per 15 menit.
