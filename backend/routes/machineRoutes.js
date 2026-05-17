const express = require('express');
const router = express.Router();
const pool = require('../config/db');

// TÜM MAKİNELERİ GETİR
router.get('/', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT * FROM machines ORDER BY id ASC'
    );
    res.json(result.rows);
  } catch (error) {
    console.error('Makine çekme hatası:', error);
    res.status(500).json({ error: 'Makine verileri alınamadı' });
  }
});

// MAKİNE EKLE
router.post('/', async (req, res) => {
  try {
    let { name, type } = req.body;

    name = String(name).trim();
    type = String(type).trim().toLowerCase();

    if (!name || !type) {
      return res.status(400).json({ error: 'Makine adı ve tipi zorunludur' });
    }

    const result = await pool.query(
      'INSERT INTO machines (name, type) VALUES ($1, $2) RETURNING *',
      [name, type]
    );

    res.status(201).json(result.rows[0]);
  } catch (error) {
    console.error('Makine ekleme hatası:', error);
    res.status(500).json({ error: 'Makine eklenemedi' });
  }
});

// MAKİNE ARIZA DURUMU GÜNCELLE
router.put('/:id/status', async (req, res) => {
  try {
    const { id } = req.params;
    const { is_broken } = req.body;

    const result = await pool.query(
      'UPDATE machines SET is_broken = $1 WHERE id = $2 RETURNING *',
      [is_broken, id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Makine bulunamadı' });
    }

    res.json(result.rows[0]);
  } catch (error) {
    console.error('Makine durum güncelleme hatası:', error);
    res.status(500).json({ error: 'Makine durumu güncellenemedi' });
  }
});

// MAKİNE SİL
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;

    await pool.query('DELETE FROM machines WHERE id = $1', [id]);

    res.json({ message: 'Makine silindi' });
  } catch (error) {
    console.error('Makine silme hatası:', error);
    res.status(500).json({ error: 'Makine silinemedi' });
  }
});

module.exports = router;