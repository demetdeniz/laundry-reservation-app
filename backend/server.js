const express = require('express');
const cors = require('cors');
require('dotenv').config();

const pool = require('./config/db');
const machineRoutes = require('./routes/machineRoutes');
const reservationRoutes = require('./routes/reservationRoutes');
const authRoutes = require('./routes/authRoutes');

const app = express();

app.use(cors());
app.use(express.json());

pool.connect()
  .then(() => console.log('PostgreSQL bağlantısı başarılı'))
  .catch((err) => console.error('DB bağlantı hatası:', err));

app.get('/', (req, res) => {
  res.json({ message: 'Laundry backend çalışıyor' });
});

app.use('/api/auth', authRoutes);
app.use('/api/machines', machineRoutes);
app.use('/api/reservations', reservationRoutes);

const PORT = process.env.PORT || 5000;

app.listen(PORT, () => {
  console.log(`Server ${PORT} portunda çalışıyor`);
});