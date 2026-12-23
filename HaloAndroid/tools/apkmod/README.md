# apkmod - baca, edit, tulis ulang APK

Toolkit untuk **memodifikasi APK yang sudah jadi**: bongkar, ubah, rakit ulang, tanda tangan.

## Perintah

```bash
./apkmod info   <apk>            # baca metadata: package, label, sdk, izin, tanda tangan, isi
./apkmod decode <apk> [dir]      # bongkar ke res/, smali/, AndroidManifest.xml, dll.
./apkmod build  <dir> [out.apk]  # rakit ulang hasil decode
./apkmod sign   <apk> [out.apk]  # zipalign + tanda tangan ulang
./apkmod verify <apk>            # verifikasi tanda tangan
```

## Alur mod lengkap

```bash
./apkmod decode app-debug.apk                  # hasil: ./app-debug-decoded/
# edit:
#   - res/values/strings.xml        -> teks, label aplikasi
#   - res/...                      -> layout, drawable, warna
#   - AndroidManifest.xml          -> izin, nama package, activity
#   - smali/...                    -> logika (hasil disassembly dex)
./apkmod build  app-debug-decoded              # -> app-debug-decoded/dist/app-debug-decoded.apk
./apkmod sign   app-debug-decoded/dist/app-debug-decoded.apk
./apkmod verify app-debug-decoded/dist/app-debug-decoded-signed.apk
adb install -r app-debug-decoded/dist/app-debug-decoded-signed.apk
```

## Keystore

Default memakai keystore debug Gradle (`~/.android/debug.keystore`, alias `androiddebugkey`, password `android`). Untuk keystore sendiri:

```bash
KEYSTORE=~/kunci.jks KS_ALIAS=alias KS_PASS=rahasia ./apkmod sign app.apk
```

Buat keystore baru bila perlu:

```bash
keytool -genkeypair -keystore kunci.jks -alias alias -keyalg RSA -keysize 2048 \
        -validity 10000 -storepass rahasia -keypass rahasia -dname "CN=Dev"
```

## Masalah umum

- **`aapt2 compile` gagal: "invalid entry name '$nama__0'"** saat build ulang APK yang berisi animated vector drawable. apktool mengekstrak frame AVD dengan nama berawalan `$` yang ditolak aapt2. Perbaikan di folder hasil decode:

  ```bash
  cd app-decoded/res
  find . -name '$*' | while read -r f; do mv "$f" "$(dirname "$f")/$(basename "$f" | sed 's/^\$//')"; done
  grep -rl '\$[A-Za-z0-9_]*__[0-9]' --include='*.xml' . | xargs -r sed -i 's/\$\([A-Za-z0-9_]*__[0-9]\)/\1/g'
  ```

## Catatan

- Setelah dimodifikasi, APK **wajib ditandatangani ulang** agar bisa dipasang; tanda tangan asli tidak valid lagi.
- APK yang ditandatangani dengan kunci berbeda dari aslinya tidak bisa meng-update aplikasi yang sudah terpasang (harus uninstall dulu).
- Modding hanya untuk APK yang boleh Anda modifikasi (milik sendiri / lisensi yang mengizinkan).
- `adb` di mesin build ini berjalan lewat emulasi qemu (server dijalankan manual oleh wrapper). Perangkat USB tidak bisa diakses lewat emulasi: gunakan emulator yang terhubung via TCP (`adb connect`) atau jalankan `adb install` dari mesin lain yang punya device/emulator.
