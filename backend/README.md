# Backend DompetKos

REST API (Node.js, Express, MySQL). Butuh Node.js 20 ke atas dan MySQL atau
MariaDB yang sedang jalan (XAMPP juga bisa).

```
cd backend
npm install
copy .env.example .env    (Linux/macOS: cp .env.example .env)
npm run db:setup
npm start
```

Buka http://localhost:3000/api/health. Hasil yang benar:

```
{"status":"ok","database":"connected"}
```

Tes (tidak butuh MySQL): `npm test`
