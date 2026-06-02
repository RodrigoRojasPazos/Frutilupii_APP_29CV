const express = require('express');
const router = express.Router();
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const { OAuth2Client } = require('google-auth-library');
const { db } = require('../db');

const JWT_SECRET = process.env.JWT_SECRET || 'CHANGE_THIS_SECRET';
const GOOGLE_CLIENT_ID = process.env.GOOGLE_CLIENT_ID || '';
const googleClient = new OAuth2Client(GOOGLE_CLIENT_ID);

// Register with email/password
router.post('/register', async (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) return res.status(400).json({ error: 'Email and password required' });

  try {
    const hashed = await bcrypt.hash(password, 10);
    const stmt = db.prepare('INSERT INTO users (email, password) VALUES (?, ?)');
    stmt.run(email, hashed, function (err) {
      if (err) {
        return res.status(400).json({ error: 'User already exists' });
      }
      const user = { id: this.lastID, email };
      const token = jwt.sign(user, JWT_SECRET);
      res.json({ user, token });
    });
  } catch (e) {
    res.status(500).json({ error: 'Server error' });
  }
});

// Google Sign-In: client sends idToken
router.post('/google', async (req, res) => {
  const { idToken } = req.body;
  if (!idToken) return res.status(400).json({ error: 'idToken required' });

  try {
    const ticket = await googleClient.verifyIdToken({ idToken, audience: GOOGLE_CLIENT_ID || undefined });
    const payload = ticket.getPayload();
    const email = payload.email;
    const googleId = payload.sub;

    // Check if user exists
    db.get('SELECT * FROM users WHERE google_id = ? OR email = ?', [googleId, email], (err, row) => {
      if (err) return res.status(500).json({ error: 'DB error' });

      if (row) {
        // existing user
        const user = { id: row.id, email: row.email };
        const token = jwt.sign(user, JWT_SECRET);
        return res.json({ user, token });
      }

      // create new user
      const stmt = db.prepare('INSERT INTO users (email, google_id) VALUES (?, ?)');
      stmt.run(email, googleId, function (err2) {
        if (err2) return res.status(500).json({ error: 'DB insert error' });
        const user = { id: this.lastID, email };
        const token = jwt.sign(user, JWT_SECRET);
        res.json({ user, token });
      });
    });
  } catch (e) {
    console.error(e);
    res.status(400).json({ error: 'Invalid idToken' });
  }
});

module.exports = router;
