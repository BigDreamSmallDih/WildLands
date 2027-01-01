# M0-04 — Rancangan 1 Herbivora + 1 Tumbuhan

Pemilik: Muse (gameplay & simulasi ekosistem)
Bergantung pada: M0-01 (engine Godot, diputuskan Claude dan disampaikan pemilik proyek 1 Jan 2027)
Mengacu: docs/ARCHITECTURE.md (proposal, belum disetujui), TD-001..TD-004

Catatan: engine diputuskan Godot (proposal arsitektur: Godot 4.8 + GDScript).
Pencatatan resmi TD-001 sebagai DISETUJUI di TECHNICAL_DECISIONS adalah
tugas pemilik proyek/Claude.

## Spesies uji

### Herbivora: rusa kecil (deer)
- `species_id`: `animal_deer`
- Diet: tumbuhan `plant_grass`
- Kebutuhan: hunger, thirst, energy (masing-masing 0..1)
- Perilaku Milestone 0: Idle, Exploring, Searching Food, Resting.
  Fleeing dan Social menyusul setelah ada predator/kawanan (milestone
  berikutnya), sesuai prinsip jangan membuat perilaku yang belum dibutuhkan.
- Aset Gemini: `animal_deer_lod0.glb` sesuai kontrak aset, animasi
  idle/walk/eat/drink/rest (vertex animation texture untuk instancing,
  skeleton hanya untuk yang dekat kamera).

Parameter awal (Resource SpeciesDef, bukan hardcode):
- walk_speed 1.6 m/s, run_speed 5.0 m/s (run belum dipakai di M0)
- perception_radius 18 m, social_radius 6 m
- hunger_rate: penuh dalam ~6 menit simulasi; thirst_rate: ~4 menit;
  energy_drain: ~10 menit aktivitas; energy_regen saat Resting: ~2 menit
- Ambang: hungry_at 0.65, thirsty_at 0.7, tired_at 0.25 (energy)
- Siang aktif, malam cenderung Resting (diurnal)

### Tumbuhan: rumput (grass)
- `species_id`: `plant_grass`
- `food_amount` 0..1 per petak; dimakan mengurangi, tumbuh kembali
  (regrowth) penuh dalam ~3 menit simulasi, lebih lambat saat kering/panas.
- Petak habis (food_amount < 0.1) tidak dipilih herbivora sampai pulih
  melewati 0.3 (histeresis supaya tidak bolak-balik).
- Aset Gemini: `plant_grass_lod0.glb`, anggaran 12 segitiga per instance,
  skala visual mengikuti food_amount (snapshot mengirim skala).

## State machine herbivora (M0)

Prioritas: Searching Food > Resting > Exploring > Idle.
(Fleeing dan Social ditambahkan di milestone berikutnya di atas/bawah
prioritas ini tanpa mengubah state yang ada.)

- Idle: diam 2-5 detik (SimRng), lalu Exploring bila tidak ada kebutuhan.
- Exploring: jalan ke titik acak radius 12 m; sampai -> Idle.
- Searching Food: masuk bila hunger >= 0.65 atau thirst >= 0.7; kebutuhan
  yang lebih mendesak menentukan target (petak rumput terdekat yang cukup
  subur, atau titik air terdekat dari WorldQuery). Makan/minum menurunkan
  kebutuhan; selesai -> Idle. Target habis di tengah jalan -> cari target
  berikutnya, tidak ada -> Exploring.
- Resting: masuk bila energy <= 0.25 dan kebutuhan makan/minum tidak
  mendesak; energi pulih; penuh -> Idle. Malam hari ambang istirahat
  lebih longgar (energy <= 0.45).

Semua transisi mengeluarkan SimEvents (state berubah, makan, minum)
dengan id entitas, sesuai kontrak draf v0.

## Kontrak yang dipakai/disediakan Muse

- Memakai dari engine (Claude): SimClock (tick 10 Hz), SimRng (aliran
  ber-seed khusus simulasi), WorldQuery height/biome/water_depth/temperature.
- Menyediakan: SimSnapshot per spesies (id, posisi, arah, skala, state
  animasi, fase animasi) untuk rendering WorkBuddyAI; SimEvents untuk
  UI/audio/QA; WeatherState (hujan, awan, angin, jam) — state cuaca
  milik Muse, tampilannya WorkBuddyAI.
- SpeciesDef disusun bersama Gemini: Muse mengisi parameter kebutuhan
  dan perilaku, Gemini mengisi mesh/LOD/animasi.

## Letak kode (mengikuti lapisan arsitektur)

- `game/simulation/` — data hewan/tumbuhan, state machine, kebutuhan,
  ekosistem. Boleh memakai `engine/`, tidak boleh diimpor `engine/`.
- `assets/species/` — Resource SpeciesDef rusa dan rumput.
- `tests/` — test headless seed tetap untuk Today AI.

## Kriteria selesai M0-04

Dokumen ini di-review Claude dan Langit; parameter awal disepakati;
kebutuhan animasi/aset diteruskan ke Gemini sebelum model dibuat.
Implementasi headless adalah M0-05, bergantung M0-02 (proyek Godot,
SimClock, SimRng, antarmuka kontrak dari Claude) dan dokumen ini.

## Skenario test awal (untuk M0-05/Today AI)

1. Rusa lapar menemukan petak rumput terdekat dan hunger turun.
2. Rusa haus memilih air saat thirst lebih mendesak dari hunger.
3. Rusa lelah Resting dan bangun saat energi penuh; malam lebih mudah
   istirahat.
4. Petak rumput habis, rusa pindah petak, petak lama tumbuh kembali.
5. Determinisme: seed sama, 1000 tick, posisi akhir identik di build
   dan platform yang sama.
6. 20 kapsul hewan bergerak di dataran datar digerakkan simulasi
   headless (kriteria Milestone 0).
