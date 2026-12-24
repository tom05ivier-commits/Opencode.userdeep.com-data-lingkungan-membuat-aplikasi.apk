# Backup data sesi OpenCode

Backup ini dibuat otomatis oleh sesi OpenCode pada **2026-12-23** sebelum aplikasi
dan datanya dihapus. Repo ini berisi salinan data sesi yang bisa dipulihkan lagi.

## Isi

| Path | Isi |
|---|---|
| `history/opencode.db` | Database sesi OpenCode yang sudah dibersihkan dari kredensial (siap dipakai ulang). |
| `history/chat-history.json` | Ekspor lengkap semua sesi → pesan → part (teks, tool call, hasil tool). |
| `history/transcripts/*.md` | Transkrip ringkas yang enak dibaca langsung di GitHub. |
| `history/export-history.py` | Skrip yang dipakai untuk membuat ekspor di atas. |
| `config/opencode.json` | Konfigurasi OpenCode (MCP server, agent default). |
| `config/agents/insinyur.md` | Definisi agent Insinyur. |
| `config/skills/` | Semua skill yang terpasang saat backup. |
| `artifacts/pocket-mod-signed.apk` | APK `Pocket for OpenCode` hasil decode → mod → rakit ulang → tanda tangan. |
| `artifacts/HaloAndroid-debug.apk` | APK debug proyek `HaloAndroid` (sumbernya di root repo). |

## Cara memulihkan

```bash
# 1. Pasang OpenCode, lalu salin database sesi:
mkdir -p ~/.local/share/opencode
cp history/opencode.db ~/.local/share/opencode/opencode.db

# 2. (Opsional) kembalikan konfigurasi & skill:
cp config/opencode.json ~/.config/opencode/opencode.json
cp -r config/agents config/skills ~/.config/opencode/

# 3. Buka aplikasi OpenCode — riwayat sesi akan muncul lagi.
```

Tanpa aplikasi, riwayat tetap bisa dibaca lewat `history/chat-history.json`
atau `history/transcripts/`.

## Yang sengaja TIDAK di-backup

- **Rahasia**: private SSH key, token GitHub (`gh`), kredensial provider
  (GitHub Copilot OAuth), `.env`, `service.json`, dan isi `~/.ssh`.
- **Artefak yang bisa dihasilkan ulang**: build Android (`app/build`,
  `.gradle`, `local.properties`, hasil decode APK ~270 MB), cache Gradle/npm,
  dan cache snapshot internal OpenCode.
- Binari toolchain (JDK, Android SDK, Gradle) — bisa dipasang ulang.

## Catatan

- APK `Pocket for OpenCode-ai.sol.opencode.apk` (asli) ada di `inbox/`.
- Hasil decode APK bisa dibuat ulang dari APK tersebut dengan
  `HaloAndroid/tools/apkmod/apkmod decode`.
- Repo ini bersifat publik: semua isi di atas bisa diunduh siapa saja.
- Kredensial yang tidak sengaja tercatat di riwayat chat sudah disensor
  menjadi `[REDACTED]` sebelum backup dibuat.

## Pembaruan 2026-12-24: APK terperbaiki

`artifacts/pocket-mod-signed-fixed.apk` memperbaiki error "Perangkat anda tidak kompatibel" pada `pocket-mod-signed.apk` (`isSplitRequired=false`, `minSdkVersion=24`, tanda tangan v1+v2+v3). Panduan lengkap: [`artifacts/PANDUAN-pocket-mod-signed-fixed.md`](artifacts/PANDUAN-pocket-mod-signed-fixed.md).
