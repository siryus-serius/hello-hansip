# Indeks Aset (baca ini, jangan buka gambar satu-satu)
Semua PNG pixel art, filter Nearest (project setting). Ukuran = piksel asli.
Aset dunia sudah dikecilkan ke skala asli (sumber digambar ×10). Grid dunia: **64 px = 1 tile**.
Sumber asli (.aseprite, PNG besar, zip/rar) ada di `_sumber/` (di-.gdignore, jangan dibaca).

## bangunan/ (tampak depan)
rumah_1 87x104 · rumah_2 104x74 · rumah_3 109x76 · rumah_4 71x50 · rumah_5 64x57 · rumah_6 100x107 · rumah_7 130x156 · rumah_8 96x86
balai_desa 64 · pos_hansip 64 · terowongan 64 · lahan_kosong 128

## jalan/ (tile 64, putar untuk arah lain)
aspal_lurus · aspal_ujung · aspal_belok (L) · aspal_pertigaan (T)
tanah_lurus · tanah_belok · tanah_pertigaan  (jalan tanah/lumpur, GDD v1.4)

## tanah/
rumput_bunga, rumput_bunga_transparan — tilesheet 96x96, tile 16x16 (6x6). Oleh Styloo.
desa/ (pixeljad "Tileset Village Top Down", versi DAY; malam = CanvasModulate):
  rumput, tanah, air 16 (bisa diulang) · rumput_detail_1..6, tanah_detail_1..5, air_detail_1..5 16
  terrain_1,2,5 48x48 · terrain_3,4 48x64 · terrain_3_lengkung 32 · terrain_4_lengkung 32x48 (tebing/tepi)

## shader/
pixel_water.gdshader — air animasi untuk ColorRect (CC0, Francisco Cidade). Param: pixel_size, land_amount, preset…

## bangunan/ tambahan (pixeljad, kerapatan piksel 16 → lebih kasar dari aset 64-an)
rumah_atap_biru 80x112 · rumah_atap_oranye 128x112 · gereja 128x112

## properti/
lampu_jalan 64 · bangku_1..3 64 · tempat_sampah 64
pohon_01..12 (01,04,06–09,12: 64 · 05: 128 · 02,03: 27x30 · 10: 18x42 · 11: 30x34)
pixeljad: pohon_besar_1..3 48 · pagar_1,2 16 · jembatan 96x48 · sumur 32x48 · tangga 32x64
Catatan skala: tempat_sampah & bangku tampak kebesaran → dipakai skala 0.5 di peta. pohon_06/07 = cemara (bersalju), tidak dipakai.
Buatan generator `tools/buat_aset.gd`: dermaga 28x72 · pelampung 5x7 · semak_h 16x14 & semak_v 10x16 (pagar hidup, bisa diulang) · pagar_v 6x16 (tiang pagar vertikal, pasangan pagar_1) · cctv 12x10

## kendaraan/ (generator, placeholder — ganti dengan gambar tim)
onthel 22x14 · motor_bebek 24x14 · motor_trail 24x14 — tampak samping menghadap kanan (flip untuk kiri)

## karakter/template & ekspresi (Eris Esra, gratis komersial, dilarang dijual ulang)
template/badan_16x32_{walk,idle,run,interact,hit,jump,punch,rotate} — badan polos, sel 48x48, dasar karakter modular hansip/Kades
template/badan_16x16_semua 384x1728 · ekspresi/ekspresi_1,2 160x352

## karakter/
potret_01..10 64 — potret kepala+badan (01 = hansip seragam hijau). Untuk panel/kustomisasi.
potret_pedagang_1..3 64
npc/npc_01..15 128x208 — spritesheet berjalan (kolom IDLE | WALK, ada label teks di baris atas). Tiny Neighbours Vol1 (@Vryell, aset berbayar).

## ui/ (ukuran besar, BELUM skala asli, latar sudah transparan → skala di Godot)
notif/ maling, banjir, kebakaran, mati_listrik, hewan, mancing, template — papan penanda ±430x742 (banjir/kebakaran ±288x494)
trait/ penghasilan, event, upgrade_cepat, senang_hansip, kecepatan_hansip, template ±575 · terkunci, terbuka
bar/ kesehatan, kesenangan, uang
tombol/ panah_kiri/kanan, latar, latar_upgrade, kontrol, waktu_jeda/main/cepat/lambat, main, keluar, pengaturan, statistik, musik, simpan, simpan_baru, ui_sembunyi/tampil, volume_naik/turun/mati
panel/ karakter, kustom_karakter, template, game_over
emote/ angry, evil, exclamation, happy, heart, heartbreak, interrogation, sad, star, surprised — 64x16 (strip 4 frame 16x16)
sheet/ koleksi_1 (panel, bar, tombol), koleksi_2 (ikon notif, ikon trait, ikon media) — belum dipotong

## audio/ (diputar lewat autoload `Audio`, lihat `autoload/audio.gd`)
musik/: menu_utama.wav (belum dipakai, menunggu menu utama) · gameplay.wav (scene desa) · game_over.wav (belum dipakai)
sfx/: ui_hover, ui_klik (otomatis semua tombol) · laporan_warga (laporan sumber warga) · dispatch_laporan (laporan patroli/CCTV) · dispatch_berangkat · dispatch_berhasil · dispatch_gagal

## font/
BitcountSingle.ttf — font UI utama (project setting `gui/theme/custom_font`), OFL 1.1 (OFL.txt)

## ui/logo/
hello_hansip 452x135 (logo game, pixel art, menu skala 1.7) · terra_interactive 1200x381 (splash, filter Linear; asli 5096 px di `_sumber/logo/`)

## lang/
Terjemahan Inggris: inti.csv (GameState & data), panel.csv (panel 1–8), menu.csv (menu, HUD, tutorial), ui2.csv (pengaturan, ekonomi, kalah). Kunci = teks Indonesia. Glosarium: lang/GLOSARIUM.md.
