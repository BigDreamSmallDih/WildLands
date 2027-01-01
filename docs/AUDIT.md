# Audit Teknis, 1 Januari 2027

Diperiksa: `github.com/BigDreamSmallDih/WildLands` dengan `git clone` dan `git ls-remote`.

## Temuan
- Repository **kosong**: tidak ada commit, branch, atau file.
- Repository **publik**.
- Saat audit, akses tulis sesi Claude sempat ditolak; pemilik proyek kemudian mengizinkan push.

## Sistem tersedia
Tidak ada.

## Sistem belum tersedia
| Sistem | Pemilik |
|---|---|
| Proyek engine, loop simulasi, waktu, RNG ber-seed, kontrak antarsistem, save/load | Claude |
| Dunia/terrain, query lingkungan | Claude (kontrak), Muse (aturan ekologi) |
| Cuaca (state) | Muse; tampilannya WorkBuddyAI |
| Hewan, tumbuhan, kebutuhan, perilaku, rantai makanan | Muse |
| Model, tekstur, animasi, LOD | Gemini |
| Rendering, material, cahaya, efek | WorkBuddyAI |
| Test, CI, build Android/Windows/Linux | Today AI |
| Kamera, input sentuh/mouse, UI | Belum ada pemilik. Usul: Muse untuk gameplay UI, Claude untuk input |
| Audio | Belum ada pemilik |

## Evaluasi struktur folder yang diusulkan
Struktur layak dipakai. Catatan:
1. `engine/` perlu definisi jelas: di sini berarti kode teknis yang tidak tahu aturan game, **bukan** engine buatan sendiri.
2. Git tidak menyimpan folder kosong, jadi tiap folder diberi README.
3. Audio dan UI belum punya tempat dan pemilik.
4. Lisensi belum ditentukan, padahal repo publik.

## Risiko utama
- Engine belum diputuskan. Semua pekerjaan lain bergantung padanya.
- Volumetric fog Godot tidak jalan di renderer Mobile (Android).
- Instancing massal tidak mendukung skeletal animation per hewan; aset dan animasi harus dirancang untuk itu sejak awal.
- Lima AI tanpa saluran bersama: koordinasi hanya lewat repo dan pemilik proyek.
