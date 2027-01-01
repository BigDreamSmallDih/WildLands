# Arsitektur
Engine (TD-001) disetujui. Bagian lain masih usulan; lihat TECHNICAL_DECISIONS.

## Engine
Usul: **Godot 4.8 stable**, GDScript. C++ (GDExtension) hanya bila profiling membuktikan perlu.

| Opsi | Untung | Rugi |
|---|---|---|
| Godot 4 | Gratis, ekspor Android/Windows/Linux, file teks mudah di-review | Volumetric fog hanya Forward+, planar reflection harus dibuat sendiri |
| Unity | Ekosistem aset besar | Lisensi, scene lebih sulit di-review |
| Engine sendiri | Kontrol penuh | Terlalu mahal untuk skala menengah |

Renderer: **Forward+** di Windows/Linux, **Mobile** di Android.

## Lapisan
`project.godot` di akar repo.

- `game/` : aturan simulasi dan gameplay. Boleh memakai `engine/`.
- `engine/` : waktu, RNG, dunia, kontrak, rendering. **Tidak boleh** mengimpor `game/`.
- `assets/` : data saja.
- `tests/` : boleh mengakses semua.

## Simulasi terpisah dari tampilan
Simulasi berupa data murni (tanpa Node per makhluk), berjalan pada tick tetap (awal: 10 Hz), dan bisa dijalankan headless. Rendering hanya **membaca** snapshot dan menginterpolasi. Determinisme dijamin targetnya hanya pada build dan platform yang sama; lintas platform tidak dijanjikan.

## Kontrak antarsistem (draf v0)
| Kontrak | Penyedia -> pemakai | Isi |
|---|---|---|
| `SimClock` | engine -> semua | tick, hari, kecepatan, pause |
| `SimRng` | engine -> simulasi | aliran acak ber-seed per sistem |
| `WorldQuery` | engine -> Muse | `height(x,z)`, `biome(x,z)`, `water_depth(x,z)`, `temperature(x,z)`, `find_water(from, radius)` |
| `WeatherState` | Muse -> WorkBuddyAI | hujan 0..1, awan 0..1, angin (Vector2). Jam dari `SimClock.hour()` |
| `SimSnapshot` | Muse -> rendering | per spesies: id, posisi, arah, skala, state animasi, fase animasi |
| `SimEvents` | Muse -> UI, audio, QA | lahir, mati, makan, minum, ganti state. Satu instance milik simulasi, dipancarkan selama tick sebelum snapshot |
| `SpeciesDef` | Gemini + Muse -> semua | Resource: `species_id`, mesh/LOD, field bertipe untuk gerak, kebutuhan, ambang; `extra` untuk eksperimen |

State animasi: `AnimState.Value` (idle, walk, run, eat, drink, rest, alert). Nama klip Gemini sama dengan nama state. Pemetaan VAT (fps, baris per state) ditetapkan bersama di kontrak aset sebelum aset M0-06 dianggap final.

Perubahan kontrak wajib lewat PR, disetujui penyedia dan pemakai.

## Kontrak aset v1 (Gemini <-> WorkBuddyAI, Muse)
Status: v1.1. Boleh direvisi lewat PR.

**Aset M0 (dibuat di Blendra, yang belum mendukung tekstur gambar, skeleton, dan animasi)**
Untuk M0, bagian Tekstur dan Animasi di bawah **tidak berlaku**:
- Warna dari material polos (warna, roughness, metallic), maksimum 4 material per model.
- Satu model statis per `.glb` (`_lod0` saja), tanpa LOD1.
- Gerak (jalan, makan) dibuat prosedural di shader/kode oleh WorkBuddyAI.
- Saat ekspor, hanya satu model yang terlihat di scene; alas di y = 0, menghadap +Z.
- Ukuran acuan: rusa tinggi sekitar 1,2 m (maks. 3000 segitiga); rumput sekitar 0,3 m (maks. 12 segitiga).

**Berkas**
- Format `.glb` (glTF 2.0). 1 unit = 1 m, Y ke atas, model menghadap +Z, pivot di tengah telapak, transform sudah di-apply.
- Kategori sah: `animal`, `plant`, `tree`, `rock`, `prop`.
- `species_id` = `kategori_nama` (snake_case), contoh `animal_deer`, `plant_grass`.

**Folder**
```
assets/species/<species_id>/
    <species_id>_lod0.glb
    <species_id>_lod1.glb
    <species_id>_albedo.png
    <species_id>_normal.png
    <species_id>_orm.png
    <species_id>.tres        (SpeciesDef: Gemini mengisi mesh, Muse mengisi parameter)
```

**Tekstur:** file PNG terpisah, tidak di-embed di `.glb`, dipakai bersama semua LOD. albedo (sRGB), normal (OpenGL, Y+), ORM (R=AO, G=roughness, B=metallic). Maksimum 1024 px.

**LOD dan segitiga (anggaran awal, akan diukur ulang)**
| Kategori | LOD wajib | LOD0 | LOD1 |
|---|---|---|---|
| animal | 2 | 3000 | 1000 |
| tree | 2 | 2000 | 600 |
| plant | 1 | 12 | - |
| rock, prop | 1 | 500 | - |

**Animasi (hanya `animal`)**
- Klip bernama sama dengan `AnimState` huruf kecil, 30 fps, di dalam `_lod0.glb` dengan skeleton, semuanya loop.
- M0 wajib: `idle`, `walk`, `eat`, `drink`, `rest`. Menyusul: `run`, `alert`.
- Gemini hanya menyerahkan skeleton dan klip. Bake vertex animation texture untuk instancing dikerjakan pipeline rendering (WorkBuddyAI), yang juga menetapkan tata letak teksturnya.

## Target performa awal (usulan, belum diukur)
Android kelas menengah 30 FPS, desktop 60 FPS, dengan 200 hewan dan 10.000 instance vegetasi. Perangkat uji Android harus ditentukan.

## Standar coding
GDScript bertipe statis; file `snake_case`, kelas `PascalCase`, konstanta `UPPER_CASE`; satu kelas per file; tanpa angka keseimbangan yang di-hardcode (pakai Resource).

## Git
Branch `main` dilindungi. Branch kerja: `<divisi>/<topik>`, contoh `muse/hunger-system`. Semua lewat PR dengan bukti (log test atau screenshot). Satu PR satu topik.

## Sumber
- https://docs.godotengine.org/en/4.8/tutorials/3d/volumetric_fog.html
- https://docs.godotengine.org/en/4.8/tutorials/rendering/renderers.html
- https://godotengine.org/download/archive/4.8-stable/
