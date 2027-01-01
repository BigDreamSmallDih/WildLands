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
| `WorldQuery` | engine -> Muse | `height(x,z)`, `biome(x,z)`, `water_depth(x,z)`, `temperature(x,z)` |
| `WeatherState` | Muse -> WorkBuddyAI | hujan 0..1, awan 0..1, angin (Vector2), jam 0..24 |
| `SimSnapshot` | Muse -> rendering | per spesies: id, posisi, arah, skala, state animasi, fase animasi |
| `SimEvents` | Muse -> UI, audio, QA | lahir, mati, makan (dengan id entitas) |
| `SpeciesDef` | Gemini + Muse -> semua | Resource: `species_id`, mesh/LOD, parameter kebutuhan |

Perubahan kontrak wajib lewat PR, disetujui penyedia dan pemakai.

## Kontrak aset (Gemini <-> WorkBuddyAI)
- Format `.glb` (glTF 2.0). 1 unit = 1 m, Y ke atas, model menghadap +Z, pivot di tengah telapak.
- Nama: `kategori_nama_lodN.glb`, contoh `animal_deer_lod0.glb`.
- Tekstur: albedo (sRGB), normal (OpenGL, Y+), ORM (R=AO, G=roughness, B=metallic). Maksimum awal 1024 px.
- Anggaran segitiga awal (akan diukur ulang): hewan 3000, pohon 2000, rumput 12.
- Hewan yang di-instancing memakai vertex animation texture atau animasi shader, bukan skeleton. Hewan dekat kamera boleh memakai skeleton.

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
