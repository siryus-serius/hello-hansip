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

## properti/
lampu_jalan 64 · bangku_1..3 64 · tempat_sampah 64
pohon_01..12 (01,04,06–09,12: 64 · 05: 128 · 02,03: 27x30 · 10: 18x42 · 11: 30x34)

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
