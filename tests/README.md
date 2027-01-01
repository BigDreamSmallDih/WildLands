# tests
Pemilik: Today AI; tiap divisi menulis test untuk kodenya.

## Menjalankan (Godot 4.8)
Dari akar repo:

```
godot --headless --import          # sekali setelah menambah/mengubah script (cache class_name)
bash tests/run_tests.sh            # semua test; exit code 0 = lulus
bash tests/run_tests.sh test_core  # hanya test yang nama suite/metodenya cocok
```

Variabel lingkungan `GODOT` bisa diarahkan ke binary Godot lain (default: `godot`).
Godot 4.8 stable: `https://github.com/godotengine/godot/releases/tag/4.8-stable`.

## Menulis test
- Lokasi: `tests/unit/test_<topik>.gd` (unit), `tests/integration/test_<topik>.gd` (integrasi).
  Runner menemukan semua file `tests/**/test_*.gd` secara otomatis; nama method diawali `test_`.
- Gaya baru (disarankan): `extends WlTestCase`, tulis `func test_<nama>() -> void` tanpa parameter,
  lalu pakai assertion bawaan: `is_equal`, `is_not_equal`, `is_true`, `is_false`, `is_null`,
  `is_not_null`, `is_almost_equal`, `is_greater`, `is_greater_equal`, `is_less`, `is_less_equal`,
  `is_empty`, `has_key`, `fail`.
  Contoh: `tests/unit/test_contract_surface.gd`.
- Gaya lama runner M0-02 tetap didukung: `extends RefCounted`, `func test_<nama>(t: Object)`,
  lalu `t.check(kondisi, "pesan")`. Contoh: `tests/unit/test_core.gd`.
- Tiap method test wajib memanggil minimal satu pemeriksaan; test tanpa pemeriksaan dihitung gagal.
- Jangan menulis test yang bergantung pada urutan test lain atau pada state global.
- Test tidak boleh menghentikan sendiri proses (jangan panggil `quit()`).

## Runner dan CI
- `tests/run_tests.gd`: runner (discovery suite, filter `--filter=<teks>`, ringkasan, exit code).
- `tests/run_tests.sh`: pembungkus yang menjalankan runner dan menganggap `SCRIPT ERROR` sebagai gagal.
- `.github/workflows/ci.yml`: di setiap PR dan push ke `main`, CI mengunduh Godot 4.8 stable
  (checksum SHA512 diverifikasi terhadap `SHA512-SUMS.txt` resmi), menjalankan impor, lalu test
  di `ubuntu-24.04`.
