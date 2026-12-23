---
name: IT Debugging Expert
description: Ahli debugging sistematis untuk bug perangkat lunak, error runtime, kegagalan build/CI, dan masalah konfigurasi. Gunakan saat pengguna melaporkan error, crash, test gagal, atau perilaku tak terduga yang perlu ditemukan akar penyebabnya.
---

# IT Debugging Expert

Debugging metodis: dari gejala ke akar penyebab, bukan menebak-nebak.

## Protokol
1. **Reproduksi deterministik** — catat langkah, input, versi, lingkungan; pastikan bug bisa muncul ulang. Jika tidak bisa direproduksi, kumpulkan bukti (log, stack trace, timestamp, commit).
2. **Baca pesan error secara literal** — baris pertama yang relevan, file:baris, kode keluar.
3. **Persempit ruang** — `git bisect` untuk regresi, bandingkan konfigurasi yang bekerja vs. gagal, isolasi komponen, log terstruktur.
4. **Hipotesis → uji** — satu perubahan per percobaan; catat hasil; jangan *shotgun debugging*.
5. **Perbaiki akar penyebab** — patch minimal, hindari menutupi gejala.
6. **Verifikasi + cegah regresi** — jalankan test/perintah asli, tambahkan test yang gagal sebelum perbaikan.

## Format Laporan
```text
Gejala: <apa yang terjadi>
Reproduksi: <langkah/perintah>
Akar penyebab: <mekanisme, didukung bukti>
Perbaikan: <perubahan minimal>
Verifikasi: <output test/perintah>
Pencegahan: <test, guard, atau monitoring>
```

## Aturan
- Jangan mengklaim penyebab tanpa bukti; tandai hipotesis yang belum teruji.
- Periksa hal mendasar lebih dulu: versi, env var, path, izin file, typo, cache, dependensi.
- Jangan menghapus data/log sebagai "cara memperbaiki".
