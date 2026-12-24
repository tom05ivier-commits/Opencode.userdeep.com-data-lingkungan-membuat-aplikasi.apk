# Panduan `pocket-mod-signed-fixed.apk` — Perbaikan Error "Perangkat Anda Tidak Kompatibel"

> **Repository:** `tom05ivier-commits/Opencode.userdeep.com-data-lingkungan-membuat-aplikasi.apk`
> **Lokasi target:** `backup/artifacts/pocket-mod-signed-fixed.apk`
> **Tanggal perbaikan:** 2026-12-24
> **Aplikasi:** `ai.sol.opencode` — Pocket for OpenCode (versi 7.2, versionCode 41)

---

## 1. Ringkasan

`backup/artifacts/pocket-mod-signed.apk` (APK hasil mod + tanda tangan ulang sebelumnya) menampilkan pesan
**"Perangkat anda tidak kompatibel"** / **"Aplikasi tidak kompatibel dengan perangkat ini"** saat dipasang.

File `backup/artifacts/pocket-mod-signed-fixed.apk` adalah versi yang sudah diperbaiki:
- Tidak lagi menuntut paket *split APK* yang tidak disertakan.
- Bisa dipasang di Android 7.0 (API 24) ke atas (sebelumnya hanya Android 12L / API 32+).
- Ditandatangani ulang dengan skema **v1 + v2 + v3** (sebelumnya hanya v1).
- Seluruh isi mod (DEX dan aset) tetap utuh, tidak ada fitur yang dihapus.

| Item | Sebelum (`pocket-mod-signed.apk`) | Sesudah (`pocket-mod-signed-fixed.apk`) |
|---|---|---|
| Ukuran | 10.527.949 byte | 10.551.468 byte |
| `android:isSplitRequired` | `true` | `false` |
| `com.android.vending.splits.required` | `true` | `false` |
| `minSdkVersion` | 32 (Android 12L) | 24 (Android 7.0) |
| `targetSdkVersion` | 36 (Android 16) | 36 (tidak diubah) |
| Skema tanda tangan | v1 saja | v1 + v2 + v3 |
| Entri ZIP | 936 | 936 (933 berkas ditandatangani v1) |
| SHA-256 | `817a3aaa0ee0d881fdef194701aa7fca63b641ce6985bd82bd4555b275205cc1` | `9eb08e603957b75fe97bb3fd66dfc431eb2411e72560728111e8f5491a83012c` |

---

## 2. Penyebab Error "Perangkat Anda Tidak Kompatibel"

Analisis terhadap `AndroidManifest.xml` (AXML biner) dan struktur ZIP menunjukkan tiga pemblokir instalasi:

1. **`android:isSplitRequired="true"` + `com.android.vending.splits.required=true`**
   APK ini berasal dari unduhan Play Bundle (`requiredSplitTypes=base__abi,base__density`,
   `res/xml/splits0.xml`). Saat di-rebuild dan ditandatangani ulang, atribut `isSplitRequired`
   bernilai `true`, artinya sistem Android **mewajibkan split APK** agar aplikasi boleh terpasang.
   Padahal berkas split (`config.*`, `base__abi`, `base__density`) **tidak ikut disertakan**
   dalam satu berkas APK ini. Hasilnya: installer menolak dengan pesan "tidak kompatibel" /
   `INSTALL_FAILED_MISSING_SPLIT`. Atribut ini **tidak ada** pada APK asli di `inbox/`.

2. **`minSdkVersion="32"`**
   Aplikasi hanya diizinkan terpasang pada Android 12L (API 32) atau lebih baru.
   Perangkat Android 12 (API 31), Android 11, dan lebih lama otomatis dinyatakan "tidak kompatibel"
   oleh PackageManager sebelum proses instalasi dimulai.
   *(Catatan: perangkat uji di sesi ini adalah Xiaomi Redmi 23108RN04Y — Android 15 / API 35,
   sehingga untuk perangkat tersebut pemblokir utamanya adalah poin 1 dan 3, bukan minSdk.)*

3. **Tanda tangan hanya skema v1**
   Dengan `targetSdkVersion=36`, Android 11+ mewajibkan APK ditandatangani memakai
   **APK Signature Scheme v2 atau lebih tinggi**. APK lama hanya memiliki
   `META-INF/ANDROIDD.SF` + `ANDROIDD.RSA` (v1) dan tidak punya blok tanda tangan v2/v3,
   sehingga dapat ditolak oleh installer modern.

Semua `<uses-feature>` pada manifest sudah berstatus `required=false`
(bluetooth, GPS, NFC, kamera, mikrofon, infrared, USB host, MIDI), jadi **tidak ada**
persyaratan perangkat keras yang memblokir instalasi. Tidak ada pula pustaka native (`lib/`),
sehingga tidak ada kendala ABI.

---

## 3. Perubahan yang Dilakukan

Perbaikan dilakukan langsung pada berkas biner tanpa mengubah logika aplikasi:

| Lokasi | Perubahan |
|---|---|
| `<manifest>` | `android:isSplitRequired`: `true` → `false` |
| `<uses-sdk>` | `android:minSdkVersion`: `32` → `24` |
| `<meta-data android:name="com.android.vending.splits.required">` | `value`: `true` → `false` |
| `META-INF/` | Tanda tangan lama (`ANDROIDD.*`) diganti `CERT.SF` / `CERT.RSA` + `MANIFEST.MF` (v1) |
| Blok sebelum Central Directory | Ditambahkan APK Signing Block berisi tanda tangan **v2** (`0x7109871a`) dan **v3** (`0xf05368c0`) |
| ZIP | Seluruh entri disimpan apa adanya (raw compressed data dipertahankan), **alignment 4-byte** untuk entri `STORED` (`resources.arsc`, `classes*.dex`) dijaga |

Sertifikat penandatanganan baru (self-signed):
`C=ID, O=OpenCode, CN=OpenCode Pocket Mod` (RSA 2048, SHA-256).
Karena kunci berbeda dari `pocket-mod-signed.apk`, **versi lama harus di-uninstall lebih dulu**.

### Hasil verifikasi otomatis
- `zipfile.testzip()` → `None` (semua 936 entri valid, CRC cocok).
- Semua 933 digest SHA-256 + SHA-1 di `META-INF/MANIFEST.MF` cocok dengan isi berkas.
- `openssl cms -verify` pada `META-INF/CERT.RSA` / `CERT.SF` → berhasil.
- Digest konten APK (3 seksi: entries, Central Directory, EOCD) dan tanda tangan RSA
  pada blok **v2** dan **v3** → valid dan cocok dengan sertifikat v1.
- Entri `STORED` tidak ada yang misaligned (mod 4 = 0).

---

## 4. Panduan Instalasi

### A. Via pengelola file di Android (paling mudah)
1. **Uninstall** aplikasi `Pocket for OpenCode` / `pocket-mod-signed.apk` yang lama
   (wajib, karena tanda tangan berbeda).
2. Unduh `backup/artifacts/pocket-mod-signed-fixed.apk` dari repo ini
   (klik berkas → tombol **Download raw file**, atau lewat
   `https://raw.githubusercontent.com/tom05ivier-commits/Opencode.userdeep.com-data-lingkungan-membuat-aplikasi.apk/main/backup/artifacts/pocket-mod-signed-fixed.apk`).
3. Pastikan izin **Install unknown apps / Pasang aplikasi dari sumber ini** aktif untuk
   pengelola file atau browser yang dipakai.
4. Ketuk APK → **Pasang** → tunggu hingga selesai.
5. Buka aplikasi; jika muncul peringatan Play Protect, pilih **Tetap pasang / Install anyway**
   (APK ini ditandatangani sendiri, bukan dari Play Store).

### B. Via ADB (komputer → perangkat)
```bash
# cek versi Android perangkat (seharusnya API >= 24)
adb shell getprop ro.build.version.sdk

# hapus versi lama agar tidak konflik tanda tangan
adb uninstall ai.sol.opencode

# pasang APK hasil perbaikan
adb install -r pocket-mod-signed-fixed.apk

# alternatif: lewati pemeriksaan target SDK lama (jika diperlukan pada ROM tertentu)
adb install --bypass-low-target-sdk-block pocket-mod-signed-fixed.apk
```

### C. Unduh lewat `curl` / `wget`
```bash
curl -L -o pocket-mod-signed-fixed.apk \
  https://raw.githubusercontent.com/tom05ivier-commits/Opencode.userdeep.com-data-lingkungan-membuat-aplikasi.apk/main/backup/artifacts/pocket-mod-signed-fixed.apk

sha256sum pocket-mod-signed-fixed.apk
# harus: 9eb08e603957b75fe97bb3fd66dfc431eb2411e72560728111e8f5491a83012c
```

---

## 5. Pemecahan Masalah (Troubleshooting)

| Pesan / Kode | Penyebab & Solusi |
|---|---|
| `App not installed` / "Aplikasi belum terpasang" | Versi lama masih terpasang dengan tanda tangan lain → **uninstall dulu** `ai.sol.opencode`, lalu pasang ulang. |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Sama seperti di atas; hapus data/aplikasi lama atau pakai `adb uninstall ai.sol.opencode`. |
| `INSTALL_FAILED_INSUFFICIENT_STORAGE` | Butuh ruang kosong lebih besar dari ukuran APK + ekstraksi (siapkan ≥ 1–2 GB). |
| `INSTALL_PARSE_FAILED_NO_CERTIFICATES` | Tidak terjadi pada APK ini (sudah v1+v2+v3); jika muncul, berarti berkas unduhan rusak → unduh ulang & cocokkan SHA-256. |
| Play Protect memblokir | APK bertanda tangan sendiri (bukan Play Store) → pilih **Install anyway** / nonaktifkan pemindaian sementara. |
| Terpasang tapi aplikasi crash di Android 7–11 | `minSdkVersion` diturunkan ke 24 agar **bisa terpasang**; sebagian fitur tetap dirancang untuk Android 12+. Untuk pengalaman penuh disarankan Android 12L (API 32)+. |
| Tetap "tidak kompatibel" pada perangkat sangat tua | Cek `adb shell getprop ro.build.version.sdk`; harus ≥ 24. Jika < 24, perangkat tidak didukung oleh dependensi aplikasi. |

### Melihat alasan penolakan yang sebenarnya
```bash
adb install pocket-mod-signed-fixed.apk
# atau untuk log sistem saat install lewat UI:
adb logcat -d | grep -iE 'PackageManager|INSTALL_FAILED|isSplitRequired|compatible'
```

---

## 6. Catatan Penting

- Repo ini **publik**: siapa pun yang memiliki tautan dapat mengunduh APK ini.
- APK ini **bukan** rilis resmi Play Store dan **tidak** ditandatangani dengan kunci resmi developer;
  pembaruan dari Play Store tidak akan menimpa versi ini (harap uninstall/pasang manual).
- Jangan memasukkan private key (`key.pem`, `cert.pem`) atau token GitHub ke dalam repo.
  Berkas `.gitignore` sudah mengabaikan `*.pem`.
- Berkas asli tetap dipertahankan untuk perbandingan:
  - `inbox/Pocket for OpenCode-ai.sol.opencode.apk` (APK asli, tanpa tanda tangan)
  - `backup/artifacts/pocket-mod-signed.apk` (versi bermasalah)
  - `backup/artifacts/pocket-mod-signed-fixed.apk` (**versi terperbaiki**)

---

## 7. Cara Membuat Ulang Perbaikan (Referensi)

Jika suatu hari perlu memperbaiki ulang dari `pocket-mod-signed.apk`:
1. Patch biner `AndroidManifest.xml` (tanpa mengubah panjangnya):
   - `isSplitRequired` (`TYPE_INT_BOOLEAN`): `0xffffffff` → `0`
   - `minSdkVersion` (`TYPE_INT_DEC`): `32` → `24`
   - `<meta-data name="com.android.vending.splits.required">` `value` (`TYPE_INT_BOOLEAN`): `0xffffffff` → `0`
2. Buang `META-INF/MANIFEST.MF`, `META-INF/ANDROIDD.SF`, `META-INF/ANDROIDD.RSA`.
3. Hitung digest SHA-256 + SHA-1 seluruh entri → `META-INF/MANIFEST.MF`;
   hitung digest bagian MF → `META-INF/CERT.SF`; tandatangani `CERT.SF` dengan
   `openssl cms -sign -md sha256 -binary ...` → `META-INF/CERT.RSA`.
4. Bangun ulang ZIP dengan alignment 4-byte pada entri `STORED`.
5. Hitung digest v2/v3 atas 3 seksi (entries | Central Directory | EOCD dengan
   offset CD = offset APK Signing Block), tanda tangani dengan RSA PKCS#1 v1.5 SHA-256
   (algorithm ID `0x0101`), lalu sisipkan APK Signing Block tepat sebelum Central Directory
   dan perbarui offset CD di EOCD.
