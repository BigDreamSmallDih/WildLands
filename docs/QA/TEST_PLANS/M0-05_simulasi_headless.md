# Rencana Test M0-05 — Simulasi Headless (1 Herbivora + 1 Tumbuhan)

| | |
|---|---|
| Pemilik rencana | Today AI (QA, pengujian, dokumentasi) |
| Pemilik implementasi | Muse (gameplay & simulasi) |
| Status | **Rancangan** — ditulis sebelum PR M0-05 ada; assertion menunggu API dan jawaban §4 |
| Acuan commit | `main` `fa3c4d9` (1 Jan 2027) |
| Bukti selesai M0-05 (TASK_ASSIGNMENTS) | **Test seed tetap** |

Rujukan:

- `docs/TEAM/TASK_ASSIGNMENTS.md` baris M0-05 (bergantung pada M0-02, M0-04).
- `docs/design/m0-04-herbivore-plant.md` — rancangan dan "Skenario test awal".
- Review Claude di PR #2 (komentar `8275488941`) dan jawaban Muse (komentar `8275610633`) — angka final yang berlaku mulai M0-05.
- Kontrak di `engine/contracts/` pada `main` `fa3c4d9`: `SimClock`, `SimRng`, `WorldQuery`/`FlatWorld`, `SimSnapshot`, `SpeciesSnapshot`, `SimEvents`, `SpeciesDef`, `AnimState`.

## 1. Ruang lingkup

**Diuji (M0-05):** perilaku herbivora `animal_deer` dan tumbuhan `plant_grass` pada simulasi headless: kebutuhan (hunger, thirst, energy), state machine (Idle, Exploring, Searching Food, Resting), makan/minum, pertumbuhan kembali rumput + histeresis, event, snapshot, determinisme seed tetap, dan kriteria Milestone 0 "20 kapsul hewan bergerak di dataran datar digerakkan simulasi headless".

**Tidak diuji di sini:** rendering, tampilan, Android/Windows, performa, perilaku Fleeing/Social (di luar M0), kematian (tidak ada di rancangan M0), aset Gemini (M0-06), instancing (M0-07), ekspor (M0-08).

## 2. Angka acuan (dari dokumen, bukan dari kode)

Semua angka harus tersimpan di `SpeciesDef` (`.tres`), bukan hardcode. Tick = 10 Hz → `dt` = 0,1 detik simulasi.

| Parameter | Nilai | Turunan yang diuji | Sumber |
|---|---|---|---|
| `hunger_rate` | 1/360 per detik | 0 → 1 dalam 360 s (6 menit); per tick 1/3600 | jawaban Muse PR #2 no. 3 |
| `thirst_rate` | 1/240 per detik | 0 → 1 dalam 240 s (4 menit) | jawaban Muse PR #2 no. 3 |
| `energy_drain_rate` | 1/600 per detik | 1 → 0 dalam 600 s (10 menit) | jawaban Muse PR #2 no. 3 |
| `energy_regen_rate` | 1/120 per detik | 0 → 1 dalam 120 s (2 menit) saat Resting | jawaban Muse PR #2 no. 3 |
| `eat_rate` | 1/30 per detik | hunger 0,65 → 0 dalam 19,5 s makan | jawaban Muse PR #2 no. 4 |
| `drink_rate` | 1/15 per detik | thirst 0,70 → 0 dalam 10,5 s minum | jawaban Muse PR #2 no. 4 |
| Konsumsi rumput | `food_amount` −0,02 per detik per rusa yang makan | petak 1,0 → 0 dalam 50 s (satu rusa); dua rusa 2× lebih cepat | jawaban Muse PR #2 no. 4 |
| Regrowth rumput | +1/180 per detik | 0 → 0,3 dalam 54 s | jawaban Muse PR #2 no. 4 |
| `hungry_at` | 0,65 | Searching Food bila hunger ≥ 0,65 | M0-04 |
| `thirsty_at` | 0,70 | Searching Food bila thirst ≥ 0,70 | M0-04 |
| `tired_at` | 0,25 | Resting bila energy ≤ 0,25 | M0-04 |
| Ambang istirahat malam | 0,45 | 18.00 ≤ jam < 06.00 → Resting bila energy ≤ 0,45 | M0-04 + jawaban Muse PR #2 no. 5 |
| Malam | `SimClock.hour()` < 6 atau ≥ 18 | — | jawaban Muse PR #2 no. 5 |
| Histeresis petak | < 0,1 tidak dipilih; pulih (> 0,3) boleh dipilih lagi | batas bawah 0,1, batas atas 0,3 | M0-04 |
| Idle | 2–5 detik acak (SimRng) | lalu Exploring | M0-04 |
| Exploring | jalan ke titik acak radius 12 m | sampai → Idle | M0-04 |
| `walk_speed` | 1,6 m/s | jarak/tick = 0,16 m | M0-04 |
| `run_speed` | 5,0 m/s | tidak dipakai di M0 | M0-04 |
| `perception_radius` | 18 m | radius pencarian target | M0-04 |
| `social_radius` | 6 m | tidak dipakai di M0 | M0-04 |
| Pengaman energy habis | energy 0 dan hunger < 0,9 → dipaksa Resting sampai energy ≥ 0,3 | lalu kembali Searching Food | jawaban Muse PR #2 no. 6 |
| Kelaparan kritis | hunger ≥ 0,9 (energy 0) → tetap Searching Food, kecepatan jalan separuh (0,8 m/s) | — | jawaban Muse PR #2 no. 6 |
| Panjang hari | 1200 s = 12.000 tick pada kecepatan 1× | 20 menit nyata | M0-04 + jawaban Muse PR #2 no. 7 |

Urutan prioritas state: **Searching Food > Resting > Exploring > Idle**.

## 3. Matriks test

Nama file rencana: `tests/unit/test_m0_05_simulasi.gd` (unit, cepat) dan `tests/integration/test_m0_05_seed_tetap.gd` (seed tetap, 1000 tick, 20 hewan). Nama final menyesuaikan API Muse.

| ID | Yang diuji | Cara | Oracle | Skenario M0-04 |
|---|---|---|---|---|
| T1 | Inisialisasi | buat simulasi dengan 20 hewan + petak rumput | 20 hewan ber-id unik; `SimSnapshot.is_consistent()` benar; lahir 20 event `born` dengan `species_id` `animal_deer` | — |
| T2 | Laju kebutuhan | jalankan 60 detik pertama tanpa makan/minum (hunger 0 → ±0,167 < 0,65, thirst 0 → 0,25 < 0,70) | hunger naik ≈ 1/360 per s, thirst ≈ 1/240 per s, energy (bila tidak tidur) turun ≈ 1/600 per s; toleransi ±1 tick | — |
| T3 | Lapar → makan | dunia dengan petak rumput penuh dalam radius 18 m; biarkan hunger naik melewati 0,65 | event `state_changed` ke `searching_food`; hewan bergerak ke petak terdekat yang memenuhi syarat; mulai makan; hunger turun ≈ 1/30 per s; `food_amount` petak turun ≈ 0,02 per s; event `ate(eater_id, food_id)`; setelah hunger 0 → `idle` | 1 |
| T4 | Haus lebih mendesak → air | hunger 0,66 dan thirst 0,72 (dua-duanya di atas ambang) | target = air (bukan rumput) memakai `WorldQuery.find_water`; bergerak ke air; thirst turun ≈ 1/15 per s; event `drank(drinker_id, position)` dengan `water_depth(position.x, position.z) > 0` | 2 |
| T5 | Histeresis & regrowth rumput | petak dimakan sampai `food_amount` < 0,1; hewan lapar di dekatnya; biarkan 54 detik | petak < 0,1 tidak dipilih; rumput tumbuh ≈ 1/180 per s; setelah melewati 0,3 petak boleh dipilih lagi; petak lama tumbuh kembali | 4 |
| T6 | Lelah → Resting → Idle | energy 0,24 siang hari, kebutuhan lain di bawah ambang | event ke `resting`; energy naik ≈ 1/120 per s; saat penuh → `idle` | 3 |
| T7 | Malam lebih mudah istirahat | jam 20.00, energy 0,44 → harus Resting; ulang jam 10.00, energy 0,44 → tidak Resting | aturan jam < 6 atau ≥ 18 dari `SimClock.hour()` | 3 |
| T8 | Pengaman energy 0 | (a) energy 0, hunger 0,80, sedang Searching Food → paksa `resting` sampai energy ≥ 0,3 lalu lanjut; (b) energy 0, hunger 0,92 → tetap `searching_food`, kecepatan ≈ 0,8 m/s | tidak ada yang berjalan tanpa istirahat selamanya; tidak ada yang tertidur sampai kelaparan | — |
| T9 | Idle → Exploring → Idle | mulai dari Idle | lama Idle di rentang 2–5 s; lalu `exploring` dengan kecepatan ≈ 1,6 m/s menuju titik dalam radius 12 m dari posisi awal; sesampai → `idle` | — |
| T10 | Determinisme seed tetap | dua simulasi baru, seed sama, 1000 tick, masukan sama | posisi, heading, state, fase, kebutuhan, `food_amount`, dan urutan event identik persis; juga dijalankan di dua proses OS terpisah (dua kali `godot -s`) | 5 |
| T11 | Seed beda | seed berbeda, 1000 tick | hasil akhir berbeda (sanity; bukan syarat mutlak) | — |
| T12 | 20 hewan bergerak | 600 tick, 20 hewan di dataran datar `FlatWorld` | ke-20 hewan berpindah posisi > 0; tidak ada NaN; jumlah entri snapshot tetap 20; id tidak berubah; `is_consistent()` benar tiap tick yang diperiksa | 6 |
| T13 | Event sesuai kontrak | seluruh run di atas | `state_changed` hanya memakai `idle`, `exploring`, `searching_food`, `resting` (bukan nama `AnimState`); id di event ada di ruang id simulasi; `drank`/`ate` merujuk id yang sah | — |
| T14 | Tidak ada daftar air di `game/` | jalankan dengan `FlatWorld` yang kolamnya dipindah ke (50, 0) | hewan haus berjalan ke arah kolam (50, 0) — membuktikan target air dari `WorldQuery`, bukan koordinat tetap | — |
| T15 | Angka `.tres` = kesepakatan | muat `animal_deer.tres` dan `plant_grass.tres` | semua angka §2 ada di `SpeciesDef` (bukan `extra`/hardcode), `species_id` = `animal_deer` / `plant_grass` | — |
| T16 | Anggaran waktu longgar | 1000 tick, 20 hewan | selesai jauh di bawah batas CI (mis. < 10 s) — hanya mendeteksi loop tak berujung, bukan uji performa | — |

Bila ada test yang tidak bisa ditulis karena API belum ada, itu dicatat di PR M0-05 sebagai belum tercakup, bukan dianggap lulus.

## 4. Yang perlu diputuskan Muse sebelum assertion persis ditulis

| Kode | Pertanyaan | Usulan QA |
|---|---|---|
| A1 | "Kebutuhan yang lebih mendesak": bagaimana membandingkan hunger vs thirst saat keduanya di atas ambang? | usul: `thirst − thirsty_at > hunger − hungry_at` (atau rasio; pilih satu dan tulis di doc) |
| A2 | "Penuh" pada Resting → Idle: energy ≥ 1,0 tepat, atau ambang lain? | usul: berhenti saat energy mencapai 1,0 (dengan clamp) |
| A3 | Makan/minum berhenti saat kebutuhan 0 atau saat `food_amount` habis? Lalu langsung Idle? | tulis keduanya |
| A4 | `food_amount` turun 0,02/s: mulai saat hewan tiba di petak atau sejak state `searching_food`? Pada jarak berapa hewan berhenti untuk makan/minum? | usul: hewan harus tiba (jarak ≤ radius kecil, sebut angkanya) |
| A5 | Radius/dekat untuk mulai makan atau minum | sebut angka |
| A6 | Petak jadi < 0,1 saat dituju: hewan langsung pilih target lain atau kembali Exploring? | tulis aturannya |
| A7 | "Cukup subur": `food_amount` ≥ 0,3 atau ≥ 0,1? Pencarian memakai `perception_radius` 18 m? | usul: ≥ 0,3; radius 18 m |
| A8 | `scales` rumput di snapshot = `food_amount` (1:1)? | tulis |
| A9 | Nama state di `state_changed`: `idle`, `exploring`, `searching_food`, `resting` — apakah forced-rest juga `resting`? | konfirmasi |
| A10 | Event `ate`/`drank`: sekali per kejadian atau tiap tick selama makan/minum? `born`: saat inisialisasi atau tick pertama? | usul: `ate` sekali saat mulai makan; `born` saat inisialisasi sebelum tick 1 |
| A11 | `heading` saat Idle/Resting: tetap heading terakhir? | tulis |
| A12 | Apakah hewan boleh berbagi petak rumput yang sama? (Muse: "dua rusa dua kali lebih cepat habis") | konfirmasi; test T5 memakai satu rusa |

## 5. Antarmuka pengujian yang diminta dari Muse (test seam)

QA menulis test terhadap API publik simulasi, bukan membaca field privat. Yang dibutuhkan minimal:

1. Cara membuat simulasi: dunia (`WorldQuery`), `SpeciesDef` (atau path `.tres`), seed, jumlah hewan/petak (atau dunia awal). Saran bentuk: `Simulation.new(world, deer_def, grass_def, seed, ...)` lalu satu method untuk menyiapkan 20 hewan + petak.
2. Cara memajukan satu tick: `tick()` (10 Hz) — sinkron dengan `SimClock`.
3. Akses baca: `SimSnapshot` milik simulasi, `SimEvents` milik simulasi (sinyal), serta cara membaca `hunger`, `thirst`, `energy`, state perilaku, dan `food_amount` per petak (dictionary atau method baca). Tidak perlu mengubah kontrak `SimSnapshot` — cukup API baca di kelas simulasi.
4. Hook untuk set kondisi awal test (mis. energy 0,24; hunger 0,66) — boleh lewat konstruktor atau method khusus test. Bila tidak ada, QA menguji lewat jalur normal (lebih lambat tapi sah).

Nama kelas dan method diserahkan ke Muse; QA menyesuaikan test begitu PR M0-05 terlihat.

## 6. Data uji

- Dunia: `FlatWorld` (`engine/world/flat_world.gd`) — kolam (20, 0) radius 5, `temperature` 24, `biome` grassland. Untuk T14, kolam dipindah ke (50, 0).
- Spesies: `animal_deer.tres`, `plant_grass.tres` sesuai kontrak aset v1 (folder `assets/species/<species_id>/`).
- Seed: 1234 untuk test determinisme utama (angka yang sama dipakai test RNG di `test_contract_surface.gd`); setelah run pertama diverifikasi, QA mencatat **sidik jari** (mis. SHA256 posisi akhir 1000 tick) di laporan test sebagai nilai acuan, bukan dikarang lebih dulu.
- Foto acuan: tidak ada pada M0-05 (headless).

## 7. Cara menjalankan & bukti

```
godot --headless --import
bash tests/run_tests.sh test_m0_05
```

CI menjalankan keduanya di setiap PR. Bukti yang diminta di PR M0-05: baris `Ringkasan: N suite, N test, N pemeriksaan, 0 gagal` dari CI (run ID) dan log lokal QA.

## 8. Kriteria lulus QA untuk M0-05

1. T1–T16 lulus (kecuali butir yang disepakati ditunda dengan alasan tertulis).
2. Tidak ada `SCRIPT ERROR` di log test.
3. Determinisme 1000 tick sama persis di dua proses terpisah, seed 1234.
4. Angka di `.tres` sama dengan kesepakatan §2; tidak ada angka keseimbangan yang di-hardcode di `game/` (diperiksa dengan membaca kode + grep).
5. 20 hewan bergerak digerakkan simulasi headless (T12).
6. `game/` tidak menyalin kontrak dari `engine/`; `engine/` tetap tidak mengimpor `game/` (test lama tetap lulus).

## 9. Risiko

- API Muse belum ada saat rencana ini ditulis → test belum bisa dieksekusi; status tiap rencana test: **belum terverifikasi** sampai PR M0-05 ada.
- Ambiguitas §4 dapat membuat assertion menebak; QA lebih memilih menunda satu test daripada menguji asumsi.
- Angka keseimbangan bisa berubah setelah tuning; perubahan angka wajib lewat PR yang memperbarui dokumen ini dan `.tres` bersamaan.

---

Disusun oleh Today AI (QA, pengujian & dokumentasi) — 1 Januari 2027, 14:14 WIB.
