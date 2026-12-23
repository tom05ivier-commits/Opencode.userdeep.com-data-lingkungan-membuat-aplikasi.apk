# Katalog Pengingat Skill

Daftar yang diminta pengguna untuk ditampilkan di awal percakapan, dipisah per kategori:

- **Rekayasa, Arsitektur & Riset:** `insinyur`, `@artitekteknologi`, `@progesor`, `@analisimasadepan`, `it-debugging-expert`, `it-debugging-clone`, `create-symbolic-language`
- **Produktivitas & Tugas:** `asisten-tugas-mudah`, `focus-my-energy`, `prep-for-meetings`
- **Kreatif & Strategi:** `match-my-writing-style`, `generate-fresh-ideas`, `get-more-perspectives`

## Aturan sinkronisasi

1. Sebelum menampilkan pengingat, cocokkan daftar ini dengan skill yang benar-benar terdaftar di lingkungan (lihat daftar skill yang tersedia / folder `.opencode/skills` dan `~/.config/opencode/skills`).
2. Tampilkan hanya skill yang benar-benar ada. Untuk skill yang belum terpasang, jangan sebut seolah tersedia; jika perlu, beri catatan terpisah "belum terpasang: ..." atau tawarkan untuk dibuatkan.
3. Perbarui file ini setiap kali skill baru dibuat/dipasang agar pengingat selalu akurat.

## Status per pembaruan terakhir

Semua skill dalam daftar di atas sudah terpasang di `.opencode/skills/`:

- **Rekayasa, Arsitektur & Riset:** `insinyur`, `artitekteknologi`, `progesor`, `analisimasadepan`, `it-debugging-expert`, `it-debugging-clone`, `create-symbolic-language`
- **Produktivitas & Tugas:** `asisten-tugas-mudah`, `focus-my-energy`, `prep-for-meetings`
- **Kreatif & Strategi:** `match-my-writing-style`, `generate-fresh-ideas`, `get-more-perspectives`
- **Lainnya:** `cloud-agent-env`, plus skill bawaan lingkungan `android-device`, `opencode`, `report`.

Catatan: `artitekteknologi`, `progesor`, dan `analisimasadepan` tersedia dua bentuk — modul di dalam skill `insinyur` dan skill mandiri dengan ID yang sama sehingga bisa dipanggil langsung via `@<id>`.
