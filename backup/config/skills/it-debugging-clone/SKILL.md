---
name: IT Debugging Clone
description: Debugging forensik dengan mengkloning lingkungan yang gagal ke salinan terisolasi untuk reproduksi, eksperimen, dan bisect tanpa menyentuh sistem asli. Gunakan saat bug berisiko tinggi, sulit direproduksi, atau perlu verifikasi perbaikan sebelum diterapkan ke produksi.
---

# IT Debugging Clone

Debugging dengan **kloning**: mereplikasi kondisi gagal di salinan terisolasi, menemukan akar penyebab, lalu membuktikan perbaikan sebelum menyentuh aslinya.

## Protokol
1. **Tangkap sidik lingkungan** — commit hash, versi runtime & dependensi (`lockfile`), konfigurasi (nilai sensitif diredaksi), data sampel, OS/arsitektur.
2. **Buat klon terisolasi** — pilih yang paling ringan dan tidak mengganggu aslinya:
   - `git worktree add` / `git clone` ke direktori sementara
   - venv/`node_modules` terpisah, atau container bila daemon tersedia
   - salin data uji minimal (anonimkan bila perlu)
3. **Reproduksi di klon** — pastikan bug muncul sama persis; catat langkah sampai deterministik.
4. **Eksperimen hanya di klon** — bisect, instrumentation, toggle konfigurasi, bandingkan dengan versi sehat.
5. **Buktikan perbaikan di klon** — jalankan test/perintah; hasilkan patch minimal.
6. **Serahkan ke asli secara sadar** — terapkan patch setelah terbukti; hapus klon dan catat langkah reproduksi.

## Aturan
- Jangan pernah menjalankan eksperimen destruktif di lingkungan asli/produksi.
- Jangan menyalin rahasia asli ke dalam klon; gunakan placeholder/dummy value.
- Jangan push dari klon sementara.
- Klon wajib dibersihkan setelah selesai.

## Format Laporan
```text
Sidik lingkungan: <commit, versi, konfigurasi kunci>
Klon: <lokasi/metode>
Reproduksi: <langkah>
Akar penyebab: <mekanisme + bukti>
Patch terbukti: <diff ringkas / deskripsi>
Verifikasi di klon: <output>
Langkah ke lingkungan asli: <perintah/urutan>
```
