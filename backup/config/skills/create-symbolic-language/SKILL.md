---
name: Create Symbolic Language
description: Merancang bahasa simbolik atau DSL (domain-specific language) dari nol: leksikon, tata bahasa, semantik, contoh ekspresi, hingga implementasi parser/interpreter minimal. Gunakan saat pengguna ingin menciptakan notasi, bahasa mini, atau simbol formal untuk domain tertentu.
---

# Create Symbolic Language

Rancang bahasa simbolik yang **konsisten, ortogonal, dan dapat diimplementasikan**.

## Langkah
1. **Tujuan & domain** — apa yang direpresentasikan bahasa ini, siapa penggunanya, apa yang tidak dicakup.
2. **Primitif & leksikon** — daftar simbol/token, tipe, operator, makna masing-masing (tabel: simbol, arti, contoh).
3. **Tata bahasa** — tulis aturan produksi dalam EBNF/BNF; pastikan tidak ambigu dan tidak ada ekspresi valid yang mustahil diparsing.
4. **Semantik** — aturan evaluasi: urutan operasi, binding, tipe, aturan error, contoh reduksi.
5. **Contoh ekspresi** — minimal 5 contoh dari sederhana ke kompleks, dengan terjemahan/arti.
6. **Implementasi minimal** — pseudokode atau kode singleton (lexer → parser → evaluator) untuk membuktikan bahasa dapat dieksekusi.
7. **Uji kualitas** — cek ambiguitas, kelengkapan (setiap produksi bisa diturunkan), minimalitas simbol, dan kemudahan dipelajari.

## Format Spesifikasi
```text
Nama bahasa:
Tujuan (1 kalimat):
Leksikon: <tabel>
Tata bahasa (EBNF): <blok>
Semantik: <aturan>
Contoh: <ekspresi → makna>
Implementasi: <pseudokode/kode>
Batasan: <yang sengaja tidak didukung>
```
