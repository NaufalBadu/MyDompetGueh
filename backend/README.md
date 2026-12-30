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

## Cadangan

Semua wajib pakai token. Pengguna hanya melihat cadangannya sendiri.

| Method | Endpoint | Isi JSON | Balasan |
|---|---|---|---|
| POST | `/api/backups` | `name`, `data` | 201, `id` dan `name` |
| GET | `/api/backups` | | daftar `id`, `name`, `size`, `createdAt` |
| GET | `/api/backups/:id` | | `id`, `name`, `data`, `createdAt` |
| PUT | `/api/backups/:id` | `name` | `id` dan `name` |
| DELETE | `/api/backups/:id` | | 204 |

`data` adalah teks JSON hasil ekspor aplikasi, paling besar 5 MB. Kalau
cadangan besar ditolak, naikkan `max_allowed_packet` MySQL (bawaan XAMPP
hanya 1 MB) menjadi `16M`.
