const express = require('express');
const router = express.Router();
const pool = require('../config/db');
const bcrypt = require('bcryptjs');

// REGISTER
router.post('/register', async (req, res) => {
  try {
    let { email, password, role } = req.body;

    email = String(email).trim().toLowerCase();
    password = String(password).trim();
    role = role ? String(role).trim().toLowerCase() : 'student';

    if (!email || !password) {
      return res.status(400).json({
        error: 'E-posta ve şifre zorunludur',
      });
    }

    const existingUser = await pool.query(
      'SELECT id FROM users WHERE LOWER(TRIM(email)) = $1',
      [email]
    );

    if (existingUser.rows.length > 0) {
      return res.status(400).json({
        error: 'Bu e-posta zaten kayıtlı',
      });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const result = await pool.query(
      `INSERT INTO users (email, password, role)
       VALUES ($1, $2, $3)
       RETURNING id, email, role, created_at`,
      [email, hashedPassword, role]
    );

    return res.status(201).json({
      message: 'Kayıt başarılı',
      user: result.rows[0],
    });
  } catch (error) {
    console.error('Register hatası:', error);
    return res.status(500).json({
      error: 'Kayıt işlemi başarısız',
    });
  }
});

// LOGIN
router.post('/login', async (req, res) => {
  try {
    let { email, password } = req.body;

    email = String(email).trim().toLowerCase();
    password = String(password).trim();

    if (!email || !password) {
      return res.status(400).json({
        error: 'E-posta ve şifre zorunludur',
      });
    }

    const result = await pool.query(
      'SELECT * FROM users WHERE LOWER(TRIM(email)) = $1',
      [email]
    );

    if (result.rows.length === 0) {
      return res.status(400).json({
        error: 'Kullanıcı bulunamadı',
      });
    }

    const user = result.rows[0];

    const isMatch = await bcrypt.compare(password, user.password);

    if (!isMatch) {
      return res.status(400).json({
        error: 'Şifre hatalı',
      });
    }

    return res.json({
      message: 'Giriş başarılı',
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
      },
    });
  } catch (error) {
    console.error('Login hatası:', error);
    return res.status(500).json({
      error: 'Giriş işlemi başarısız',
    });
  }
});

module.exports = router;