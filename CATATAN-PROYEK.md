# Catatan Proyek: Hello Hansip

> Baca file ini dulu di setiap sesi baru. Update di akhir sesi kalau ada perubahan penting.
> Terakhir diperbarui: 27 Nov 2026

## Ringkasan
Game top-down 2D. Pak Hansip ronda malam 22:00–05:00 menjaga kampung dari maling.
Engine: **Godot 4.7** (diuji di 4.7.2) (GDScript, renderer GL Compatibility). Lokasi: `D:\claude\projek hansip`.

## Status saat ini
Prototipe jalan (dites headless + screenshot, tanpa error). Semua grafis digambar pakai `_draw()`, belum ada sprite/suara.

## Struktur file
| File | Isi |
|---|---|
| `project.godot` | Config, main scene, viewport 1280x720 |
| `scenes/main.tscn` | Root Node2D + `main.gd` (semua dibangun lewat kode) |
| `scripts/main.gd` | Peta, rumah (collision), lampu, spawn maling, aturan, HUD |
| `scripts/player.gd` | CharacterBody2D: gerak, lari+stamina, teriak |
| `scripts/maling.gd` | Node2D: state MENDEKAT → MENCURI → KABUR |
| `scripts/indicator.gd` | HUD: tanda "!" / panah ke maling yang sedang mencuri |
| `skills-github/` | Salinan skill dari GitHub (sudah diaudit), bukan bagian game |

## Aturan game (angka ada di `const` atas script)
- 1 malam = 420 menit game, 0,5 detik nyata per menit (±3,5 menit).
- Maling muncul dari tepi peta setiap 8→3 detik (makin malam makin sering), maks 6 sekaligus.
- Maling mencuri 5 detik. Kabur kalau player < 110 px. Tertangkap kalau player < 70 px + Spasi.
- Lolos membawa karung = rumah kecurian. 3 rumah = kalah. Sampai 05:00 = menang.
- Kentongan (E, dekat pos ronda): semua maling kabur, cooldown 20 detik.
- Kecepatan: player 240 / lari 390; maling jalan 110→160, kabur 230.

## Kontrol
WASD/Panah jalan · Shift lari · Spasi tangkap · E kentongan · R ulang.
Input map dibuat lewat kode di `main.gd::_setup_input()`, bukan di project.godot.

## Keputusan desain
- Prototipe dulu dengan bentuk sederhana; sprite menyusul.
- Kegelapan: `CanvasModulate` + `PointLight2D` (senter player, lampu jalan, pos ronda). Maling hanya terlihat di area terang. Itu disengaja.
- Maling jalan lurus menembus rumah ("lompat pagar"), belum ada pathfinding.
- Peta 2400x1600, jalan di x=400/1200/2000 dan y=400/800/1200, 24 rumah.

## Bug / keterbatasan yang diketahui
- Maling melewati rumah (tidak ada navigasi).
- Belum ada suara, menu utama, pause, atau simpan skor.
- Semua dibangun di `main.gd`; perlu dipecah jadi scene terpisah saat fitur bertambah.

## ⚡ Perubahan besar (GDD v0.2)
Pemain = **Kepala Desa** (manajemen + dispatch laporan warga, blusukan opsional). Referensi: Roblox *Run a Police Station*.
Kelelahan → dipulihkan **kopi & gorengan** (efek menurun kalau berlebihan), max 100 = **tumbang, pulang tidur** (kualitas tidur = level rumah hansip).
Stres → dipulihkan **healing**: catur, mancing, voli, nonton bola, karaoke, pijat; hobi hansip ×1,5.
Fitur dari teman: Mission, Upgrade rumah & bangunan, Resource management, Character customize — semua sudah masuk GDD v0.2. Rokok masih ❓.
**GDD v0.3**: resource = **Anggaran Desa** dibagi ke pos (Keamanan, Supply, Pembangunan, Kesejahteraan, Cadangan), LPJ tiap akhir ronde. Mode **Campaign** (1 ronde = 1 tahun anggaran, 8 ronde = 1 masa jabatan, ada ending) + **Endless**. **Bar Maling** 0–100: peluang maling = 5% + 0,9×bar (penuh = 95%); diturunkan lewat tugas hansip: ketuk tiang listrik (−8/ketukan), ronda keliling (−4/jam), jaga pos (−1/jam).
**GDD v0.4**: struktur **ala Balatro** — Ronde 1–8 (=Ante), tiap ronde 3 malam: Biasa / Ramai (×1,5) / Genting (×2 + aturan khusus). Target **Poin Aman = Dasar × Pengganda**. Siang = Pasar Desa (shop). **Kebijakan Desa** = joker (5 slot). Skip malam = liburkan hansip + Hadiah Libur. Tamat ronde 8 → ending → Endless.
**GDD v0.5 (BERLAKU)**: struktur Balatro & campaign **dihapus** → **Endless Tycoon**. Ekonomi **Kas Desa** (iuran harian, Dana Desa bulanan × evaluasi, BUMDes pasif; gaji, supply, perawatan, listrik). Status desa Tertinggal→Berkembang→Maju→Mandiri. **Pilkades tiap 8 tahun** = ujian berkala. Kebijakan Desa (Perdes) slot 3–6. **Mati listrik → Bar Maling langsung 100 & terkunci** sampai genset / lampu teplok tiap zona / PLN pulih.
**GDD v0.6**: kapasitas hansip dari level balai (3→40) & pos (2→6), Kepala Regu otomatis; warga pindahan terima/tolak; skala maks ±1.200 KK (4 dusun, ±24 RT); jalan tumbuh otomatis (setapak→paving→aspal); jaga material proyek; lampu jalan/surya & CCTV dipasang bebas; usaha warga (izin + retribusi + patroli + **kontrak jasa keamanan** Dasar/Siaga/Prioritas, negosiasi, meter kepuasan; usaha hanya muncul jika Indeks Kemakmuran & Keamanan memenuhi syarat per tingkat usaha); event desa (nikahan, pasar malam, dll). Pertanyaan terbuka kini di GDD §22.
**GDD v0.7**: 1 hari ±7–8 menit (siang 10 dtk/jam, malam 40 dtk/jam), 1 bulan = 10 hari, 1 tahun = 12 bulan; kecepatan Jeda/1x/2x/4x; **prank**: di 2x/4x tidak ada notif/auto-pause, hanya ikon selama 30 menit game (2x≈10 dtk, 4x≈5 dtk), terlewat = ketahuan di laporan pagi. 
**GDD v1.0 (BERLAKU)**: Pemain selalu Kades. **Pilkades dihapus** → Rapat Evaluasi bulanan (BPD) & tahunan (Camat). **Tidak ada game over**: Stabil→Rawan→Krisis→Desa Hancur, selalu ada jalan pulih (lambat), New Game kapan saja, Buku Kenangan tetap. **Kepala Hansip** diganti saat rapat/darurat; stat & trait → aura ke junior; **sifat tersembunyi** (Kejujuran, Serakah, Loyal, Pendendam…) → bisa korupsi, tanda tersirat, Kades bisa audit/tanya/sidak & pecat sepihak.
**GDD v1.1**: skala maks ±300 bangunan/±1.000 KK lewat pemadatan hunian (rumah, 2 lantai, kos, rusun). Pos: **Posko Induk** (balai, gudang supply, dispatch) + **Pos Kamling** maks 1 per RT (dipasang manual, ada saran lokasi) + **Pos Sementara** (event/proyek). **Bar Maling per RT**. Overlay Peta Keamanan (titik buta merah). Daftar aset: ASSET-LIST.md.
**GDD v1.2**: Dispatch berbasis deteksi — CCTV/hansip melihat = laporan langsung & titik pasti; warga = lambat (30 mnt–2 jam) & area besar. Hanya 3 sumber (CCTV, patroli, warga); **tidak ada cari maling manual**; tanpa saksi = lolos, ketahuan pagi. Kartu laporan (timer, ETA, peluang %), sisir area, kejar + bantuan HT, dispatch otomatis per pos (Taktik), alarm palsu.
**GDD v1.3**: Pembukaan fitur per status desa (§26). CCTV: menu beli (kualitas + slider jumlah, kuota 0/8/24/50), 6 kualitas (Analog Bekas → PTZ, Solar+4G), perangkat pemantauan (tanpa monitor = rekaman pagi; DVR pos; NVR Posko; Ruang Kontrol = langsung), operator hansip **Jaga Monitor** (kapasitas kamera, capek → akurasi turun).
**GDD v1.4**: Uang 2 kantong — **Anggaran Pembangunan** (Dana Desa; CCTV, bangunan, jalan, beli/upgrade kendaraan, upgrade hansip) & **Kas Operasional** (iuran, retribusi, BUMDes; gaji, supply, listrik, perawatan). Kendaraan: onthel/bebek/trail/mobil siaga, level Lv1–3, bisa mogok/dicuri. Jalan: **tanah/berlumpur → batu** saja. **Genset** (§28): kecil/sedang/besar+ATS/panel surya, titik daya + urutan prioritas, solar diisi hansip, bisa dicuri & disewakan untuk hajatan.
**GDD v1.5**: semua plafon (hansip, pos, lampu, CCTV 0/0/8/16/24/50, kendaraan, genset, slot ruangan/Perdes, usaha, healing) mengikuti **level Balai Desa Lv1–6** — tabel GDD §26. Naik level balai butuh syarat Status Desa.
**GDD v1.6**: **Maling Buronan** (§29) — 1 buronan aktif, petunjuk 0/10 dari tangkapan anak buah/CCTV/warga, 10/10 = penyergapan; gagal = kabur & balas dendam. Analisis UI referensi Roblox di REFERENSI-UI.md.
Prototipe di `scripts/` masih versi lama (pemain = hansip); akan jadi mode "blusukan".

## Rancangan (lihat GDD.md)
Komedi santai · cerita + endless · PC + web pixel art. Siklus siang (balai desa) ↔ malam (ronda).
Sistem kunci: kelelahan → stres → kinerja → protes → mogok; Kepercayaan Warga = nyawa; Kas Desa; upgrade balai desa & pos ronda; event (banjir selokan, musyawarah, dll). Pertanyaan terbuka ada di GDD §13.
Detail ekonomi, perlengkapan (6 slot, T1–T4), level pos ronda (Lv1–5) & balai desa (Lv1–5), ruangan, fasilitas, dan item penunjang Warung Bu Siti ada di **DESAIN-DETAIL.md** (pertanyaan terbuka di §9). Tidak ada pembelian uang asli.

## Rencana teknis lama (sebelum GDD)
1. Pecah jadi scene: `player.tscn`, `maling.tscn`, `rumah.tscn`, `hud.tscn` + autoload `GameState`.
2. AI maling lebih pintar (NavigationAgent2D, sembunyi di gelap, berpencar).
3. Game feel: screen shake kentongan, efek tangkap, akselerasi gerak.
4. Peta pakai TileMapLayer + sprite.
5. Suara: jangkrik, kentongan, anjing menggonggong.
6. Menu, pause, high score (save).
7. Export ke Windows/web, rilis di itch.io.

## Cara verifikasi
```bash
godot --headless --path . --import
godot --headless --path . --quit-after 600 > run.log 2>&1
grep -nE "SCRIPT ERROR|^ERROR:" run.log   # kosong = lulus
```
Exit code 0 dari Godot tidak menjamin tidak ada error, jadi selalu cek log-nya.

## Skill terpasang (akun)
caveman, godot-gdscript, godot-nodes-scenes, systematic-debugging, verification-before-completion.

## Log sesi
- **27 Nov 2026**: prototipe dibuat; skill GitHub diaudit & dipasang; catatan ini dibuat; GDD v0.1 dirancang.
