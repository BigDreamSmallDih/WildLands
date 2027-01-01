# Pembagian Tugas, Milestone 0 (Fondasi)

Milestone selesai bila: 20 kapsul "hewan" bergerak di dataran datar, digerakkan simulasi headless, dan berjalan di Android dan desktop.

| ID | Pemilik | Tugas | Bergantung pada | Bukti selesai |
|---|---|---|---|---|
| M0-01 | Pemilik proyek | Setujui engine | - | Tercatat di TECHNICAL_DECISIONS |
| M0-02 | Claude | Proyek Godot, `SimClock`, `SimRng`, antarmuka kontrak | M0-01 | PR + test lulus |
| M0-03 | Today AI | Framework test (usul: GdUnit4) dan CI | M0-02 | CI hijau |
| M0-04 | Muse | Rancangan 1 herbivora + 1 tumbuhan (kebutuhan, state) | M0-01 | Dokumen di-review |
| M0-05 | Muse | Implementasi simulasi headless | M0-02, M0-04 | Test seed tetap |
| M0-06 | Gemini | 1 hewan + 1 tumbuhan uji sesuai kontrak aset | M0-01 | `.glb` terimpor tanpa error |
| M0-07 | WorkBuddyAI | Tahap 1: procedural instancing | M0-02 | Lihat STAGE_01 |
| M0-08 | Today AI + Claude | Export Android, Windows, Linux | M0-05, M0-07 | Screenshot dan log tiap platform |
