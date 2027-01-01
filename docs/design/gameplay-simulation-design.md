# WILDLANDS — Rancangan Sistem Simulasi Hewan Pertama

Divisi: Gameplay & Simulasi Ekosistem (Muse)
Status: rancangan awal, menunggu kontrak arsitektur dari Claude (pemimpin teknis)

## 1. Hasil audit repository (1 Jan 2027)

Repository `BigDreamSmallDih/WildLands` masih kosong: belum ada commit,
belum ada engine, belum ada struktur data hewan, belum ada sistem gameplay
atau simulasi apa pun. Jadi tidak ada yang perlu dimigrasikan; yang dibutuhkan
sebelum implementasi adalah keputusan fondasi:

1. Engine/bahasa (menentukan bahasa modul simulasi dan cara integrasi render).
2. Kontrak interface antara simulasi dan engine/render (pemilik: Claude +
   WorkBuddyAI).
3. Format data spesies dan aset hewan (pemilik: Gemini).

Rancangan di bawah sengaja engine-agnostic: inti simulasi adalah modul murni
tanpa dependensi render, diuji headless, lalu dihubungkan ke engine lewat
interface tipis.

## 2. Prinsip

- Simulasi berjalan dengan tick tetap (fixed timestep, mis. 10 tick/detik
  simulasi) yang terpisah dari frame rate render. Render menginterpolasi
  posisi antar-tick.
- Deterministik dengan seed: dunia yang sama + seed yang sama = hasil yang
  sama. Ini syarat untuk pengujian perilaku (Today AI) dan reproduksi bug.
- Data-driven: spesies didefinisikan sebagai data (kecepatan, kebutuhan,
  diet, radius persepsi), bukan subclass per hewan.
- Setiap perilaku adalah state dengan kondisi masuk, aksi per tick, dan
  kondisi keluar yang eksplisit. Tidak ada perilaku kompleks sebelum
  dibutuhkan.

## 3. Struktur data inti

### Animal
- `id`, `species_id`
- `position` (vec3), `heading` (yaw), `velocity`
- Kebutuhan 0..1: `hunger` (0 kenyang, 1 sangat lapar), `thirst`, `energy`
  (1 segar, 0 kelelahan)
- `state` (perilaku aktif) + `state_time` (lama di state ini)
- `target` (id makanan/air/hewan lain atau titik tujuan, bisa kosong)
- `group_id` (kawanan, bisa kosong)

### Species (data)
- `name`, `diet` (herbivora/karnivora/omnivora)
- `walk_speed`, `run_speed`, `turn_rate`
- `perception_radius`, `flee_radius`, `social_radius`
- Laju kebutuhan per detik simulasi: `hunger_rate`, `thirst_rate`,
  `energy_drain_rate`, `energy_regen_rate` (saat istirahat)
- Ambang perilaku: `hungry_at`, `thirsty_at`, `tired_at`
- Referensi aset untuk Gemini: `model_id`, `skeleton_id`, daftar animasi
  yang dibutuhkan (idle, walk, run, eat, drink, rest, alert)

### World / ekosistem
- `time`: jam dunia, panjang hari, musim (tahap awal: siklus siang-malam)
- Sumber daya: titik makanan (`food_sources`: posisi, jenis, jumlah,
  laju tumbuh kembali) dan titik air (`water_sources`: posisi, radius)
- `temperature`, `rain` sebagai kondisi lingkungan global tahap awal
- Daftar hewan, indeks spasial sederhana (grid) untuk query tetangga

## 4. Mesin perilaku (state machine)

Prioritas evaluasi tiap tick, dari tertinggi:
Fleeing > Searching Food (termasuk minum) > Resting > Social > Exploring > Idle

| State | Kondisi masuk | Aksi per tick | Kondisi keluar |
|---|---|---|---|
| Idle | Default; tidak ada kebutuhan mendesak | Diam, sesekali menoleh; energi pulih pelan | Ada pemicu state lain, atau timer idle habis -> Exploring |
| Exploring | Dari Idle setelah timer, atau target hilang | Jalan ke titik acak dalam radius jelajah | Sampai tujuan -> Idle; kebutuhan/bahaya muncul |
| Searching Food | hunger >= hungry_at atau thirst >= thirsty_at | Cari sumber terdekat sesuai kebutuhan yang lebih mendesak, jalan ke sana, makan/minum (kebutuhan turun, jumlah sumber berkurang) | Kenyang/tidak haus -> Idle; sumber habis -> cari berikutnya atau Exploring |
| Resting | energy <= tired_at dan tidak ada bahaya dekat | Diam/berbaring, energi pulih cepat | energy penuh -> Idle; bahaya mendekat -> Fleeing |
| Fleeing | Predator/ancaman dalam flee_radius | Lari menjauhi ancaman dengan run_speed, energi terkuras lebih cepat | Ancaman di luar perception_radius selama beberapa detik -> Idle/Exploring |
| Social Interaction | Hewan sejenis dalam social_radius, kebutuhan aman | Mendekat/mengikuti anggota kawanan, menjaga jarak nyaman | Kebutuhan mendesak atau bahaya -> state prioritas lebih tinggi |

Catatan: makan dan minum berbagi state Searching Food pada tahap awal dengan
target berbeda; dipisah hanya bila perilaku keduanya terbukti berbeda.

## 5. Simulasi ekosistem tahap awal

- Makanan berkurang saat dimakan, tumbuh kembali perlahan (regrowth rate),
  dipengaruhi musim/temperature secara sederhana.
- Air tidak habis pada tahap awal (sumber tetap), kebutuhan haus yang bergerak.
- Energi terkuras oleh aktivitas (lari > jalan > diam), pulih saat Resting.
- Interaksi antarspesies tahap awal: predator memicu Fleeing pada mangsa;
  herbivora bersaing atas sumber makanan yang sama. Predasi (membunuh/makan
  hewan lain) belum di tahap pertama.
- Perubahan dunia: siklus siang-malam memengaruhi aktivitas (spesies diurnal
  cenderung Resting malam hari), temperature memengaruhi laju haus.

## 6. Interface integrasi (usulan kontrak, menunggu Claude)

Simulasi mengekspos, per tick:
- Snapshot hewan: id, species_id, posisi, heading, state, kecepatan
  (cukup bagi WorkBuddyAI untuk memilih animasi: idle/walk/run/eat/drink/rest)
- Event: `state_changed`, `ate`, `drank`, `fled`, `joined_group`
  (untuk audio, UI, dan pengujian Today AI)

Engine/render memberi ke simulasi:
- `dt` tick dan perintah eksternal (spawn hewan, ubah kondisi lingkungan)
- Query terrain: ketinggian tanah di (x,z) dan apakah titik bisa dilalui
  (tahap awal boleh datar: y=0, semua bisa dilalui)

Kebutuhan aset ke Gemini per spesies: model, skeleton, dan animasi
idle/walk/run/eat/drink/rest/alert dengan nama yang konsisten dengan state.

## 7. Skenario pengujian untuk Today AI

1. Herbivora lapar menemukan makanan terdekat dan hunger turun setelah makan.
2. Hewan haus memilih air ketika thirst lebih mendesak dari hunger.
3. Hewan lelah masuk Resting dan bangun saat energi penuh.
4. Mangsa masuk Fleeing saat predator masuk flee_radius dan berhenti
   setelah aman.
5. Dua hewan sejenis berkumpul (Social) tanpa saling menembus.
6. Determinisme: seed sama, 1000 tick, posisi akhir identik.
7. Sumber makanan habis lalu tumbuh kembali sesuai regrowth rate.

## 8. Urutan implementasi yang diusulkan

1. Keputusan engine + kontrak interface (Claude).
2. Modul simulasi murni + unit test headless untuk state machine dan
   kebutuhan (tanpa render).
3. Satu spesies herbivora + makanan/air + siklus siang-malam, terlihat
   bergerak di engine dengan placeholder dari Gemini/WorkBuddyAI.
4. Spesies kedua (predator pemicu Fleeing) + Social/kawanan.
5. Tuning ekosistem: regrowth, kompetisi, temperature.
