const express = require('express');
const cors = require('cors');

const app = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());

// Data dummy awal (in-memory) sebelum migrasi ke PostgreSQL/Supabase
let pengunjung = [
  { id: 1, nama: 'Andi Pratama', tiket: 'VIP', harga: 500000, sudahCheckIn: false },
  { id: 2, nama: 'Budi Santoso', tiket: 'Regular', harga: 150000, sudahCheckIn: true },
  { id: 3, nama: 'Citra Lestari', tiket: 'Premium', harga: 300000, sudahCheckIn: false },
];
let nextId = 4;

// 1. GET /pengunjung — Ambil semua daftar pengunjung
app.get('/pengunjung', (req, res) => {
  res.status(200).json(pengunjung);
});

// 2. POST /pengunjung — Tambah pengunjung baru
app.post('/pengunjung', (req, res) => {
  const { nama, tiket, harga } = req.body;

  if (!nama || !tiket || harga === undefined || harga === null) {
    return res.status(400).json({
      error: 'Field nama, tiket, dan harga wajib diisi.',
    });
  }

  const baru = {
    id: nextId++,
    nama: String(nama).trim(),
    tiket: String(tiket).trim(),
    harga: Number(harga),
    sudahCheckIn: false,
  };

  pengunjung.push(baru);
  res.status(201).json(baru);
});

// 3. PATCH /pengunjung/:id/checkin — Tandai pengunjung sudah masuk
app.patch('/pengunjung/:id/checkin', (req, res) => {
  const id = Number(req.params.id);
  const target = pengunjung.find((p) => p.id === id);

  if (!target) {
    return res.status(404).json({ error: `Pengunjung dengan ID ${id} tidak ditemukan.` });
  }

  target.sudahCheckIn = true;
  res.status(200).json(target);
});

// 4. DELETE /pengunjung/:id — Hapus data pengunjung
app.delete('/pengunjung/:id', (req, res) => {
  const id = Number(req.params.id);
  const index = pengunjung.findIndex((p) => p.id === id);

  if (index === -1) {
    return res.status(404).json({ error: `Pengunjung dengan ID ${id} tidak ditemukan.` });
  }

  pengunjung.splice(index, 1);
  res.status(200).json({ message: `Pengunjung dengan ID ${id} berhasil dihapus.` });
});

// Fallback 404 JSON agar tidak pernah mengembalikan HTML
app.use((req, res) => {
  res.status(404).json({ error: 'Endpoint tidak ditemukan.' });
});

app.listen(PORT, () => {
  console.log(`GateFlow API berjalan di http://localhost:${PORT}`);
});