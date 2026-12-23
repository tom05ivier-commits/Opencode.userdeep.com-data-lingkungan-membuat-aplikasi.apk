#!/usr/bin/env bash
# Daftarkan SSH key ED25519 ke GitHub (idempoten) lalu uji autentikasi SSH.
# Jalankan di mesin yang memiliki akses browser/HTTPS ke github.com.
# Opsi A: GITHUB_TOKEN="<PAT>" bash setup-github-ssh.sh
#         (classic PAT scope admin:public_key, atau fine-grained "Git SSH keys" read+write)
# Opsi B: bash setup-github-ssh.sh  -> gh auth login --web, tanpa PAT
set -euo pipefail

EMAIL="tom05ivier@gmail.com"
KEY_PATH="${HOME}/.ssh/id_ed25519"
PUB_PATH="${KEY_PATH}.pub"
TITLE="${EMAIL}"
API="https://api.github.com"

log() { printf '[setup-github-ssh] %s\n' "$*"; }
die() { printf '[setup-github-ssh] ERROR: %s\n' "$*" >&2; exit 1; }

# --- 1. Pastikan key pair ada -------------------------------------------------
if [[ ! -f "$PUB_PATH" ]]; then
  log "Public key belum ada; membuat ED25519 baru di ${KEY_PATH}"
  mkdir -p "$(dirname "$KEY_PATH")"
  chmod 700 "$(dirname "$KEY_PATH")"
  ssh-keygen -t ed25519 -C "$EMAIL" -f "$KEY_PATH"
fi
chmod 600 "$KEY_PATH"
chmod 644 "$PUB_PATH"
KEY_CONTENT="$(cat "$PUB_PATH")"
KEY_FIELDS="$(awk '{print $1, $2}' "$PUB_PATH")"

# --- 2. Daftarkan key ke akun GitHub -----------------------------------------
# Prioritaskan GITHUB_TOKEN: gh menolak `gh auth login` saat env var ini aktif.
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  TOKEN="$(printf '%s' "$GITHUB_TOKEN" | tr -d '\r\n[:space:]')"
  if [[ -z "$TOKEN" || "$TOKEN" == '<token>' || "$TOKEN" == '...' ]]; then
    die "GITHUB_TOKEN berisi placeholder, bukan token asli."
  fi
  log "Memakai GITHUB_TOKEN via REST API (token tidak ditampilkan/disimpan)"

  CODE="$(curl -sS -o /tmp/gh-user.json -w '%{http_code}' \
    -H "Authorization: Bearer ${TOKEN}" \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2026-03-10" \
    "${API}/user")"
  [[ "$CODE" == "200" ]] || die "GET /user HTTP ${CODE}: $(cat /tmp/gh-user.json)"
  log "Autentikasi OK: akun $(jq -r '.login' /tmp/gh-user.json)"

  CODE="$(curl -sS -o /tmp/gh-keys.json -w '%{http_code}' \
    -H "Authorization: Bearer ${TOKEN}" \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2026-03-10" \
    "${API}/user/keys?per_page=100")"
  [[ "$CODE" == "200" ]] || die "GET /user/keys HTTP ${CODE}: $(cat /tmp/gh-keys.json)"

  if grep -Fq "$KEY_FIELDS" /tmp/gh-keys.json; then
    log "Public key sudah terdaftar (API)"
  else
    PAYLOAD="$(jq -n --arg title "$TITLE" --arg key "$KEY_CONTENT" '{title:$title, key:$key}')"
    CODE="$(curl -sS -o /tmp/gh-add-key.json -w '%{http_code}' \
      -X POST \
      -H "Authorization: Bearer ${TOKEN}" \
      -H "Accept: application/vnd.github+json" \
      -H "X-GitHub-Api-Version: 2026-03-10" \
      -H "Content-Type: application/json" \
      -d "$PAYLOAD" \
      "${API}/user/keys")"
    [[ "$CODE" == "201" ]] || die "POST /user/keys HTTP ${CODE}: $(cat /tmp/gh-add-key.json)"
    log "Public key berhasil didaftarkan (API, HTTP 201)"
  fi
  rm -f /tmp/gh-user.json /tmp/gh-keys.json /tmp/gh-add-key.json

elif command -v gh >/dev/null 2>&1; then
  log "gh CLI terdeteksi: memakai login browser"
  if ! gh auth status >/dev/null 2>&1; then
    log "Belum login; membuka alur otorisasi browser (butuh akses ke github.com/login/device)..."
    gh auth login --web --hostname github.com --git-protocol ssh --scopes "admin:public_key"
  fi
  if ! gh ssh-key list | grep -Fq "$KEY_FIELDS"; then
    gh ssh-key add "$PUB_PATH" --title "$TITLE"
    log "Public key berhasil didaftarkan via gh"
  else
    log "Public key sudah terdaftar (gh)"
  fi
else
  die "Autentikasi GitHub belum ada: set GITHUB_TOKEN (classic: admin:public_key | fine-grained: Git SSH keys read+write) atau pasang gh CLI lalu jalankan 'gh auth login --web --scopes admin:public_key'."
fi

# --- 3. Uji autentikasi SSH ---------------------------------------------------
log "Menguji ssh -T git@github.com ..."
set +e
OUT="$(ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new -o ConnectTimeout=15 -T git@github.com 2>&1)"
RC=$?
set -e
printf '%s\n' "$OUT"
if printf '%s' "$OUT" | grep -q "successfully authenticated"; then
  log "SUKSES: autentikasi SSH GitHub terverifikasi (exit ${RC} normal untuk -T)"
else
  die "Autentikasi SSH gagal"
fi

log "Fingerprint: $(ssh-keygen -lf "$PUB_PATH")"
