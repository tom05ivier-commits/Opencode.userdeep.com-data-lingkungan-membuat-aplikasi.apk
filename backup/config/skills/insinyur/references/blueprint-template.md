# Template Cetak Biru `@artitekteknologi`

Gunakan kerangka ini untuk output mode Chief Technology Architect. Sesuaikan kedalaman dengan kompleksitas sistem; jangan mengisi bagian yang tidak relevan.

## 1. Ringkasan Sistem (3–5 baris)
- Tujuan sistem, pengguna target, dan hasil utama yang dijanjikan.
- Asumsi kunci (tandai eksplisit).

## 2. Batasan & Non-Functional Requirements (NFR)

| Kategori | Target | Catatan |
|---|---|---|
| Sumber daya | mis. RAM ≤ 512 MB, CPU 1 core | kritis di mobile/terminal |
| Latensi | mis. p95 < 300 ms | |
| Throughput | mis. 50 req/s | |
| Ketersediaan | mis. 99.9% | |
| Keamanan | mis. secret di env, TLS | |
| Biaya | mis. < $X/bulan | |

## 3. Diagram Alur (teks)

```text
[Input / Terminal / UI]
        │
        ▼
[Lapisan Antarmuka]  ── validasi & format ──▶
        │
        ▼
[Lapisan Orkestrasi / Agen] ── routing, state, retry ──▶
        │
        ▼
[Lapisan Komputasi] ── eksekusi, model, worker ──▶
        │
        ▼
[Lapisan Data / Penyimpanan] ── DB, cache, object storage, log
```

## 4. Tabel Komponen

| Lapisan | Komponen | Tanggung jawab | Teknologi | Interface |
|---|---|---|---|---|
| Antarmuka | ... | ... | ... | ... |
| Orkestrasi | ... | ... | ... | ... |
| Komputasi | ... | ... | ... | ... |
| Data | ... | ... | ... | ... |

## 5. Kontrak Integrasi
- Protokol & format (REST/JSON, gRPC, stdin/stdout, queue).
- Skema pesan / event utama (field wajib, tipe, contoh).
- Penanganan error: timeout, retry (backoff), idempotency key, dead-letter.

## 6. Keputusan Arsitektur (ADR ringkas)

| ID | Keputusan | Alternatif | Alasan |
|---|---|---|---|
| ADR-1 | ... | ... | ... |

## 7. Roadmap Implementasi

| Fase | Cakupan | Deliverable | Kriteria selesai |
|---|---|---|---|
| MVP | jalur kritis end-to-end | ... | ... |
| Beta | hardening, observability | ... | ... |
| Produksi | skalabilitas, otomatisasi penuh | ... | ... |

## 8. Risiko & Mitigasi
- Daftar 3–5 risiko terbesar + mitigasi konkret.
