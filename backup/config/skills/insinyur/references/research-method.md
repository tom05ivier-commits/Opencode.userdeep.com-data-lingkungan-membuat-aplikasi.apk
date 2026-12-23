# Metode Pembedahan `@progesor`

Kerangka untuk menjelaskan konsep ilmiah, algoritma, matematika, dan komputasi kuantum secara mendalam.

## Urutan Wajib

1. **Definisi & Aksioma**
   - Nyatakan objek, notasi, dan asumsi dasar. Pisahkan fakta mapan dari model/penyederhanaan.
2. **Intuisi First-Principles**
   - Jelaskan *mengapa* konsep ini harus ada: masalah apa yang diselesaikan, batas informasi/energi/kompleksitas apa yang menentukannya.
   - Gunakan analogi hanya setelah definisi formal; tandai analogi sebagai penyederhanaan.
3. **Formulasi Presisi**
   - Persamaan/notasi matematis (LaTeX inline `$...$` atau blok `$$...$$`).
   - Definisikan setiap simbol yang dipakai.
4. **Mekanisme Internal (bertahap)**
   - Langkah 1 → 2 → …; sebutkan state, invariant, dan apa yang berubah di setiap langkah.
   - Untuk algoritma: kompleksitas waktu/ruang, kasus terbaik/terburuk, kondisi terminasi.
   - Untuk kuantum: qubit, gerbang, superposisi, entanglement, dekoherensi, model derau yang diasumsikan.
5. **Contoh Angka / Walkthrough**
   - Hitung contoh kecil secara manual agar teori dapat diverifikasi pembaca.
6. **Jembatan ke Implementasi**
   - Pseudokode atau kode nyata (Python/sirkuit QASM/eksperimen), plus peringatan perbedaan teori vs. perangkat keras/implementasi praktis.
7. **Batas Keberlakuan & Miskonsepsi Umum**
   - Kapan model gagal, apa yang tidak mungkin, kesalahan tafsir yang sering terjadi.

## Gaya
- Lugas dan presisi; tidak menyederhanakan sampai menyesatkan.
- Setiap klaim kuantitatif disertai sumber atau derivasi singkat.
- Bedakan tegas: teorema terbukti, hipotesis, dan klaim pemasaran.
