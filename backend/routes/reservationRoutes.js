const express = require('express');
const router = express.Router();
const pool = require('../config/db');

// TÜM REZERVASYONLARI GETİR (ADMIN)
router.get('/', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT * FROM reservations ORDER BY date ASC, start_minutes ASC'
    );

    res.json(result.rows);
  } catch (error) {
    console.error('Tüm rezervasyonları getirme hatası:', error);
    res.status(500).json({
      error: 'Rezervasyonlar alınamadı',
    });
  }
});

// REZERVASYON EKLE
router.post('/', async (req, res) => {
  try {
    let {
      user_email,
      machine_name,
      reservation_type,
      duration,
      time,
      start_minutes,
      end_minutes,
      date,
    } = req.body;

    user_email = String(user_email).trim().toLowerCase();
    machine_name = String(machine_name).trim();
    reservation_type = String(reservation_type).trim().toLowerCase();
    time = String(time).trim();
    date = String(date).trim();
    duration = Number(duration);
    start_minutes = Number(start_minutes);
    end_minutes = Number(end_minutes);

    if (
      !user_email ||
      !machine_name ||
      !reservation_type ||
      !duration ||
      !time ||
      Number.isNaN(start_minutes) ||
      Number.isNaN(end_minutes) ||
      !date
    ) {
      return res.status(400).json({
        error: 'Eksik veya hatalı veri gönderildi',
      });
    }

    const closingMinutes = 17 * 60; // 17:00

    // Kapanış kontrolü
    if (start_minutes >= closingMinutes) {
      return res.status(400).json({
        error: 'Kapanış saatinde veya sonrasında rezervasyon başlatılamaz',
      });
    }

    if (end_minutes > closingMinutes) {
      return res.status(400).json({
        error: 'Çamaşırhane kapanış saatini geçen rezervasyon oluşturulamaz',
      });
    }

    // Arızalı makine kontrolü
    const machineCheck = await pool.query(
      'SELECT is_broken FROM machines WHERE TRIM(name) = $1 LIMIT 1',
      [machine_name]
    );

    if (machineCheck.rows.length === 0) {
      return res.status(404).json({
        error: 'Makine bulunamadı',
      });
    }

    if (machineCheck.rows[0].is_broken) {
      return res.status(400).json({
        error: 'Bu makine arızalı, rezervasyon yapılamaz',
      });
    }

    // Günlük limit kontrolü
    const dailyLimitResult = await pool.query(
      `SELECT id FROM reservations
       WHERE LOWER(TRIM(user_email)) = $1
       AND LOWER(TRIM(reservation_type)) = $2
       AND TRIM(date) = $3`,
      [user_email, reservation_type, date]
    );

    if (dailyLimitResult.rows.length > 0) {
      return res.status(400).json({
        error: 'Bu kullanıcı bu tarih için aynı türde zaten rezervasyon almış',
      });
    }

    // Çakışma kontrolü
    const overlapResult = await pool.query(
      `SELECT id, machine_name, date, start_minutes, end_minutes
       FROM reservations
       WHERE TRIM(machine_name) = $1
       AND TRIM(date) = $2
       AND $3 < end_minutes
       AND $4 > start_minutes`,
      [machine_name, date, start_minutes, end_minutes]
    );

    if (overlapResult.rows.length > 0) {
      return res.status(400).json({
        error: 'Bu makine bu saat aralığında zaten dolu',
      });
    }

    // Kaydet
    const result = await pool.query(
      `INSERT INTO reservations
      (user_email, machine_name, reservation_type, duration, time, start_minutes, end_minutes, date)
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
      RETURNING *`,
      [
        user_email,
        machine_name,
        reservation_type,
        duration,
        time,
        start_minutes,
        end_minutes,
        date,
      ]
    );

    return res.status(201).json(result.rows[0]);
  } catch (error) {
    console.error('Rezervasyon ekleme hatası:', error);
    return res.status(500).json({
      error: 'Rezervasyon eklenemedi',
    });
  }
});

// KULLANICIYA GÖRE REZERVASYONLARI GETİR
router.get('/:email', async (req, res) => {
  try {
    const email = String(req.params.email).trim().toLowerCase();

    const result = await pool.query(
      'SELECT * FROM reservations WHERE LOWER(TRIM(user_email)) = $1 ORDER BY id DESC',
      [email]
    );

    res.json(result.rows);
  } catch (error) {
    console.error('Rezervasyon listeleme hatası:', error);
    res.status(500).json({
      error: 'Rezervasyonlar alınamadı',
    });
  }
});

// REZERVASYON SİL
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;

    await pool.query('DELETE FROM reservations WHERE id = $1', [id]);

    res.json({
      message: 'Rezervasyon silindi',
    });
  } catch (error) {
    console.error('Rezervasyon silme hatası:', error);
    res.status(500).json({
      error: 'Rezervasyon silinemedi',
    });
  }
});

module.exports = router;