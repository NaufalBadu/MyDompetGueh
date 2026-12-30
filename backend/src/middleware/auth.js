const jwt = require('jsonwebtoken');

/** Menolak permintaan tanpa token sah. Id pengguna ditaruh di req.userId. */
function requireAuth(secret) {
  return (req, res, next) => {
    const [scheme, token] = (req.get('authorization') || '').split(' ');
    if (scheme !== 'Bearer' || !token) {
      return res.status(401).json({ message: 'Silakan login dulu' });
    }
    try {
      const payload = jwt.verify(token, secret, { algorithms: ['HS256'] });
      req.userId = Number(payload.sub);
    } catch {
      return res
        .status(401)
        .json({ message: 'Sesi tidak berlaku, silakan login lagi' });
    }
    next();
  };
}

module.exports = { requireAuth };
