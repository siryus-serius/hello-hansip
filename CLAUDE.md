# Hello Hansip — instruksi untuk Claude Code

- Game **Godot 4.7** (GDScript, renderer GL Compatibility). Bahasa komunikasi: **Bahasa Indonesia**.
- **Baca `CATATAN-PROYEK.md` dulu** di awal sesi. Desain lengkap di `GDD.md` (versi terbaru berlaku). `DESAIN-DETAIL.md` masih angka lama.
- Update `CATATAN-PROYEK.md` (bagian status & log sesi) di akhir sesi kalau ada perubahan penting.

## Aturan kode
- GDScript bertipe (`var x: int`, `-> void`). Pakai `maxf/minf/clampf`, bukan `max/min`.
- Konstanta gameplay di atas script sebagai `const` agar mudah di-tuning.
- Edit kecil saja; jangan tulis ulang file utuh kecuali diminta.
- Jangan sentuh folder `.godot/` dan `skills-github/`.
- **Aset**: baca `assets/INDEX.md` saja, jangan buka gambar/`*.import` kecuali perlu. `_sumber/` = file asli (abaikan).
- Godot tidak ada di PATH: `C:/Users/siryu/Downloads/app/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe` (jalankan via Bash).

## Verifikasi (wajib sebelum bilang selesai)
```bash
godot --headless --path . --import
godot --headless --path . --quit-after 600 > run.log 2>&1
godot --headless --path . res://scenes/desa.tscn --quit-after 600 >> run.log 2>&1   # scene utama = menu, jadi uji desa juga
grep -nE "SCRIPT ERROR|^ERROR:" run.log   # kosong = lulus
```
Godot keluar dengan kode 0 walau ada error, jadi selalu baca log-nya.
