const express = require('express');
const router  = express.Router();
const bcrypt  = require('bcrypt');
const jwt     = require('jsonwebtoken');
const { OAuth2Client } = require('google-auth-library');
const { db }  = require('../db');

const JWT_SECRET      = process.env.JWT_SECRET      || 'CHANGE_THIS_SECRET';
const GOOGLE_CLIENT_ID = process.env.GOOGLE_CLIENT_ID || '';
const googleClient    = new OAuth2Client(GOOGLE_CLIENT_ID);


// Register with email/password
router.post('/register', async (req, res) => {
  const { email, password } = req.body;
  if (!email || !password)
    return res.status(400).json({ error: 'Email and password required' });

  try {
    const hashed = await bcrypt.hash(password, 10);
    const stmt   = db.prepare('INSERT INTO users (email, password) VALUES (?, ?)');
    stmt.run(email, hashed, function (err) {
      if (err) return res.status(400).json({ error: 'User already exists' });
      const user  = { id: this.lastID, email };
      const token = jwt.sign(user, JWT_SECRET);
      res.json({ user, token });
    });
  } catch (e) {
    res.status(500).json({ error: 'Server error' });
  }
});

router.post('/login', async (req, res) => {
  const { email, password } = req.body;
  if (!email || !password)
    return res.status(400).json({ error: 'Email and password required' });

  db.get('SELECT * FROM users WHERE email = ?', [email], async (err, row) => {
    if (err)  return res.status(500).json({ error: 'DB error' });
    if (!row) return res.status(401).json({ error: 'Invalid credentials' });


    if (!row.password)
      return res.status(401).json({ error: 'Use Google Sign-In for this account' });

    const match = await bcrypt.compare(password, row.password);
    if (!match) return res.status(401).json({ error: 'Invalid credentials' });

    const user  = { id: row.id, email: row.email };
    const token = jwt.sign(user, JWT_SECRET);
    res.json({ user, token });
  });
});

router.post('/google', async (req, res) => {
  const { idToken } = req.body;
  if (!idToken) return res.status(400).json({ error: 'idToken required' });

  try {
    const ticket  = await googleClient.verifyIdToken({
      idToken,
      audience: GOOGLE_CLIENT_ID || undefined,
    });
    const payload  = ticket.getPayload();
    const email    = payload.email;
    const googleId = payload.sub;

    db.get(
      'SELECT * FROM users WHERE google_id = ? OR email = ?',
      [googleId, email],
      (err, row) => {
        if (err) return res.status(500).json({ error: 'DB error' });

        if (row) {
          if (!row.google_id) {
            db.run('UPDATE users SET google_id = ? WHERE id = ?', [googleId, row.id]);
          }
          const user  = { id: row.id, email: row.email };
          const token = jwt.sign(user, JWT_SECRET);
          return res.json({ user, token });
        }

        const stmt = db.prepare('INSERT INTO users (email, google_id) VALUES (?, ?)');
        stmt.run(email, googleId, function (err2) {
          if (err2) return res.status(500).json({ error: 'DB insert error' });
          const user  = { id: this.lastID, email };
          const token = jwt.sign(user, JWT_SECRET);
          res.json({ user, token });
        });
      }
    );
  } catch (e) {
    console.error(e);
    res.status(400).json({ error: 'Invalid idToken' });
  }
});

router.post('/biometric', (req, res) => {
  const { biometricToken } = req.body;
  if (!biometricToken)
    return res.status(400).json({ error: 'biometricToken required' });

  try {

    const decoded = jwt.verify(biometricToken, JWT_SECRET);

    // Confirm user still exists in DB
    db.get('SELECT id, email FROM users WHERE id = ?', [decoded.id], (err, row) => {
      if (err)  return res.status(500).json({ error: 'DB error' });
      if (!row) return res.status(401).json({ error: 'User not found' });

      const user     = { id: row.id, email: row.email };
      const newToken = jwt.sign(user, JWT_SECRET);
      res.json({ user, token: newToken });
    });
  } catch (e) {
    res.status(401).json({ error: 'Invalid or expired biometricToken' });
  }
});

module.exports = router;
