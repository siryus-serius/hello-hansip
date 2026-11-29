# Catatan Proyek: Hello Hansip

> Baca file ini dulu di setiap sesi baru. Update di akhir sesi kalau ada perubahan penting.
> Terakhir diperbarui: 27 Nov 2026

## Ringkasan
Game top-down 2D. Pak Hansip ronda malam 22:00–05:00 menjaga kampung dari maling.
Engine: **Godot 4.7** (diuji di 4.7.2) (GDScript, renderer GL Compatibility). Lokasi: `D:\claude\projek hansip`.

## Status saat ini
**Mode Kades (scene utama `scenes/desa.tscn`)** — tahap 1 MVP: peta 2400x1600. Jalan = kurva Line2D (jalan desa + 5 gang, titik di const `JALAN`), rumah ditempatkan otomatis berjajar rapat di pinggir jalan + baris kedua, tiap rumah punya pekarangan berpagar kayu/semak dengan gerbang ke jalan; pohon makin rapat ke pinggir; empang bentuk bebas (shader air) + pemancingan (dermaga, saung, pemancing warga & hansip bertopi hijau, `pemancing.gd`); warga berjalan di jalan (`warga.gd`, Tiny Neighbours, 34 siang / 4 malam); lampu & siang/malam; kamera (WASD/seret klik kanan/scroll zoom 1–4). Semua angka di const atas `desa.gd`.
HUD `scenes/ui/hud.tscn` (bisa diedit di editor): kartu desa, Bar Maling + peluang, jam/tanggal + Jeda/1x/2x/4x (Spasi = jeda), uang 2 kantong + kepercayaan, nav bawah 1–9 (tombol/angka; 2 Hansip & 5 Keuangan sudah jalan), feed kejadian kiri.
Panel: `scenes/ui/panel.tscn` + `scripts/ui/panel_dasar.gd` (PanelDasar) → `panel_hansip.gd`, `panel_keuangan.gd`, `laporan_pagi.gd` (jeda otomatis 05:00, tombol Mulai Hari).
**Sistem hansip** (`scripts/data/hansip.gd`, class Hansip): tugas Jaga Pos/Keliling/Ketuk Tiang/Libur (efek Bar & lelah GDD §4.1), kelelahan (capek/ngantuk/ketiduran/tumbang), stres (tertekan/ngedumel/protes/mogok), kopi (efek ½, ¼), gorengan, combo ngopi di pos, catur (siang), tidur 05:00 (ronda = ½ pemulihan), kerja 4 hari beruntun = stres.
Autoload `GameState`: waktu GDD §24, tiap jam malam efek tugas, tiap 30 menit cek maling (peluang Bar) → tertangkap patroli (deteksi per tugas, sementara sebelum dispatch) atau kecurian; keuangan 05:00 (iuran, gaji, listrik, perawatan, gaji telat, kas minus 3 hari, Dana Desa tiap awal bulan), beli supply.
Uji cepat simulasi: `godot --headless --path . -s res://tools/uji_simulasi.gd` (5 hari, cetak laporan).
**Balancing (disetel dari GDD)**: Ketuk Tiang −5/jam & lelah +6 (GDD −8/+3 terlalu kuat), Bar naik +8/jam (GDD 6), tidur setelah ronda 60%.
**Dispatch** (GDD §4.3–4.7): maling datang ke rumah (`GameState.lokasi_rumah`, diisi peta) → ketahuan patroli (kartu, lokasi pasti) / laporan warga (tunda 30–120 mnt, area perkiraan, peluang lapor naik dgn kepercayaan) / tidak ketahuan (kecurian ketahuan pagi). Alarm palsu 6%/30 mnt. Panel Dispatch (nav 1): centang hansip, ETA, peluang tim, kirim/abaikan; hansip berjalan di peta (`warga.gd` mode dikendalikan), sisir area 15 mnt kalau perkiraan. Di 1x laporan menjeda game & membuka Dispatch; 2x/4x hanya feed (prank). Penanda laporan di CanvasLayer terpisah (tetap terang malam). Data: `scripts/data/laporan.gd`.
Peta jalan sekarang **grid lurus kotak-kotak** (const `JALAN`, 9 ruas) + tambal simpang otomatis. Uji: `--laporan` memunculkan 1 laporan, `--padam` memicu mati listrik.
**RT** (`scripts/data/rt.gd`, GDD §25): 2 RT (barat/timur, `RT_WILAYAH`), Bar Maling per RT (laju = dasar × kepadatan rumah × redaman lampu + penalti tanpa pos), maling dicek per RT, patroli hanya RT-nya; hansip punya RT (pilih di panel Hansip); Jaga Pos dibatasi kapasitas pos. HUD menampilkan RT terawan + rata-rata (tooltip semua RT).
**Bangun** (nav 4, `panel_bangun.gd`, GDD §26): upgrade Balai Lv1–6 (tabel plafon di const GameState, syarat anggaran + status desa; Lv3+ butuh Berkembang = ±250 KK → menunggu warga pindahan), bangun Pos Kamling RT 02 (lahan disisihkan `POS_CADANGAN` di peta), upgrade level pos (kapasitas & efek Jaga Pos), pasang lampu jalan (ditempatkan otomatis di RT).
**Rekrut** (panel Hansip): 3 calon, ganti tiap 3 hari / pasang pengumuman Rp5.000, rekrut Rp20.000, maks dari level balai.
**Mati listrik** (GDD §4.2): dijadwalkan 17:00 (15%, maks 1×/7 hari, kadang ada pengumuman), 1–3 jam; semua Bar RT 100 terkunci, lampu mati, peta lebih gelap; kartu "Pasang Teplok" per RT di Dispatch (1 minyak tanah, beli di Keuangan) → RT terbuka, lampu redup menyala. Genset menyusul (butuh Balai Lv3).
Balancing terbaru: bobot maling/RT 0.35, kecurian −1,5 kepercayaan & stres hanya hansip RT itu.
**Fitur s/d Balai Lv4** (revisi 4, `BALAI_LEVEL_MAKS = 4`; Lv5–6 menyusul):
- Pertumbuhan: Indeks Keamanan (rata-rata 7 hari) & Kemakmuran; pengajuan warga pindahan (terima/tolak) → KK naik → status desa (pencapaian, tidak turun): Berkembang 250 KK & percaya 50; Maju 600 KK & 3 usaha. RT dibagi ulang 2 → 4 → 6 (`RT_PARTISI`), lahan pos disisihkan (`POS_KANDIDAT`).
- Usaha warga (panel Warga, nav 7): 10 jenis kecil/menengah/besar, syarat indeks + level balai, retribusi, efek khusus, kepuasan → bisa tutup. Label nama usaha di peta.
- CCTV (Lv3 Analog Bekas/Analog, Lv4 IP HD) dipasang di titik buta RT; DVR per pos (Lv3) / NVR Posko (Lv4); tugas baru **Jaga Monitor**; tanpa operator = hanya rekaman (laporan pagi). Laporan sumber CCTV = lokasi pasti setelah jeda perangkat.
- Kendaraan (panel Kendaraan, nav 3): Onthel (Lv1), Motor Bebek (Lv3), Motor Trail (Lv4); dipakai otomatis saat dispatch; hansip melaju **lewat jalan** (graf AStar2D dari ruas jalan, `_rute` di desa.gd); **warga menepi** saat kendaraan lewat (`warga.gd: menepi()`).
- Genset Kecil (Lv3), Sedang & Panel Surya (Lv4): saat padam, daya dibagi ke RT (pos 2 + ½ lampu + CCTV); genset manual dinyalakan hansip (kartu Dispatch), surya otomatis. Lampu surya (Lv4) tetap menyala saat padam.
- Healing per level (catur, pijat Lv2, mancing & voli Lv3, nonton bola Lv4); pangkat Senior (Lv3, 5 keberhasilan, +10% efektivitas).
- Kepercayaan: ketuk tiang +0,15/jam, malam tanpa kecurian +2, simpati harian +0,5 ke arah 50. Pindah dana Kas Operasional → Anggaran Pembangunan (panel Keuangan).
- Uji: `tools/uji_pertumbuhan.gd` (bot sampai Lv4: tercapai hari ke-21), `--uji-lv4 [--ikuti]` untuk screenshot.
**Notifikasi & percepatan dispatch** (revisi 5):
- Kartu notifikasi laporan di kanan layar (`scripts/ui/notifikasi.gd`): tombol **Dispatch** satu klik (hansip saran + ETA), Buka, Tutup; kartu berubah "Dikirim" lalu hilang. Di 1x game dijeda (lanjut otomatis setelah Dispatch); di 2x/4x kartu hanya tampil 30 menit game (prank).
- Maling beraksi lebih lama: 120–180 menit game.
- Waktu tanggap hansip sebelum berangkat (`tunda_berangkat`), masuk ke ETA.
- Peralatan Dispatch (panel Dispatch, `UPGRADE_DISPATCH`): Radio HT Lv1–3 (tanggap 8→4→2→1 mnt), Peta Desa Lv1–2 (area perkiraan & sisir lebih kecil), Kentongan Elektrik (peluang +10%), Telepon Kabel Aduan Warga (Balai Lv3: laporan warga 2× cepat, warga lebih sering lapor, membuka **Auto Dispatch**).
Prototipe lama (pemain = hansip) tetap di `scenes/main.tscn` → nanti mode blusukan.
Screenshot uji: `godot --path . -- --jam=23 --screenshot=C:/.../x.png` (contoh di `_sumber/screenshot/`).
Aset: lihat `assets/INDEX.md`.
**Audio** (autoload `Audio`, `autoload/audio.gd`): `Audio.putar_musik("gameplay"|"menu"|"game_over")`, `Audio.putar_sfx(nama)`, bus Musik & SFX (`set_volume`). Tombol otomatis bunyi hover/klik (matikan: `set_meta("tanpa_suara", true)`). Suara dispatch lewat sinyal `laporan_baru/laporan_dikirim/laporan_ditutup`; laporan diam di 2x/4x (prank). Mode headless tidak memutar suara.
**Misi Balai Desa** (tab 6 Misi, `panel_misi.gd` turunan `panel_dispatch.gd`): data di `Laporan.MISI` (selokan, maling, gaduh, atap [langka], makan [ultra langka], kebakaran [langka, 07–23]). Misi = `Laporan` dengan `tugas="misi"`, disimpan di `GameState.misi_aktif` (terpisah dari dispatch), memakai rute/ETA/kendaraan dispatch; waktu kerja dibagi jumlah hansip. Muncul `PELUANG_MISI` per 30 mnt (maks `MISI_MAKS`), notif = suara + kartu "Misi dari Balai Desa" (tombol Lihat, tidak menjeda). Penanda peta kuning. Gagal/kedaluwarsa → kepercayaan turun + **massa protes** (`GameState.massa_protes`, "massa" per misi) berkumpul di depan balai (warga datang satu per satu, emote marah), −0,05 kepercayaan/orang/jam, reda 0,5/jam, misi berhasil memulangkan 1. Uji: `tools/uji_misi.gd`, argumen `--misi=kunci`, `--massa=N`, `--tunggu=N` (frame sebelum screenshot).
**Seed peta**: `GameState.biji_dunia` acak tiap start (`--seed=N` untuk mengunci; terlihat di tooltip nama desa & log). Rumah, pohon, pagar, lampu, bentuk empang ikut seed; jalan grid, balai, pos & RT tetap.
**UI**: font Bitcount Single (`gui/theme/custom_font`). Panel 1000×480 (y 160–640), label panel autowrap, ScrollContainer tidak melebar (`horizontal_scroll_mode=3`), feed kejadian membungkus.
**Alur pembuka** (main scene = `scenes/splash.tscn`): splash logo Terra Interactive (fade, klik = lewati) → `scenes/menu_utama.tscn` (`scripts/menu/menu_utama.gd`: langit senja, bintang, bulan, awan, desa bergulir, kunang-kunang, maling dikejar hansip, logo memantul, tombol Main Baru/Pengaturan/Kredit/Keluar, musik menu) → desa. Jam GameState dijeda di splash/menu (`set_kecepatan(0)`), Main Baru menyetel 1. **Argumen dev**: tanpa argumen = alur normal; `--menu` = langsung menu (+`--kredit`); argumen lain apa pun (`--jam=`, `--misi=`, `--screenshot=`…) = langsung ke desa seperti dulu.
**Tutorial** (`scripts/ui/tutorial.gd`, CanvasLayer 10): 7 langkah oleh Mas Joko, sorot elemen HUD, game dijeda; muncul hanya saat Main Baru kalau `Simpanan` "tutorial_selesai" belum true (bisa diaktifkan lagi di Pengaturan menu; paksa: `--tutorial`). **Simpanan** (`scripts/data/simpanan.gd`): ConfigFile `user://pengaturan.cfg` (volume musik/sfx, tutorial).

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
- **29 Nov 2026**: aset dirapikan ke `assets/` (dikecilkan ke skala asli, latar hijau UI dihapus), asli di `_sumber/` (.gdignore). Tambah tileset pixeljad + shader air. Mode Kades tahap 1 dibuat (peta, waktu, HUD). Revisi 1: peta organik (jalan kurva, rumah rapat berpagar), empang + pemancingan, warga berjalan. Screenshot uji: argumen `--jam= --zoom= --kamera=x,y --panel=N --screenshot=`. Revisi 2: sistem hansip + manajemen sumber daya (panel Hansip, Keuangan, Laporan Pagi), hansip tampil di peta saat malam. Keputusan: seragam digambar manual tim; jalan & bangunan tumbuh otomatis dari warga pindahan → dikerjakan nanti. Revisi 3: dispatch, jalan grid, RT, bangun/upgrade, rekrut, mati listrik.
- **29 Nov 2026 (audio)**: autoload `Audio` + musik gameplay + SFX UI & dispatch; file di `assets/audio/`. Catatan: di PC ini Godot ada di `C:/Program Files (x86)/Steam/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe` (path di CLAUDE.md tidak ada); `--import` versi Steam segfault saat keluar tapi import tetap selesai.
- **29 Nov 2026 (misi)**: misi Balai Desa (6 jenis) + tab Misi + notif; massa protes di depan balai; seed peta acak; font Bitcount Single & UI dirapikan (tidak ada teks keluar kotak).
- **29 Nov 2026 (menu)**: splash Terra Interactive, menu utama beranimasi + Pengaturan (volume, tutorial) + Kredit bergulir (tim & aset), tutorial sekali saat Main Baru. Main scene → splash.
- **29 Nov 2026 (simpan & bahasa)**: kentongan tiang listrik (`GameState.ketuk_tiang`, jam 00 = 12×, 01–04 = jamnya, hanya kalau ada hansip Ketuk Tiang yang bangun); nama desa diisi saat Main Baru (popup + tombol Acak); **simpan/muat** (`Simpanan.simpan_game/muat_game`, slot 0 = otomatis tiap 05:00, slot 1–3 manual dari panel 9 Pengaturan; menu utama "Muat Game"; `GameState.ke_simpanan()` / `muat_dari_slot()` / `terapkan_muatan()` — peta dibangun ulang dari seed, pos & lampu buatan pemain dipasang ulang; laporan/misi aktif tidak disimpan; uji `tools/uji_simpan.gd` LULUS); panel 9 Pengaturan dalam game (simpan, volume, kembali ke menu); bug lama panel Hansip (sinyal tersambung ganda) diperbaiki.
  **Bahasa Inggris (SEBAGIAN)**: infrastruktur jadi — teks Indonesia = kunci, terjemahan di `assets/lang/{inti,panel,menu}.csv` (`keys,en`, `\n` ditulis literal karena unescape_keys=true), `locale/fallback="id"`, pilihan bahasa di Pengaturan menu utama (reload menu), argumen uji `--bahasa=en`, glosarium `assets/lang/GLOSARIUM.md`. Penerjemahan dikerjakan 3 agent paralel tapi terhenti karena batas pemakaian: menu.csv ±72 baris (menu, HUD, tutorial, pengaturan) — agent menu terhenti sebelum selesai; **panel.csv selesai** (152 baris, semua panel 1–8); game_state/data baru sebagian dibungkus tr() **tanpa** baris CSV (pesan feed, nama data, syarat upgrade, laporan pagi masih Indonesia). Game tetap jalan tanpa error.
  **Antrian berikutnya**: (1) selesaikan terjemahan inti.csv & panel.csv; (2) peta meluas per level Balai (area terkunci berkabut, rumah/lampu di area terkunci belum didaftarkan, simpan lampu beli dengan flag); (3) navigasi 1–9 pakai ikon + badge jumlah, isi panel lebih visual (kurangi tulisan); (4) pengaturan lebih lengkap (layar penuh, VSync, batas FPS, tampil FPS, skala UI, volume master, bisu saat jendela tidak aktif, kecepatan kamera, geser tepi, auto-jeda laporan, notif misi) — bentuk tab; (5) kecepatan 2x/4x terasa kurang — cek & perkuat.
- **30 Nov 2026 (lanjutan)**: terjemahan Inggris lengkap (`assets/lang/{inti,panel,menu,ui2}.csv`, ±490 baris). **Peta meluas per level Balai** (`GameState.WILAYAH_TERBUKA`, sinyal `wilayah_meluas`; desa.gd: rumah/lampu di luar area disimpan di `_rumah_terkunci/_lampu_terkunci`, kabut 4 kotak + garis emas + "Terbuka di Balai LvX", animasi menyusut; pos & lampu baru hanya di area terbuka; lampu beli ditandai `"beli"` untuk simpanan). **Navigasi bergambar** (`scripts/ui/tombol_nav.gd`: ikon, badge pintasan, badge jumlah merah — Dispatch/Laporan/Misi/Hansip bermasalah/Warga). **Laporan warga → tab 8 Laporan** (`panel_laporan.gd`; Dispatch = patroli/CCTV/teplok; auto-buka tab yang sesuai). **Kecepatan 1x/3x/8x** + efek garis angin & label ">> 8x". **Pengaturan bertab** (`Pengaturan` + `FormPengaturan`: layar penuh, VSync, batas FPS, tampil FPS, ukuran UI, guncang layar, volume utama/musik/SFX, bisu saat tidak aktif, kecepatan kamera, geser tepi, auto-jeda laporan, notif misi, tutorial, bahasa [menu saja]); guncangan layar saat kebakaran/laporan gagal. **Ekonomi**: Dana Desa × evaluasi bulanan (nilai A–E dari keamanan/kepercayaan/kemakmuran − kecurian), BUMDes 3 level (pasif ke kas), Galang Dana (iuran sukarela, proposal Kabupaten, pinjaman bank); panel Keuangan visual. **Kondisi kalah**: kepercayaan 0 → `GameState.kalah()` → `layar_kalah.gd` (GAME OVER, statistik, muat otomatis / menu). **Cheat** (`konsol_cheat.gd`, tombol ` atau F1): uang/kas/anggaran/percaya ±, balai, kalah, misi, massa, jam. Uji baru: `tools/uji_fitur.gd`.
  Catatan: jangan simpan Callable yang menunjuk scene di `static var` (bikin segfault saat keluar).
- **29 Nov 2026 (revisi 5–6, digabung ke beta 0.1.2)**:
  - **Notifikasi & dispatch cepat**: kartu notifikasi laporan di kanan layar (`scripts/ui/notifikasi.gd`) dengan tombol Dispatch satu klik; maling beraksi 120–180 mnt; waktu tanggap hansip; Peralatan Dispatch di panel Dispatch (Radio HT, Peta Desa, Kentongan Elektrik, Telepon Kabel → **Auto Dispatch**, Balai Lv3).
  - **Kepala Hansip** (GDD §14.5–14.6): `GameState.kepala` (awal Pak Darto). Stat kepala (Kepemimpinan/Taktik/Pelatihan/Ketahanan/Wibawa 1–10), trait (9 jenis), kejujuran & sifat rahasia (tersembunyi). Aura ke junior; Taktik menentukan ketepatan Auto Dispatch; ganti kepala (biaya + stres +10, jeda 30 hari). Hansip mengakses GameState lewat `Hansip._gs()` (agar alat uji `-s` tetap terkompilasi).
  - **Korupsi**: supply/perawatan/honor/pungli + tanda tersirat di laporan pagi; Audit kas, Tanya junior, Sidak malam, Pecat (akibat beda kalau korup/jujur/Pendendam).
  - **Evaluasi bulanan**: memakai nilai A–E milik tim (`nilai_evaluasi`); saat evaluasi BPD bisa membongkar korupsi yang dibiarkan (`_bpd_periksa_korupsi`: kepercayaan −, Dana Desa ×0.5).
  - **Maling di peta** (`scripts/desa/sosok_maling.gd`, dengar `laporan_ditutup`): mencuri di pekarangan, tertangkap, atau kabur lewat jalan.
  - **Simpan**: memakai sistem slot tim (`Simpanan`); data Kepala (indeks `kepala`), korupsi, upgrade dispatch, auto dispatch, ikut `KUNCI_SIMPAN`. Sistem simpan & menu buatan revisi 6 dibuang (diganti versi tim). `GameState.autosave_aktif = false` untuk alat uji.
  - Screenshot perlu path scene: `godot --path . res://scenes/desa.tscn -- --jam=23 --screenshot=...`.
- **29 Nov 2026 (revisi 7)**:
  - **Hansip vs warga**: sosok hansip ber-outline hijau (`assets/shader/outline.gdshader`), kuning saat di-hover/profil terbuka; kursor tangan. Siang hari hansip (yang tidak tumbang/mogok) bersantai di dekat pos RT-nya. **Klik hansip** → kartu profil (`scripts/ui/profil_hansip.gd`, di HUD kiri bawah): potret, pangkat, Kepala, kegiatan, lelah/stres, kendaraan, stat & trait kepala, tombol Kopi/Gorengan/Healing. Uji: `--profil`.
  - **Kendaraan**: tiap unit punya pemegang (Umum / hansip tertentu; satu hansip maks satu unit; unit pribadi hanya dipakai pemegangnya), batas per jenis `KENDARAAN_MAKS_JENIS` (Onthel 6, Bebek 4, Trail 3) + batas total per level balai, jual unit (50% kembali). `GameState.kendaraan_untuk(h)`.
  - **Bonus dispatch**: hadiah dasar per jenis maling (`HADIAH_MALING`) / kas misi, + Tepat Waktu (sisa waktu ≥ 50%) × Beruntun (+10%/keberhasilan, maks +50%, reset kalau gagal). Teks "+Rp" melayang di peta; total di laporan pagi. `GameState._beri_bonus()`, `beruntun` ikut disimpan.
  - **Healing**: tombol tidak lagi diam-diam mati; malam boleh untuk hansip Libur, atau catur sambil Jaga Pos (GDD §6.2); alasan penolakan muncul di feed (`alasan_tak_bisa_healing`).
- **29 Nov 2026 (merge main "gatau")**: digabung dengan pekerjaan tim 30 Nov. Mode Santai pindah ke `Pengaturan` (`mode_santai`, tab Gameplay). Perk tim (`pengali`/`efek`) dikalikan ke upgrade dispatch kita (radius Peta Desa, waktu sisir, kentongan). Bonus misi = kas misi × perk lewat `_beri_bonus`. Kartu notifikasi "Buka": laporan warga → tab Laporan, lainnya → Dispatch.

**Belum dikerjakan (GDD)**: Balai Lv5–6 (Ruang Kontrol, PTZ/Solar CCTV, mobil siaga, genset besar ATS), kontrak keamanan usaha, solar genset & isi ulang, level kendaraan Lv2–3, jalan batu & musim hujan, bangunan/jalan tumbuh otomatis di peta, misi cerita/harian (misi Balai Desa sudah), event desa, Perdes, Rapat Evaluasi Tahunan (Camat), Maling Buronan, suara lingkungan (jangkrik, anjing).
