# HaloAndroid

Aplikasi Android contoh (starter template) dengan **Kotlin + Jetpack Compose + Material 3**.

## Fitur

- Layar utama Compose: sapaan + tombol dengan hitungan yang tetap tersimpan saat rotasi (`rememberSaveable`).
- Tema Material 3 (mode terang/gelap + warna dinamis "Material You" di Android 12+).
- Edge-to-edge display (`enableEdgeToEdge`).
- Adaptive launcher icon (vector, tanpa PNG).
- Satu unit test untuk logika teks hitungan.

## Prasyarat

- JDK 17
- Android SDK (platform 36, build-tools 35.0.0)
- Atau buka langsung dengan **Android Studio** (disarankan versi terbaru) yang membawa SDK-nya sendiri.

## Struktur

```
HaloAndroid/
├── settings.gradle.kts          # modul :app, repositori
├── build.gradle.kts            # plugin root (AGP, Kotlin, Compose)
├── gradle.properties
├── gradle/libs.versions.toml    # version catalog: satu sumber versi dependensi
├── tools/apkmod/               # toolkit baca/edit/tulis ulang APK (lihat tools/apkmod/README.md)
└── app/
    ├── build.gradle.kts        # konfigurasi modul aplikasi
    └── src/
        ├── main/
        │   ├── AndroidManifest.xml
        │   ├── java/com/example/haloandroid/
        │   │   ├── MainActivity.kt          # UI Compose
        │   │   └── ui/theme/                # Color, Theme, Type
        │   └── res/                        # string, tema XML, icon adaptive
        └── test/java/com/example/haloandroid/HaloScreenTest.kt
```

## Build & jalankan

```bash
# dari folder HaloAndroid/
./gradlew assembleDebug        # APK debug → app/build/outputs/apk/debug/app-debug.apk
./gradlew test                 # unit test
./gradlew installDebug         # pasang ke device/emulator yang terhubung via adb
```

Di Android Studio: **File → Open** → pilih folder `HaloAndroid`, lalu klik *Run*.

## Ganti identitas aplikasi

- `applicationId` / `namespace` di `app/build.gradle.kts`
- Nama tampilan di `app/src/main/res/values/strings.xml` (`app_name`)
- Icon: ganti `res/drawable/ic_launcher_foreground.xml` dan warna `ic_launcher_background` di `res/values/colors.xml`

## Mod APK (tools/apkmod)

Toolkit untuk membaca, mengedit, dan menulis ulang APK yang sudah jadi:

```bash
./tools/apkmod/apkmod info   app-debug.apk          # baca metadata & tanda tangan
./tools/apkmod/apkmod decode app-debug.apk          # bongkar: res/, smali/, AndroidManifest.xml
./tools/apkmod/apkmod build  app-debug-decoded      # rakit ulang -> dist/app-debug-decoded.apk
./tools/apkmod/apkmod sign   app-debug-decoded/dist/app-debug-decoded.apk
./tools/apkmod/apkmod verify app-debug-decoded/dist/app-debug-decoded-signed.apk
```

Detail lengkap di `tools/apkmod/README.md`.

## Catatan lingkungan (mesin build ini: aarch64)

Mesin ini ARM64, sedangkan `aapt2` resmi Google hanya tersedia untuk x86_64. Solusi yang sudah terpasang:

- `aapt2` dijalankan lewat emulasi `qemu-x86_64-static` dengan pustaka x86_64 di `/opt/x86_64-linux-gnu`
- Wrapper: `/opt/android-sdk/aapt2` (dipakai AGP via `android.aapt2FromMavenOverride` di `gradle.properties`)
- Android SDK: `/opt/android-sdk` (platform 36, build-tools 35.0.0, platform-tools)

Di mesin ARM64 lain tanpa setup ini, build akan gagal di `processDebugResources` dengan error *AAPT2 daemon startup failed*. Di Android Studio (x86_64/ARM Mac) tidak perlu trik ini.

## Tech stack


| Komponen | Versi |
|---|---|
| Android Gradle Plugin | 8.13.2 |
| Gradle | 8.14.9 |
| Kotlin + Compose Compiler | 2.3.21 |
| Compose BOM | 2025.12.01 |
| compileSdk / targetSdk | 36 |
| minSdk | 26 |
