class_name AnimState
extends RefCounted
## Nilai bersama untuk SpeciesSnapshot.anim_states. Muse menulis, rendering membaca,
## Gemini menyiapkan klip dengan nama yang sama (huruf kecil).
## Tambahkan nilai baru hanya di akhir supaya angka lama tidak bergeser.

enum Value { IDLE, WALK, RUN, EAT, DRINK, REST, ALERT }
