# Hello Hansip — Game Design Document v1.6 (draf)

> v1.6: **Maling Buronan** (§29): bos maling dilacak lewat petunjuk 0/10 → penyergapan; 7 buronan sesuai status desa.

> v1.5: **semua batas maksimal mengikuti level Balai Desa** (tabel §26).
> v1.4: **Genset** (§28): 4 jenis, titik daya, prioritas daya, solar & isi ulang, bisa dicuri/disewakan. Uang dibagi **Anggaran Pembangunan** (Dana Desa → CCTV, bangunan, jalan, kendaraan, upgrade hansip) & **Kas Operasional** (iuran/usaha → gaji, supply, listrik, perawatan); kendaraan beli + level Lv1–3; jalan hanya **tanah/berlumpur → batu**.

> v1.3: **tahap pembukaan fitur** per status desa (§26); **CCTV** beli dengan jumlah (kuota 8/24/50), 6 kualitas kamera (jangkauan, akurasi, malam), **perangkat pemantauan** (DVR, NVR, Ruang Kontrol) menentukan kecepatan, tugas **Jaga Monitor** (§27).

> v1.2: **deteksi & dispatch** (§4.3–4.8): sumber laporan hanya CCTV (langsung, titik pasti), patroli hansip (langsung), dan warga (lambat, area perkiraan); tidak ada cari manual; kartu laporan, sisir area, kejar, dispatch otomatis per pos, alarm palsu.

> v1.1: skala ±300 bangunan / ±1.000 KK lewat **pemadatan hunian** (rumah → 2 lantai → kos → rusun); **sistem pos & wilayah** (Posko Induk, Pos Kamling per RT, Pos Sementara), Bar Maling per RT, penempatan manual + saran lokasi, overlay Peta Keamanan.

> v1.0: **Pilkades dihapus** → Rapat Evaluasi bulanan & tahunan. **Tidak ada game over** → spiral Desa Krisis/Hancur dengan jalan pulih + New Game kapan saja. Kepala Hansip punya **sifat tersembunyi** & bisa **korupsi**; Kades menyelidiki dan bisa memecat sepihak.

> v0.7: waktu & kalender (1 hari ±7–8 menit, 1 bulan = 10 hari), kecepatan 1x/2x/4x, **prank notifikasi**: di atas 1x hanya ikon yang makin singkat; syarat usaha (Indeks Kemakmuran & Keamanan); kontrak jasa keamanan usaha.

> v0.6: kapasitas hansip dari level balai & pos, pertumbuhan desa (terima/tolak warga pindahan), skala realistis s/d ±1.200 KK, jalan tumbuh otomatis, jaga material bangunan, lampu jalan & CCTV, usaha warga, event desa (nikahan, pasar malam, dll).

> v0.5: **Endless tycoon** (campaign & struktur Balatro dihapus; Pilkades tiap 8 tahun jadi ujian berkala), ekonomi **Kas Desa** + BUMDes + perawatan, status desa Tertinggal→Mandiri, mati listrik = Bar Maling penuh.

> v0.4: struktur ronde **ala Balatro** (8 ronde × Malam Biasa/Ramai/Genting, Pasar Desa, Kebijakan Desa = joker, skip = liburkan hansip). Endless terbuka setelah campaign tamat.

> v0.3: Anggaran Desa (dibagi per pos anggaran), 2 mode (Campaign per ronde sampai masa jabatan habis + Endless), Bar Maling & tugas hansip (ketuk tiang listrik, ronda keliling).

> v0.2: **pemain sekarang Kepala Desa**. Terinspirasi dari game Roblox *Run a Police Station* (dispatch, rekrut/latih, tingkat markas, divisi).
> Tanda ❓ = belum diputuskan. Detail angka ada di DESAIN-DETAIL.md (bagian lama masih perlu disesuaikan, lihat catatan di sana).
> Nuansa: komedi santai · Struktur: cerita + endless · Platform: PC + web (itch.io) · Visual: pixel art.

## 1. Konsep
Kamu adalah **Pak/Bu Kades** baru di kampung yang sering kemalingan. Bangun siskamling dari nol: rekrut hansip, kirim mereka menangani laporan warga, upgrade balai desa, pos ronda, dan rumah.
Yang paling penting: **jaga anak buahmu tetap segar dan tidak stres**, supaya mereka tidak protes lalu mogok.

Kalimat jualan: *"Kampungmu, hansipmu, kopimu."*

## 2. Siklus inti
```
PAGI   Laporan: kepercayaan warga, iuran masuk, siapa yang capek/stres
SIANG  Manajemen di Balai Desa:
       - jadwal ronda & libur        - belanja supply (kopi, gorengan)
       - upgrade bangunan            - kegiatan healing (catur, mancing)
       - misi & musyawarah           - rekrut & latih hansip
MALAM  Ronda:
       - Beri tugas hansip: jaga pos / ronda keliling / ketuk tiang listrik
       - Pantau BAR MALING (§4.2) — jangan sampai penuh
       - Papan Dispatch: laporan warga masuk → kirim hansip
       - Opsional: Kades "blusukan" sendiri (kejar maling langsung, mode aksi)
       → kembali ke PAGI
```

## 3. Peran pemain: Kepala Desa
- **Kustomisasi** di awal game: nama, gender, wajah, rambut, kumis/jilbab, baju (batik, koko, kemeja dinas), aksesori (peci, kacamata). Pakaian baru bisa dibuka dari misi/level.
- **Malam hari**, Kades punya dua cara bermain:
  1. **Komando** (utama): lihat peta kampung, laporan masuk satu per satu, pilih hansip yang dikirim.
  2. **Blusukan** (opsional): Kades jalan sendiri (prototipe sekarang), bisa menangkap maling dan menyemangati hansip di pos (stres −5). Kades punya **Tenaga** sendiri; kalau habis, kembali ke mode komando.

## 4. Sistem Dispatch (inti malam)
- Laporan muncul di peta dengan ikon dan timer: 🦹 maling, 🌊 selokan meluap, 🐐 kambing lepas, 🐍 ular, 🔊 ribut tetangga, dll.
- Pemain memilih 1–3 hansip untuk dikirim. Hansip berjalan ke lokasi (waktu tempuh tergantung jarak dan **kendaraan**).
- **Peluang berhasil** = skill hansip + bonus perlengkapan + bonus kendaraan − penalti kelelahan − penalti stres.
- Berhasil → kas, kepercayaan, XP hansip. Gagal / timer habis → kepercayaan turun, stres hansip yang dikirim naik.
- Hansip yang tidak dikirim menjalankan tugas rutinnya (§4.1).

### 4.1 Tugas hansip
Setiap hansip yang ronda diberi satu tugas (bisa diganti kapan saja di malam itu):
| Tugas | Efek ke Bar Maling | Kelelahan | Catatan |
|---|---|---|---|
| 🏠 **Jaga Pos** | −1/jam (pasif) | +6/jam | Bisa ngopi & main catur di pos; siap dikirim dispatch paling cepat |
| 🚶 **Ronda Keliling** | −4/jam | +12/jam | Rute keliling kampung; bisa memergoki maling langsung |
| 🔔 **Ketuk Tiang Listrik** | **−8 per ketukan** | +3 per tiang | Hansip berjalan ke tiang-tiang listrik dan memukulnya ("teng… teng…") sesuai jam. Warga merasa aman: kepercayaan +1 per putaran penuh. Satu tiang hanya efektif sekali per jam |
| 📋 **Tangani Laporan** | – | +5 per tugas (+10 kalau kejar) | Otomatis saat dikirim dispatch, lalu kembali ke tugas sebelumnya |

### 4.2 Bar Maling (Kerawanan)
Bar 0–100 yang menunjukkan seberapa "mengundang" kampung bagi maling malam ini.
- **Naik**: +6/jam dasar, lebih cepat kalau ada hajatan (+30%), banyak hansip tumbang/mogok, kepercayaan warga rendah, atau gerbang/lampu warga belum di-upgrade.
- **Turun**: hanya lewat tugas hansip (§4.1): ketuk tiang listrik, ronda keliling, jaga pos.
- **Peluang maling datang** dicek setiap 30 menit (jam game): `5% + 0,9 × Bar` → bar 0 = 5%, bar 50 = 50%, **bar penuh (100) = 95%**.
- Bar ≥ 80: peringatan merah dan suara anjing menggonggong. Bar 100 juga memicu **maling jenis lebih berat** (motor/komplotan) kalau babaknya sudah membuka jenis itu.
- Bar mulai tiap malam dari nilai sisa malam sebelumnya × 0,5 (kampung yang rawan tetap rawan).
- ⚡ **MATI LISTRIK → Bar Maling langsung penuh (100) dan terkunci** selama listrik padam (peluang maling 95%). Tugas hansip tidak bisa menurunkannya sampai salah satu terjadi:
  1. **Genset/panel surya** menyalakan pos & lampu RT itu (§28) → bar RT itu terbuka kembali;
  2. **Lampu teplok** dipasang hansip di setiap zona (tugas baru: "Pasang Teplok", butuh supply minyak) → bar terbuka setelah semua zona terang;
  3. PLN memulihkan listrik (1–3 jam game).
  Kadang ada **pengumuman pemadaman bergilir** sore hari, jadi pemain sempat bersiap. Frekuensi maks 1× per minggu game ❓.
- Opsional ❓: bar dipecah per **zona** (utara/selatan/pasar), supaya pembagian tugas hansip lebih strategis.

### 4.3 Deteksi: dari mana laporan datang
Maling **tidak otomatis ketahuan**. Hanya ada **3 sumber laporan**:
| Sumber | Kecepatan | Lokasi | Info |
|---|---|---|---|
| 📹 **CCTV** (maling masuk zona pantauan) | Langsung s/d pagi hari, **tergantung kualitas kamera & perangkat pemantauan** (§27) | **Titik pasti**, terus terlacak selama di zona | Jenis maling + jumlah |
| 🚶 **Patroli** (hansip yang sedang keliling/ketuk tiang/jaga melihat maling dalam jangkauan pandang & cahaya) | Langsung | Titik pasti | Jenis maling |
| 📞 **Laporan warga** | **Lambat**: 30 menit – 2 jam game (lebih cepat kalau kepercayaan tinggi, ada konter pulsa, atau Perdes "Grup WA Warga") | **Area perkiraan** (lingkaran besar) | Kadang salah (alarm palsu) |

- Pemain **tidak bisa mencari maling sendiri** di peta. Satu-satunya cara mempercepat deteksi: pasang CCTV, perbanyak/atur rute patroli, dan naikkan kepercayaan warga.
- Maling yang tidak terlihat CCTV, tidak berpapasan dengan patroli, dan tidak dilaporkan warga → **lolos tanpa laporan**; baru ketahuan di **laporan pagi**.

### 4.4 Kartu laporan (papan dispatch)
Setiap laporan tampil sebagai kartu:
```
[🦹 Maling Jemuran]  RT 03  📍pasti / ◯ perkiraan
⏳ 12:30 sebelum kabur        Sumber: CCTV
Saran: Mas Joko (Pos RT03, 2 menit, segar)   Peluang berhasil: 72%
[Kirim Saran] [Pilih Hansip] [Abaikan]
```
- **Timer**: sisa waktu sebelum maling selesai mencuri/kabur.
- **Peluang berhasil** = skill + perlengkapan + kendaraan + aura Kepala Hansip − capek − stres − (lokasi perkiraan: −15%).
- **ETA** dari pos terdekat; Radio HT & jalan bagus memperpendek.
- Kirim **lebih dari 1 hansip** → peluang naik, tapi pos/rute yang ditinggal jadi kosong (Bar Maling RT itu naik).

### 4.5 Alur laporan
`Masuk → Ditugaskan → Menuju → Di lokasi → Selesai / Gagal`
- **Lokasi perkiraan**: hansip tiba lalu melakukan **"Sisir Area"** (lingkaran mengecil sampai maling ketemu atau waktu habis).
- **Kejar**: maling kabur → hansip mengejar; dengan Radio HT bisa minta **bantuan** pos lain menghadang.
- **Gagal**: maling lolos → barang hilang, kepercayaan RT itu turun. Kalau ada **rekaman CCTV**, besok bisa **lacak** (peluang barang kembali sebagian).

### 4.6 Prioritas & otomatisasi
- Laporan diurutkan otomatis: bahaya tinggi (maling motor, komplotan) → usaha berkontrak (§21.1) → lainnya.
- **Dispatch otomatis** per pos (bisa dinyalakan): Kepala Regu menangani laporan kecil sendiri; kualitas keputusan tergantung **Taktik** Kepala Hansip. Pemain fokus ke laporan besar.
- Di kecepatan **2x/4x** (prank §24.3): kartu laporan tidak muncul, hanya ikon singkat. Kalau dispatch otomatis aktif, regu tetap bergerak sendiri; kalau tidak, laporan terlewat.

### 4.7 Alarm palsu (komedi)
Sebagian laporan warga ternyata: kucing di genteng, suami pulang larut, kambing lepas, angin di jemuran. Tetap menguras tenaga hansip. Warga yang sering salah lapor → laporannya makin diabaikan (atau Kades bisa menegur dengan halus).

### 4.8 Upgrade yang memperbaiki dispatch
| Upgrade | Efek |
|---|---|
| CCTV biasa | Deteksi langsung di zona; mati saat listrik padam |
| CCTV + genset/surya | Tetap jalan saat mati listrik |
| CCTV night vision | Zona pantauan lebih lebar |
| Monitor di Posko Induk | Semua CCTV tampil di satu layar; tanpa ini CCTV hanya terpantau di pos terdekat |
| Radio HT | ETA lebih cepat, bisa minta bantuan antar-pos |
| Kentongan elektrik ❓ | Alarm satu RT langsung |

## 5. Hansip
- **Skill** 1–100, **sifat** unik (Cekatan, Penakut, Tukang Tidur, Jago Lobi Warga…), **hobi** (catur, mancing, voli, nonton bola) yang mempengaruhi healing (§6.2).
- **Kelangkaan**: Biasa, Langka, Epik (contoh: "Mbah Karto, mantan veteran", skill 60, tidak pernah takut).
- **Latihan** di Ruang Pelatihan untuk menaikkan skill. **Pangkat**: Anggota → Senior → Kepala Regu.
- **Kustomisasi hansip**: seragam, topi, warna sarung, aksesori (kosmetik dan/atau efek dari perlengkapan).

## 6. Kelelahan & Stres (sistem kunci)

### 6.1 Kelelahan (0–100): dipulihkan dengan **supply** dan **tidur**
**Naik dari:** tugas ronda (lihat tabel §4.1: jaga pos +6/jam, keliling +12/jam, ketuk tiang +3/tiang), dikirim dispatch (+5 per tugas, +10 kalau harus lari/kejar), hujan (+20%), kerja tanpa libur beberapa hari berturut-turut.

**Pemulihan cepat (supply saat ronda):**
| Supply | Efek | Catatan |
|---|---|---|
| ☕ Kopi | Kelelahan −15, laju lelah −30% selama 2 jam | Kopi ke-2 malam itu efeknya ½, ke-3 ¼. Lebih dari 3 gelas → **susah tidur**: pemulihan tidur besok −20% |
| 🍤 Gorengan | Kelelahan −10, tenaga lari +40 | Lebih dari 4 per malam → "begah": kecepatan −10% selama 1 jam |
| ☕+🍤 Ngopi di pos | Bonus combo: −30 total | Hanya kalau diminum di pos ronda (bukan saat tugas) |

Supply dibeli siang hari ke **Gudang Supply** (stok desa), lalu dibagikan ke pos ronda. Stok habis = hansip tidak bisa ngopi.

**Batas kelelahan:**
| Kelelahan | Status | Efek |
|---|---|---|
| 0–59 | Segar | Normal |
| 60–79 | Capek | Peluang berhasil −10%, jalan lebih lambat |
| 80–99 | Ngantuk berat | Peluang berhasil −25%, bisa **ketiduran di pos** (pos tidak berjaga) |
| **100** | **Tumbang** | **Otomatis pulang dan tidur.** Tidak bisa ronda sampai kelelahan < 30 (biasanya 1–2 hari) |

**Tidur di rumah (pemulihan utama):** saat libur atau tumbang, kelelahan turun per hari sesuai **level rumah hansip**:
| Rumah hansip | Pemulihan/hari |
|---|---|
| Lv1 Rumah Gubuk (kasur tikar) | −40 |
| Lv2 Rumah Papan (kasur kapuk) | −55 |
| Lv3 Rumah Tembok (kasur busa + kipas) | −70 |
| Lv4 Rumah Nyaman (kasur pegas + jendela besar) | −85 |

### 6.2 Stres (0–100): dipulihkan dengan **healing** (kegiatan santai), bukan supply
**Naik dari:** kelelahan ≥ 70 (+5/jam), tugas gagal, dimarahi warga, honor telat, 4+ hari kerja tanpa libur, rekan yang mogok (+5 ke semua).

**Kegiatan healing** (siang hari / saat libur; butuh waktu dan fasilitas):
| Kegiatan | Efek stres | Waktu | Butuh | Catatan |
|---|---|---|---|---|
| ♟️ Main catur | −15 | 2 jam | Papan catur (pos/balai) | Bisa saat jaga pos malam sepi (−3/jam) |
| 🎣 Mancing | −30 | ½ hari libur | Empang/sungai desa | Kadang dapat ikan → dijual ke warung (+kas kecil) |
| 🏐 Voli sore | −20 | 2 jam | Lapangan voli | Kelelahan +10 (trade-off) |
| 📺 Nonton bola bareng | −20 | malam libur | TV di balai | Kalau tim kesayangan kalah: −5 saja 😄 |
| 🎤 Karaoke/dangdutan | −25 semua yang ikut | event | Balai Lv3 + sound system | Warga dekat balai: kepercayaan −2 kalau terlalu malam |
| 💆 Pijat tradisional (Mbok Sum) | −20, kelelahan −10 | 1 jam | Uang | Satu-satunya yang mengurangi keduanya |

**Hobi**: kegiatan yang sesuai hobi hansip efeknya **×1,5**; kegiatan yang tidak dia suka efeknya ×0,5.

**Tingkat stres:**
| Stres | Status | Efek |
|---|---|---|
| 0–39 | Semangat | Normal, kadang +5% peluang berhasil |
| 40–69 | Tertekan | Peluang berhasil −10% |
| 70–89 | Ngedumel | −20%, kadang menolak tugas jauh |
| 90–99 | **Protes** | Datang ke balai membawa tuntutan (libur, honor naik, fasilitas). Penuhi dalam 2 hari |
| 100 / tuntutan diabaikan | **Mogok** | Tidak mau ronda 1–3 malam. Banyak yang mogok bersamaan → **mogok massal** |

### 6.3 Rokok ❓
Belum diputuskan: dimasukkan dengan efek samping, tanpa efek samping, atau tidak dimasukkan. Catatan: bisa menaikkan rating usia.

## 7. Bangunan & upgrade (fitur "Upgrade rumah dan bangunan")
| Bangunan | Level | Fungsi utama |
|---|---|---|
| **Balai Desa** (pusat) | 6 tingkat | Batas jumlah hansip, slot ruangan, membuka seksi & fitur |
| **Pos Ronda** (bisa beberapa) | 5 tingkat | Kapasitas jaga, radius aman, fasilitas (termos, dipan, papan catur, radio) |
| **Rumah Hansip** | 4 tingkat | Kualitas tidur (§6.1) |
| **Rumah Warga** | 3 tingkat (pagar, lampu teras, gembok) | Peluang dibobol turun, iuran naik |
| **Fasilitas umum** | dibangun | Empang (mancing), lapangan voli, warung kopi, gudang supply, selokan beton (banjir berkurang) |

Detail biaya & efek: DESAIN-DETAIL.md (perlu disesuaikan ke 6 tingkat balai).

## 8. Seksi desa (pengganti "divisi")
Dibuka bertahap lewat level balai desa:
- **Seksi Keamanan**: hansip, pos ronda (dari awal).
- **Seksi Kebersihan**: menangani selokan mampet & banjir, kerja bakti.
- **Seksi Kesehatan**: pos kesehatan, pijat, memulihkan hansip yang tumbang lebih cepat.
- **Seksi Pemuda (Karang Taruna)**: event voli, 17 Agustus, dangdutan (healing massal).

## 9. Ekonomi tycoon: **Kas Desa**
Uang desa dibagi **dua kantong**, dirinci di **Laporan Keuangan Bulanan**:
| Kantong | Sumber | Dipakai untuk |
|---|---|---|
| 🏗️ **Anggaran Pembangunan** | **Dana Desa** (bulanan, × nilai Rapat Evaluasi) + bonus event/hadiah | **Belanja modal**: CCTV & perangkat pemantauan, lampu jalan, bangunan & upgrade (balai, pos, rumah hansip, fasilitas), **upgrade jalan**, **beli & upgrade kendaraan**, **upgrade hansip** (pelatihan, perlengkapan, pangkat) |
| 💵 **Kas Operasional** | Iuran warga (harian), retribusi & kontrak usaha, BUMDes | **Biaya rutin**: gaji hansip, supply kopi/gorengan, listrik, perawatan bangunan/kendaraan/CCTV, healing & event |
- Kas Operasional **boleh** menyumbang ke Anggaran Pembangunan (pindah dana), tapi **tidak sebaliknya** (Dana Desa tidak boleh dipakai gaji — dicek di Rapat Evaluasi).
- Anggaran Pembangunan yang **tidak terserap** di akhir tahun mengurangi nilai Rapat Evaluasi Tahunan (dianggap tidak bekerja) ❓.
- Belanja modal menambah **biaya perawatan** rutin → beli banyak CCTV/kendaraan tanpa Kas Operasional yang kuat = boncos.

**Pemasukan**
| Sumber | Cara kerja |
|---|---|
| Iuran warga (harian) | Jumlah KK × iuran × (Kepercayaan/100) |
| Dana Desa (bulanan) | Nilai dasar × nilai **Evaluasi Bulanan** (A–E) |
| **BUMDes** (pasif, harian) | Warung kopi, empang pemancingan, parkir pasar, sewa balai untuk hajatan, dll |
| Hadiah | Bounty maling dari Polsek, lomba desa, event |

**Pengeluaran**
| Pengeluaran | Kapan |
|---|---|
| Gaji hansip | Harian (telat bayar → stres naik) |
| Supply kopi/gorengan | Otomatis saat stok menipis (bisa dimatikan) |
| Perawatan bangunan | Harian, naik sesuai jumlah & level bangunan |
| Listrik lampu jalan | Harian |
| Kerusakan / ganti rugi | Saat kejadian (banjir, barang curian) |

**Lain-lain**
- **Pinjaman Bank Desa** berbunga untuk ekspansi cepat.
- **Kas minus 3 hari berturut-turut** → warga protes, kepercayaan −5/hari sampai kas positif.
- Pengaturan **besar iuran** (rendah/normal/tinggi): iuran tinggi = uang lebih, kepercayaan turun pelan.

### 9.1 Lingkaran tycoon
```
Aman → kepercayaan naik → warga baru pindah → rumah bertambah
→ iuran naik, TAPI target maling bertambah & Bar Maling naik lebih cepat
→ butuh hansip/pos lebih banyak → biaya naik → bangun BUMDes → ...
```
Kesulitan naik dengan sendirinya seiring kampung membesar.

| Sumber daya | Fungsi |
|---|---|
| **Kas Desa** | Semua pembelian & biaya |
| **Kepercayaan Warga** (0–100) | Nyawa kampung, menentukan iuran. 0 = Kades dilengserkan (Game Over) |
| **Supply** | Stok kopi & gorengan di gudang dan tiap pos |
| **Tenaga hansip** | Kelelahan & stres setiap anggota |
| **Waktu siang** | Jumlah aksi siang terbatas (misal 4 aksi/hari): pemain harus memilih upgrade, misi, atau healing |

## 10. Misi (fitur "Mission")
- **Misi cerita**: memajukan babak (contoh: "Bangun pos ronda kedua", "Tangkap komplotan Si Belut").
- **Misi harian**: "Selesaikan 5 laporan malam ini", "Tidak ada hansip tumbang 3 hari".
- **Misi warga**: dari NPC (cari kucing Bu Siti, antar nasi kotak). Hadiah: kas, kepercayaan, pakaian kustomisasi, hansip langka.

## 11. Kendaraan ronda
Dibeli & di-upgrade dengan **Anggaran Pembangunan**; perawatan & bensin dari **Kas Operasional**. Kendaraan dipakai hansip saat dispatch/keliling → waktu tempuh & kelelahan berkurang.
| Kendaraan | Buka | Kecepatan | Kapasitas | Jalan lumpur |
|---|---|---|---|---|
| 🚲 Sepeda onthel | Awal | +20% | 1 | Lambat |
| 🛵 Motor bebek | Berkembang | +60% | 2 | **Bisa terjebak** saat hujan |
| 🏍️ Motor trail | Maju | +70% | 2 | Lancar |
| 🚙 Mobil Siaga Desa | Mandiri | +80% | 4 (bisa angkut maling ke pos) | Lambat di lumpur |

**Level kendaraan** (Lv1–3 per unit): Lv2 mesin/rem lebih baik (kecepatan +10%, jarang mogok), Lv3 lampu sorot + sirine/toa (maling di sekitar panik, area terang saat lewat).
Kendaraan bisa **mogok/rusak** (perlu servis di bengkel; bengkel motor milik warga = lebih murah) dan bisa **dicuri** kalau diparkir di pos tanpa penjagaan 😄.

## 12. Event desa
Event datang acak atau terjadwal (kalender desa). Setiap event punya **untung** dan **risiko**.

| Event | Lama | Untung | Risiko / tugas hansip |
|---|---|---|---|
| 💍 **Nikahan / hajatan** | 1–2 hari | Retribusi parkir & sound system, kepercayaan + | Rumah kosong ditinggal kondangan, **maling motor di parkiran**, Bar Maling +30% di RT itu. Tugas: **Jaga Parkir** |
| 🎡 **Pasar malam** | 3–5 malam | Retribusi lapak besar, stres warga & hansip turun | **Copet** (laporan jenis baru), anak hilang, ribut. Tugas: **Patroli Keramaian** |
| 🎶 Dangdutan / orkes | 1 malam | Kepercayaan + (warga senang), healing massal | Ribut, mabuk-mabukan, rumah sekitar kosong |
| 🇮🇩 17 Agustus (lomba) | 3 hari | Kepercayaan ++, stres semua turun | Hansip ikut lomba = lebih sedikit yang ronda |
| 🌾 Panen raya / sedekah bumi | 1–2 hari | Iuran & Dana Desa bonus | **Maling gabah/hasil panen** di gudang |
| 🕌 Pengajian akbar / Maulid | 1 malam | Kepercayaan +, maling −20% malam itu | Parkiran penuh |
| 🏐 Turnamen voli antar-RT | 3 sore | Stres turun, karang taruna aktif | Hansip kelelahan + |
| 🎭 Wayang semalam suntuk | 1 malam | Kepercayaan ++ | Hansip ikut nonton → ketiduran? |
| ⚡ Mati listrik | 1–3 jam | – | **Bar Maling langsung penuh** (§4.2) |
| 🌊 Selokan mampet / banjir | 1 hari | – | Rumah rusak, perlu kerja bakti |
| 🧑‍💼 Inspeksi Pak Camat | 1 malam | Nilai evaluasi bulanan + | Hansip ketiduran = nilai jatuh |
| 📋 Rapat Evaluasi Tahunan | tiap tahun | Bonus Dana Desa, Perdes hadiah | Korupsi bisa terbongkar (§14.2) |

Untuk event besar (nikahan, pasar malam), Kades bisa **memberi izin atau menolak**, dan menentukan **lokasi**. Lokasi dekat pos/lampu = lebih aman.

## 13. Tanpa game over: **Desa Krisis**
Tidak ada game over. Kalau keadaan memburuk, desa masuk **spiral krisis** yang makin sulit dibenahi; pemain bebas berjuang memulihkan atau memulai baru.

**Tahap kondisi desa** (dari Kepercayaan, Indeks Keamanan, Kas):
| Kondisi | Tanda | Efek |
|---|---|---|
| 🟢 Stabil | Normal | – |
| 🟡 Rawan | Kepercayaan < 30 atau kas minus | Iuran turun, usaha gelisah, pengajuan pindah berhenti |
| 🟠 Krisis | Kepercayaan < 15, banyak hansip mogok | **Warga pindah keluar** (rumah kosong → makin mudah dibobol), usaha tutup, Dana Desa dipotong |
| 🔴 Desa Hancur | Kepercayaan 0 | Hanya sedikit warga bertahan, balai sepi, maling merajalela. Permainan **tetap berjalan** |

**Jalan pulih** (selalu ada, tapi lambat & mahal) supaya tidak macet total:
- **Bantuan Kabupaten** (syarat ketat, sekali per tahun), **pinjaman bank desa**, **kerja bakti** gratis yang menaikkan kepercayaan sedikit demi sedikit, **rekrut relawan** (hansip tanpa gaji, skill rendah).
- Setiap hari bertahan di krisis, warga yang tersisa memberi sedikit simpati ("kepercayaan dasar" +0,2/hari).

**Mulai baru**: kapan saja dari menu → **New Game** dengan pilihan Jenis Desa. Pencapaian & koleksi di **Buku Kenangan** tetap tersimpan, dan desa sebelumnya bisa disimpan sebagai arsip ("Riwayat Desa").

## 14. Mode: **Endless Tycoon**
Satu mode utama, tanpa akhir. Waktu berjalan hari demi hari (siang manajemen, malam ronda), kampung tumbuh terus.

### 14.1 Status desa (tujuan jangka panjang)
| Status | Syarat contoh | Membuka |
|---|---|---|
| Desa Tertinggal | Awal | 1 RT, pos ronda, maling jemuran |
| Desa Berkembang | ±250 KK, kepercayaan ≥ 50 | RT 2, empang, maling ayam & motor |
| Desa Maju | ±600 KK, 3 usaha/BUMDes | Pasar desa, mobil siaga, maling penyamar |
| Desa Mandiri | ±1.000 KK (maks), kepercayaan ≥ 75 | Pinggir sungai, komplotan, Bos Maling |
Setelah Mandiri: permainan berlanjut, maling makin berat, skor terus dihitung.

### 14.2 Rapat Evaluasi (pengganti Pilkades)
Tidak ada Pilkades; pemain selalu Kades.
- **Rapat bulanan** (ringkas, tiap akhir bulan): bersama BPD → nilai A–E → Dana Desa bulan depan.
- **Rapat Evaluasi Tahunan** (besar, dengan Pak Camat, BPD, perwakilan warga & pengusaha): nilai A–E → bonus/penalti besar, nilai A dapat 1 Perdes hadiah, nilai E memicu kondisi **Rawan**.
- Yang dinilai: keamanan (kejadian, Bar Maling rata-rata), keuangan (kas, laporan janggal), kesejahteraan hansip, pertumbuhan, keluhan warga/pengusaha.
- **Korupsi yang belum dibongkar** bisa terungkap di rapat → penalti jauh lebih berat daripada kalau Kades membongkarnya sendiri (§14.6).
- Rapat juga momen untuk **mempertahankan/mengganti Kepala Hansip**.

### 14.3 Kebijakan Desa (Perdes)
Slot terbatas (awal 3, maks 6), efek pasif permanen (dari rancangan joker sebelumnya): Perdes Jam Malam, Grup WA Warga, Tiang Listrik Berirama, Arisan Hansip, dll. Dibuka lewat status desa & Rapat Evaluasi Tahunan; bisa dicabut/diganti (biaya).

### 14.4 Skor & meta
- Skor = lama menjabat (hari) + maling tertangkap + status desa tertinggi.
- **Buku Kenangan Kades** (koleksi permanen): hansip langka, kebijakan, kustomisasi, pencapaian yang sudah pernah dibuka.
- Pilihan **Jenis Desa** di awal (Pesisir, Pegunungan, Pinggir Kota) untuk variasi.


### 14.5 Kepala Hansip (Komandan)
Hierarki: **Kades (pemain) → Kepala Hansip (1 orang) → Kepala Regu (per pos, §17) → Hansip junior.**
Kepala Hansip punya **stat & trait** yang memberi **aura** ke semua hansip junior.

**Kapan diganti**
- Saat **Rapat Evaluasi** (bulanan/tahunan): pilih **pertahankan** atau **ganti**.
- **Darurat** kapan saja lewat balai (biaya + semua hansip stres +10, cooldown 30 hari).
- **Terpaksa**: Kepala Hansip mogok, tumbang lama, atau pensiun (usia/masa tugas ❓).

**Calon pengganti** (2–3 orang):
- **Promosi internal**: hansip senior yang sudah dikenal (stat terlihat jelas, junior lebih mudah menerima: tanpa penalti adaptasi).
- **Rekrut luar**: lebih acak, kelangkaan dipengaruhi **Indeks Kemakmuran & Keamanan**; junior butuh adaptasi (stres +5 selama 3 hari).

| Kelangkaan calon luar | Desa rintisan (indeks < 30) | Sedang (30–60) | Makmur (> 60) |
|---|---|---|---|
| Biasa | 70% | 45% | 25% |
| Langka | 22% | 35% | 40% |
| Epik | 6% | 15% | 25% |
| Legendaris | **2%** | 5% | 10% |

**Stat** (1–10) → efek ke hansip junior
| Stat | Efek |
|---|---|
| **Kepemimpinan** | Stres junior naik lebih lambat (−3% per poin), protes/mogok lebih jarang |
| **Taktik** | Efek tugas (ketuk tiang, keliling) ke Bar Maling +3% per poin; peluang berhasil dispatch + |
| **Pelatihan** | Skill junior naik tiap hari (+0,2 per poin) |
| **Ketahanan** | Kelelahan junior naik lebih lambat (−2% per poin) |
| **Wibawa** | Bar Maling naik lebih lambat, kontrak usaha lebih mudah, kepercayaan warga + |

- Aura **melemah** kalau Kepala Hansip sendiri capek/stres (stres ≥ 70 → aura ½; mogok → aura hilang & junior ikut stres).
- Kepala Hansip juga bisa ikut tugas lapangan (skill tinggi), tapi ikut capek.

**Trait** (1–3)
| Trait | Efek |
|---|---|
| 🎖️ Mantan Tentara | Taktik +2, tapi stres junior +10% (disiplin keras) |
| 🧔 Bapak Kos | Stres junior −15%, tapi kedisiplinan kurang (kadang ada yang ketiduran) |
| ☕ Tukang Ngopi | Efek kopi untuk semua +30%, stok supply cepat habis |
| 🎣 Hobi Mancing | Bisa ajak "mancing bareng": healing massal mingguan |
| 🥋 Jago Silat | Peluang tangkap maling +20% saat ikut tugas |
| 😤 Galak | Bar Maling −10% (maling segan), stres junior +15% |
| 📱 Melek Teknologi | CCTV & radio HT lebih efektif, lebih murah dirawat |
| 🦹 Mantan Maling Insaf | Maling penyamar mudah ketahuan, trik maling terbaca; warga sedikit curiga (kepercayaan −5) |
| 😴 Pelor (nempel molor) | Kadang ketiduran di pos; **ikon peringatan di 2x/4x tampil 30% lebih singkat** 😄 |
| 😨 Penakut | Menghindari tugas berbahaya, tapi sangat teliti: jaga material/usaha +20% |
| 🎤 Doyan Dangdut | Event dangdutan healing ×1,5, kadang telat apel |
| 🗣️ Tukang Ngomel | Laporan pagi lebih detail, junior agak kesal (stres +5%) |

**Warisan**: Buku Kenangan mencatat semua Kepala Hansip yang pernah menjabat (masa tugas, prestasi, maling tertangkap).


### 14.6 Sifat tersembunyi & korupsi Kepala Hansip
**Sifat tersembunyi** (tidak tampil di layar): nilai **Kejujuran** + 1–2 sifat (Serakah, Loyal, Pendendam, Ambisius, Tulus). Yang terlihat hanya stat & trait biasa (§14.5).

**Bentuk korupsi** (kalau tidak jujur): memotong dana supply, menggelembungkan biaya perawatan/perlengkapan, memotong honor junior, mengambil "uang keamanan" pengusaha untuk diri sendiri.

**Tanda-tanda tersirat** (pemain harus jeli):
- Stok kopi/gorengan cepat habis tapi hansip mengeluh tidak kebagian.
- Laporan keuangan: pengeluaran keamanan naik terus, hasil lapangan sama saja.
- Gosip di warung: *"Kok Pak Komandan baru beli motor ya…"*
- Pengusaha berkontrak mengeluh sudah bayar, patroli tidak datang.
- Stres junior naik tanpa sebab jelas.

**Penyelidikan Kades**: **Audit kas** (biaya; kalau ternyata bersih, Kepala Hansip tersinggung, loyalitas turun) · **Tanya junior** (jawaban tergantung loyalitas mereka) · **Sidak malam** ke pos.

**Pemecatan sepihak** (bisa kapan saja):
| Situasi | Akibat |
|---|---|
| Terbukti korup | Kepercayaan +, sebagian uang kembali, junior lega (stres −) |
| Salah tuduh (dia jujur) | Kepercayaan & semangat hansip anjlok, beberapa junior bisa ikut keluar |
| Dia **Pendendam** | Membocorkan jadwal ronda ke maling → Bar Maling naik lebih cepat beberapa minggu |
| Dibiarkan sampai ketahuan di Rapat Evaluasi | Penalti besar untuk desa, nilai rapat jatuh |

Kepala Hansip **Loyal & jujur** yang dipertahankan lama → bonus aura bertahap (pengalaman).

## 17. Kapasitas hansip
- **Balai Desa** menentukan **jumlah maksimal hansip** di desa: Lv1 3 · Lv2 6 · Lv3 10 · Lv4 16 · Lv5 24 · Lv6 40. Semua batas lain ada di tabel §26.
- **Pos Ronda** menentukan **berapa hansip berjaga di pos itu**: Lv1 2 · Lv2 3 · Lv3 4 · Lv4 5 · Lv5 6.
- Jumlah pos dibatasi jumlah RT (maks 1 Pos Kamling per RT) + 1 Posko Induk + Pos Sementara (§25).
- Setiap pos Lv3+ bisa punya **Kepala Regu** yang membagi tugas otomatis; Kades cukup mengatur **kebijakan pos** (fokus ketuk tiang / keliling / jaga material / jaga usaha) dan turun tangan untuk laporan penting. Ini mencegah micromanagement saat hansip sudah puluhan.

## 18. Pertumbuhan desa
### 18.1 Warga pindahan
- Saat **kemakmuran** (gabungan kepercayaan, usaha, fasilitas, keamanan) tinggi, muncul **pengajuan pindah** (1–5 KK).
- Kades memilih **Terima** (iuran ↑, kebutuhan keamanan ↑, Bar Maling ↑) atau **Tolak** (stabil, pertumbuhan lambat). Bisa juga diatur otomatis lewat Perdes: "Desa Terbuka" / "Selektif" / "Tertutup".
- Rumah baru muncul **otomatis** di lahan kosong dekat jalan; pemain tidak menaruh rumah satu-satu. Kalau lahan habis, rumah yang ada **dipadatkan** (§18.2).

### 18.2 Skala realistis (1 desa, 1 balai)
Desa tidak melebar tanpa batas; pertumbuhan lanjut lewat **pemadatan hunian**.
| Tahap | Wilayah | Bangunan hunian (±) | KK (±) | Hansip maks |
|---|---|---|---|---|
| Tertinggal (awal) | 1 dusun, 2 RT | 50 | 60 | 3 |
| Berkembang | 2 dusun, 5 RT | 140 | 220 | 10 |
| Maju | 3 dusun, 8 RT | 230 | 550 | 24 |
| Mandiri (maks) | 4 dusun, ±10 RT | ±300 | ±1.000 | 40 |

**Jenis hunian** (rumah bisa naik tingkat otomatis saat desa makmur):
| Hunian | Kapasitas | Kapan muncul |
|---|---|---|
| 🏠 Rumah biasa | 1 KK | Dari awal |
| 🏡 Rumah 2 lantai | 2 KK (anak sudah menikah, tinggal bersama) | Desa Berkembang |
| 🏘️ Kontrakan/kos petak | 4–6 KK | Desa Maju, apalagi dekat pasar atau pabrik |
| 🏢 Rusun desa | 16–24 KK | Desa Mandiri, khusus jenis desa "Pinggir Kota" |
Perdes bisa membatasi pemadatan (mis. "Larangan kos-kosan") → desa asri tapi tumbuh lambat.

### 18.3 Jalan tumbuh otomatis
- Pemain **tidak menggambar jalan**. Saat rumah baru muncul dan tidak ada lahan di pinggir jalan, jalan **memanjang/bercabang otomatis** menuju kelompok rumah baru → bentuk kampung organik (gang berkelok, jalan utama lurus).
- Jalan hanya **2 tingkat** (cocok untuk desa, aset gambar juga lebih sedikit):
  | Jalan | Efek |
  |---|---|
  | 🟫 **Jalan tanah/berlumpur** (otomatis saat tumbuh) | Normal saat kemarau; **musim hujan**: hansip & kendaraan −30% kecepatan, motor bebek bisa terjebak, kelelahan +10% |
  | 🪨 **Jalan batu (makadam)** — upgrade per ruas dengan **Anggaran Pembangunan** | Kecepatan normal sepanjang tahun, kemakmuran +, warga sekitar senang (kepercayaan +) |
- Proyek jalan batu juga punya **material** yang bisa dicuri malam hari (§19).
- Implementasi: peta grid (TileMapLayer); rumah = tile; warga dihitung sebagai angka (bukan orang berjalan) agar ±300 bangunan / 1.000 KK tetap ringan. Yang bergerak hanya hansip, maling, Kades, dan sedikit NPC hiasan.

## 19. Pembangunan & jaga material
- Membangun/upgrade bangunan butuh **beberapa hari**. Selama itu ada **tumpukan material** (semen, besi, kayu, genteng) di lokasi.
- Malam hari material jadi **incaran maling** (Bar Maling lokal ↑ di lokasi proyek). Material dicuri → biaya tambahan & proyek molor.
- Tugas hansip baru: **Jaga Material**. Bisa juga pasang lampu/CCTV sementara di lokasi, atau pagar seng (biaya kecil).
- Bangunan: balai, pos ronda, rumah hansip, BUMDes, lampu jalan, CCTV, genset, jalan.

## 20. Lampu jalan & CCTV (dipasang bebas oleh pemain)
| Pasang | Biaya | Efek | Catatan |
|---|---|---|---|
| 💡 Lampu jalan | murah | Area terang; Bar Maling di radius itu naik 40% lebih lambat; maling terlihat | Butuh listrik (padam saat mati listrik), biaya listrik harian |
| 💡 Lampu tenaga surya | sedang | Sama, **tetap menyala saat mati listrik** | Dibuka di status Maju |
| 📹 CCTV | mahal | Maling yang lewat zona pantauan → **langsung masuk laporan dispatch** dengan lokasi pasti (§4.3); rekaman untuk melacak besoknya | Butuh listrik; bisa dicuri juga! Monitor di Posko Induk agar terpantau semua |

## 21. Usaha warga (BUMDes & usaha pribadi)
- Warga **mengajukan izin usaha** (muncul di balai). Kades **setujui/tolak** dan bisa memilih lokasi yang disarankan.
- **Syarat munculnya pengajuan**: pelaku usaha hanya datang kalau **Kemakmuran** dan **Keamanan** desa sudah cukup tinggi. Usaha yang lebih besar butuh syarat lebih tinggi.
  - **Indeks Keamanan** (0–100) = rata-rata 7 hari terakhir dari: kebalikan Bar Maling malam hari, jumlah kejadian kecurian, cakupan lampu/CCTV/pos.
  - **Indeks Kemakmuran** (0–100) = gabungan kepercayaan, jumlah KK, kualitas jalan, fasilitas umum, dan usaha yang sudah ada.

  | Tingkat usaha | Contoh | Kemakmuran min | Keamanan min |
  |---|---|---|---|
  | Kecil | Warung kopi, warung makan, laundry, konter pulsa | 20 | 30 |
  | Menengah | Toko kelontong, pemancingan, bengkel, apotek | 40 | 50 |
  | Besar | Toko bangunan, toko pakaian | 60 | 65 |
  | Sangat besar | Food court, (nanti: minimarket, pasar desa permanen) | 75 | 80 |

- **Kalau indeks turun di bawah syarat**: tidak ada pengajuan baru untuk tingkat itu, dan usaha yang sudah ada mulai **gelisah** (kepuasan turun tiap hari). Kalau dibiarkan 2 minggu, usaha bisa **tutup/pindah**. Jadi keamanan bukan cuma soal maling malam ini, tapi juga menjaga ekonomi desa tetap hidup.
- Usaha membayar **retribusi** harian ke Kas Desa dan menaikkan kemakmuran (menarik warga pindahan).
- Usaha juga **target maling** dan butuh **patroli** (tugas **Patroli Usaha** atau rute keliling yang melewatinya). Pemilik usaha bisa ikut **iuran keamanan** tambahan kalau merasa aman.

| Usaha | Buka | Retribusi | Efek khusus | Risiko |
|---|---|---|---|---|
| ☕ Warung kopi | sampai malam | kecil | Bar Maling sekitar ↓ (ramai), hansip bisa ngopi/catur di sini | – |
| 🍛 Warung makan | siang–malam | kecil | Gorengan/supply lebih murah | – |
| 🛒 Toko kelontong | pagi–malam | sedang | Kemakmuran + | Dibobol malam |
| 🎣 Pemancingan | siang | sedang | Healing mancing untuk hansip (§6.2) | Maling ikan 😄 |
| 🍜 Food court | sore–malam | besar | Ramai, kemakmuran ++ | Copet, parkiran motor |
| 👕 Toko pakaian | pagi–sore | sedang | Membuka kustomisasi baju Kades/hansip | Dibobol (nilai curian tinggi) |
| 🔧 Bengkel motor | siang | sedang | Kendaraan ronda lebih murah dirawat | Maling motor |
| 🧱 Toko bangunan | siang | sedang | Material pembangunan −15% | Material dicuri |
| 💊 Apotek/warung obat | siang–malam | sedang | Hansip tumbang pulih lebih cepat | Dibobol |
| 📱 Konter pulsa | siang–malam | kecil | Laporan warga lebih cepat masuk | Dibobol |
| 🧺 Laundry | siang | kecil | Kemakmuran + | Jemuran dicuri (maling jemuran!) |

### 21.1 Kontrak jasa keamanan usaha
Pelaku usaha **datang ke balai desa** menawarkan bayaran tambahan untuk penjagaan khusus. Resmi lewat Perdes, bukan pungli.

| Paket | Bayaran tambahan/bulan | Kewajiban desa |
|---|---|---|
| 🟢 Dasar | kecil | Rute ronda keliling melewati usaha ini minimal 1×/malam |
| 🟡 Siaga | sedang | Ketuk tiang + keliling di sekitar usaha 2×/malam; laporan dari usaha ini **diprioritaskan** di dispatch |
| 🔴 Prioritas | besar | 1 hansip **berjaga tetap** di usaha tiap malam; kalau tetap dibobol, desa **mengganti rugi sebagian** dari Kas |

- **Negosiasi**: Kades bisa minta harga murah/normal/mahal. Makin mahal, makin besar peluang pengusaha menolak, dan ekspektasinya naik.
- Kontrak berlaku **1 bulan game**, bisa diperpanjang. Setiap usaha punya **meter kepuasan**.
- **Gagal menjaga** (usaha dibobol, patroli tidak sesuai janji) → kepuasan turun, uang dikembalikan sebagian, kontrak bisa diputus, usaha bisa tutup atau pindah ke desa lain, kepercayaan warga ikut turun.
- **Puas** → pengusaha merekomendasikan desa: muncul pengajuan usaha baru lebih sering.
- Trade-off: hansip yang dipakai jaga usaha tidak ikut ketuk tiang/keliling umum → Bar Maling di permukiman bisa naik.
- Event komedi/moral ❓: **"Oknum Hansip Pungli"** — hansip dengan stres tinggi kadang minta "uang rokok" ke pengusaha tanpa izin. Kalau ketahuan warga → skandal, kepercayaan turun; Kades harus menegur/memecat.

## 24. Waktu & kecepatan
### 24.1 Satu hari (kecepatan 1x)
| Fase | Jam game | Durasi nyata | Isi |
|---|---|---|---|
| Laporan pagi | 05:00 | jeda | Rekap malam, kas, kondisi hansip |
| Siang | 06:00–21:00 | ±2,5 menit (10 dtk/jam) | Manajemen; tombol **"Langsung ke malam"** |
| Malam | 22:00–05:00 | ±5 menit (40 dtk/jam) | Ronda (inti aksi) |
Satu hari ±7–8 menit → loop "satu hari lagi".

### 24.2 Kalender
- **1 bulan = 10 hari game** (±1 jam main): Dana Desa, laporan keuangan, evaluasi bulanan, perpanjangan kontrak usaha.
- **1 tahun = 12 bulan** (±13 jam main): musim hujan (bulan 11–3, banjir & lelah ↑), panen raya 2×/tahun (maling gabah), 17 Agustus (bulan 8).
- **Mingguan (7 hari)**: peluang pasar malam, arisan, voli.
- **Rapat bulanan** tiap akhir bulan + **Rapat Evaluasi Tahunan** (§14.2). Tidak ada Pilkades.

### 24.3 Kecepatan & pemberitahuan ("fitur prank")
Kecepatan: **Jeda · 1x · 2x · 4x**.
| Kecepatan | Cara pemberitahuan |
|---|---|
| **1x** | **Notifikasi penuh** + game **berhenti otomatis** untuk kejadian penting (mati listrik, protes hansip, pengusaha datang, maling di usaha berkontrak) |
| **2x / 4x** | **Tidak ada notif & tidak berhenti.** Hanya **ikon peringatan kecil** di peta/sudut layar yang muncul sebentar lalu hilang |
- Ikon tampil selama **30 menit waktu game** → otomatis makin singkat kalau dipercepat: malam 2x ≈ **10 detik nyata**, 4x ≈ **5 detik** (siang lebih singkat lagi).
- Ikon yang terlewat **tidak diulang**. Kejadiannya tetap berjalan (maling tetap mencuri, listrik tetap padam). Pemain baru tahu di **laporan pagi**, lengkap dengan komentar jenaka: *"Pak Kades kemarin malam ngebut ya? Warung Bu Siti kebobolan, Pak…"* 😄
- Ikon dibedakan warna: 🔴 bahaya (maling, mati listrik), 🟡 butuh keputusan (pengusaha, izin event), 🔵 info.
- Keputusan yang terlewat (misal pengusaha datang) dianggap **ditolak otomatis**; pengusaha bisa kesal (peluang datang lagi turun).
- Pengecualian (tetap berhenti di kecepatan apa pun): **Rapat Evaluasi Tahunan**, supaya prank tidak terlalu kejam.
- Opsi pengaturan ❓: "Mode Santai" untuk pemain yang tidak suka prank → di 2x/4x tetap berhenti otomatis.

## 25. Sistem pos & wilayah jaga
### 25.1 Wilayah
- Desa dibagi **RT** (zona) yang tumbuh otomatis bersama rumah. Setiap RT punya **Bar Maling sendiri**; HUD menampilkan bar RT paling rawan + rata-rata desa. (Menjawab pertanyaan "bar per zona": **ya, per RT**.)
- Mati listrik → semua bar RT langsung penuh (§4.2).

### 25.2 Jenis pos
| Pos | Jumlah | Fungsi |
|---|---|---|
| 🏛️ **Posko Induk** (di balai desa) | 1 | Pusat dispatch, **gudang supply** (dikirim otomatis ke pos tiap sore), monitor CCTV, tempat Kepala Hansip. Levelnya ikut balai desa |
| 🛖 **Pos Kamling RT** | maks 1 per RT | Markas regu (Kepala Regu + junior), stok kopi/gorengan, kentongan, tempat ngopi/catur, titik awal tugas |
| ⛺ **Pos Sementara** (tenda) | maks 2 | Murah, dibongkar setelah dipakai: untuk event (nikahan, pasar malam) atau jaga material proyek |

### 25.3 Penempatan (dipilih pemain, dengan aturan)
- Pos dipasang **manual** oleh pemain — ini keputusan strategis utama.
- Syarat: menempel ke jalan, berada di dalam wilayah RT yang belum punya pos, jarak minimal 10 tile dari pos lain.
- Saat memasang, muncul **pratinjau radius jaga** dan **saran lokasi** (titik yang paling banyak menutupi rumah, ditandai bintang) — pemain boleh ikut saran atau tidak.
- Pos bisa **dipindah** (biaya + 1 hari tidak aktif).

### 25.4 Radius jaga & Peta Keamanan
- Setiap pos punya **radius jaga** (naik per level: Lv1 6 tile → Lv5 14 tile). Lampu jalan & CCTV menambah area aman.
- Rumah/usaha di dalam radius: Bar Maling RT naik lebih lambat, laporan ditangani lebih cepat (hansip berangkat dari pos terdekat).
- **Overlay "Peta Keamanan"** (tombol di HUD): hijau = terjaga, kuning = pinggiran, **merah = titik buta**. Rumah di titik buta jadi sasaran favorit maling.
- Desa yang tumbuh otomatis akan terus menciptakan titik buta baru → pemain harus menambah/upgrade pos, lampu, atau rute keliling.

### 25.5 Cara kerja harian
1. **Sore**: supply dikirim dari Posko Induk ke tiap pos (stok kosong → hansip tidak bisa ngopi).
2. **Malam**: hansip berangkat dari pos regunya sesuai **kebijakan pos** (fokus ketuk tiang / keliling / jaga pos / jaga usaha / jaga material).
3. **Laporan** masuk → hansip dari **pos terdekat** yang dikirim (bisa dioverride Kades).
4. **Kentongan** pos: membunyikan alarm di radius pos itu (maling di area kabur), cooldown.
5. **Pagi**: tiap pos punya ringkasan (kejadian, stok, kondisi regu).

### 25.6 Awal permainan
Balai desa Lv1 (dengan Posko Induk) + **1 Pos Kamling** di RT 01 + 3 hansip. Pos kedua dibuka saat RT 02 cukup ramai.

## 26. Batas fitur per level Balai Desa
Semua **batas maksimal** mengikuti **level Balai Desa**. Naik level balai butuh Anggaran Pembangunan **dan** syarat Status Desa (§14.1).

| | Lv1 | Lv2 | Lv3 | Lv4 | Lv5 | Lv6 |
|---|---|---|---|---|---|---|
| **Syarat status desa** | Tertinggal | Tertinggal | Berkembang | Maju | Maju | Mandiri |
| **Hansip maks** | 3 | 6 | 10 | 16 | 24 | 40 |
| **Pos Kamling maks** (≤ jumlah RT) | 1 | 2 | 4 | 6 | 8 | 10 |
| **Level Pos Kamling maks** | Lv2 | Lv2 | Lv3 | Lv4 | Lv5 | Lv5 |
| **Pos Sementara** | – | 1 | 1 | 2 | 2 | 3 |
| **Lampu jalan maks** | 10 | 15 | 25 | 40 | 55 | 80 |
| **Jenis lampu** | Listrik | Listrik | Listrik | + Tenaga surya | + Surya | + Surya |
| **CCTV maks** | – | – | 8 | 16 | 24 | 50 |
| **Kualitas CCTV** | – | – | Analog bekas, Analog | + IP HD | + Night Vision | + PTZ, Solar+4G |
| **Perangkat pemantauan** | – | – | DVR di pos | + NVR Posko Induk | NVR | + **Ruang Kontrol**, aplikasi HP |
| **Kendaraan maks (unit)** | 2 | 3 | 5 | 8 | 12 | 16 |
| **Jenis kendaraan** | Onthel | Onthel | + Motor bebek | + Motor trail | Trail | + Mobil siaga |
| **Level kendaraan maks** | Lv1 | Lv1 | Lv2 | Lv2 | Lv3 | Lv3 |
| **Genset maks** | – | – | 1 kecil | 2 (kecil/sedang) + surya | 3 + surya | 4 (+ besar ATS) |
| **Slot ruangan balai** | 1 | 2 | 3 | 4 | 5 | 6 |
| **Slot Perdes** | 3 | 3 | 4 | 4 | 5 | 6 |
| **Kontrak keamanan usaha** | – | – | Dasar | + Siaga | + Siaga | + Prioritas |
| **Tingkat usaha yang bisa datang** | – | Kecil | Kecil–menengah | + Besar | + Besar | + Sangat besar |
| **Pangkat hansip maks** | Anggota | Anggota | Senior | Senior | Kepala Regu | Kepala Regu |
| **Healing tersedia** | Catur | + Pijat | + Mancing, voli | + Nonton bola | + Karaoke | Semua |
| **Upgrade jalan batu** | – | ✔ | ✔ | ✔ | ✔ | ✔ |

- Batas di atas adalah **plafon**: tetap harus dibeli dengan Anggaran Pembangunan dan dirawat dengan Kas Operasional.
- Kalau desa merosot (Krisis), level balai **tidak turun**, tapi Dana Desa terpotong sehingga plafon sulit dimanfaatkan.

## 27. CCTV & perangkat pemantauan
### 27.1 Membeli CCTV
Menu **Beli CCTV**: pilih **kualitas** → atur **jumlah** (slider, dibatasi **CCTV maks** level balai, §26) → lihat **total harga + biaya perawatan & listrik per hari** → beli.
Setelah dibeli, kamera masuk gudang lalu dipasang: **manual** (klik titik di peta) atau **"Pasang otomatis di titik buta"** (sistem memilih titik merah di Peta Keamanan).

### 27.2 Kualitas kamera
| Kamera | Jangkauan | Akurasi deteksi | Malam/gelap | Catatan |
|---|---|---|---|---|
| CCTV Analog Bekas | 4 tile | 50% | Buruk (hanya di dekat lampu) | Murah, sering rusak |
| CCTV Analog | 5 tile | 65% | Butuh lampu | – |
| CCTV IP HD | 6 tile | 80% | Butuh lampu | Jenis maling terbaca jelas |
| CCTV Night Vision (IR) | 6 tile | 85% | **Tetap jalan di gelap** | Mati saat listrik padam (kecuali genset) |
| CCTV PTZ | 9 tile (bisa berputar) | 90% | IR | **Mengikuti maling** → pelacakan terus-menerus |
| CCTV Solar + 4G | 6 tile | 80% | IR | **Tidak butuh listrik desa**, tetap jalan saat mati listrik |
- **Akurasi** = peluang maling yang lewat zona benar-benar terdeteksi (dikalikan faktor cahaya & operator, §27.4).
- Kamera bisa **rusak** (perlu servis) atau **dicuri** kalau dipasang di titik sepi tanpa lampu.

### 27.3 Perangkat pemantauan (menentukan **kecepatan**)
CCTV hanya merekam kalau tidak ada perangkat pemantauan → tanpa monitor, maling baru ketahuan dari **rekaman pagi hari**.
| Perangkat | Lokasi | Kamera per operator | Jeda deteksi → laporan | Update posisi maling |
|---|---|---|---|---|
| Tanpa monitor | – | – | Pagi hari (rekaman) | – |
| DVR + TV tabung | Pos Kamling | 4 | 15 menit game | tiap 10 menit |
| NVR + monitor | Posko Induk | 12 | 5 menit | tiap 3 menit |
| **Ruang Kontrol** (video wall + alarm gerak) | Balai Lv6 | 25 | **Langsung** | Terus-menerus |
| Aplikasi HP Kades | Tambahan | – | Notifikasi ke Kades (ikut aturan prank §24.3) | – |

### 27.4 Operator (tugas hansip baru: **Jaga Monitor**)
- Setiap perangkat butuh hansip bertugas **Jaga Monitor**. Kamera melebihi kapasitas operator → kamera sisanya **tidak terpantau** (hanya merekam).
- Operator yang **capek/ngantuk** → akurasi turun (kelelahan ≥ 80: akurasi ×0,5; ketiduran = tidak ada deteksi). Kopi sangat berguna di sini.
- Trait Kepala Hansip **Melek Teknologi** menaikkan akurasi semua kamera.

### 27.5 Rumus ringkas
`Peluang terdeteksi = akurasi kamera × faktor cahaya × faktor operator`
`Waktu sampai laporan masuk = jeda perangkat (§27.3)`
Laporan dari CCTV punya **lokasi pasti**; ketepatan lokasi saat maling bergerak tergantung **update posisi** perangkat.

## 28. Genset
Cadangan listrik saat **mati listrik** (yang membuat Bar Maling semua RT langsung penuh & terkunci, §4.2). Dibeli dengan **Anggaran Pembangunan**, solar & servis dari **Kas Operasional**.

### 28.1 Jenis genset
| Genset | Buka | Daya (titik) | Tangki | Nyala | Catatan |
|---|---|---|---|---|---|
| ⚙️ Genset Kecil | Berkembang | 6 | 3 jam game | Manual (hansip harus datang & menarik starter) | Murah, berisik |
| ⚙️ Genset Sedang | Maju | 15 | 5 jam | Manual | – |
| ⚙️ Genset Besar + **ATS** (nyala otomatis) | Mandiri | 35 | 8 jam | **Otomatis** begitu listrik padam | Mahal |
| ☀️ Panel surya + baterai | Maju | 8 | 4 jam (terisi siang) | Otomatis | Tanpa solar, senyap |
- **Daya (titik)**: tiap perangkat memakai titik daya — lampu jalan 1, CCTV 1, monitor/DVR 2, Ruang Kontrol 6, pos ronda (lampu + TV) 2.

### 28.2 Prioritas daya
Saat padam, pemain mengatur **urutan prioritas** apa yang dinyalakan duluan (misal: Ruang Kontrol → CCTV RT rawan → lampu pos → lampu jalan). Daya kurang → sisanya tetap mati.
- Bar Maling sebuah RT **terbuka kembali** (tidak terkunci penuh) kalau **pos RT itu dan minimal setengah lampu jalannya** menyala lewat genset/surya.

### 28.3 Operasional
- **Solar**: stok di gudang Posko Induk; **isi ulang** = tugas hansip baru ("Isi Solar"). Tangki habis → genset mati di tengah malam.
- **Pemanasan rutin** (servis mingguan) → kalau dilewati, peluang **gagal nyala** naik.
- **Berisik**: warga dekat genset sedikit terganggu (kepercayaan RT itu −1 per malam pemakaian); bisa dikurangi dengan **rumah genset/peredam** (upgrade).
- **Bisa dicuri**: genset & jeriken solar jadi incaran maling kalau tidak terjaga atau tanpa CCTV 😄.
- Genset juga bisa dipinjamkan/disewakan untuk **hajatan & pasar malam** → pemasukan Kas Operasional.

## 29. Maling Buronan
Bos maling dengan nama & ciri khas yang **dilacak lewat petunjuk**, terinspirasi "Most Wanted" di game referensi.

### 29.1 Alur
1. **Muncul**: kabar di laporan pagi/gosip warung — *"Ada buronan baru: **Si Belut**, spesialis motor."* Tampil di panel kiri layar: nama, foto samar, **Petunjuk 0/10**, hadiah.
2. **Kumpulkan petunjuk** (+1 s/d +3):
   | Sumber | Petunjuk |
   |---|---|
   | Anak buahnya tertangkap (jenis maling sesuai spesialisasinya) | +1 (diinterogasi di pos) |
   | Rekaman CCTV saat dia beraksi (kualitas IP HD ke atas) | +2 |
   | Laporan warga yang tepat | +1 |
   | Kontrak usaha Siaga/Prioritas yang dibobol olehnya (ironisnya) | +1 |
   | Kepala Hansip trait **Mantan Maling Insaf** | petunjuk ×1,5 |
3. Setiap petunjuk membuka info baru: RT incaran → hari favorit → jam beraksi → rute kabur → markas.
4. **Petunjuk 10/10 → Penyergapan**: malam khusus. Pemain menyiapkan hansip (jumlah & siapa), kendaraan, posisi hadang di rute kabur. Peluang berhasil dari skill, aura Kepala Hansip, perlengkapan, kelelahan.
5. **Berhasil**: hadiah besar (bounty dari Polsek → Anggaran Pembangunan), kepercayaan ++, barang curian kembali, **trofi** di Buku Kenangan. **Gagal**: dia kabur, petunjuk turun ke 5/10, dan dia "balas dendam" (Bar Maling RT tertentu naik selama seminggu).

### 29.2 Selama buron
- Beraksi 1–2× per minggu game dengan ciri khasnya; aksinya lebih sulit dideteksi (akurasi CCTV −20% untuk dia).
- Makin lama buron, makin berani: hadiah naik, tapi kerugian & keresahan warga juga naik (kepercayaan −1 tiap kali dia beraksi).
- Hanya **1 buronan aktif** sekaligus. Buronan baru muncul 1–2 bulan game setelah yang lama tertangkap.

### 29.3 Daftar buronan (contoh, makin sulit sesuai status desa)
| Buronan | Status desa | Spesialisasi | Ciri khas |
|---|---|---|---|
| 👕 **Mas Jemur** | Tertinggal | Jemuran | Lambat tapi licin, selalu saat hujan reda |
| 🐔 **Pak Kokok** | Tertinggal–Berkembang | Ayam | Datang menjelang subuh, ayam berkokok jadi tanda |
| 🏍️ **Si Belut** | Berkembang | Motor | Sangat cepat, kabur lewat jalan lumpur |
| 🎭 **Bu Topeng** | Maju | Penyamar | Menyamar jadi pedagang di pasar malam/nikahan |
| 🧱 **Bang Semen** | Maju | Material proyek | Mengincar lokasi pembangunan |
| 📹 **Kang Kabel** | Maju–Mandiri | CCTV & genset | Memutus listrik/kamera sebelum beraksi |
| 👑 **Juragan Gelap** | Mandiri | Komplotan | Punya anak buah; harus menangkap 3 letnan dulu sebelum bisa disergap |

## 22. Pertanyaan terbuka ❓
1. Rokok (§6.3).
2. Blusukan Kades: sering dipakai atau hanya sesekali (misal saat malam khusus/bos)?
3. Jumlah aksi siang per hari: 4 cukup?
4. Hansip yang mogok terlalu lama: keluar permanen?
5. Kustomisasi hansip: kosmetik saja, atau juga memberi stat?
6. Mati listrik: frekuensi maksimal?
7. ~~Bar Maling~~ → diputuskan: per RT (§25).
8. ~~Lama 1 tahun game~~ → diputuskan: 12 bulan × 10 hari.
9. Apa yang permanen antar-permainan (Buku Kenangan) vs reset.
10. Lokasi usaha: dipilih pemain atau otomatis?
11. Kades bisa patroli sendiri (blusukan) ke usaha, atau hanya hansip?
12. Event "Oknum Hansip Pungli": dimasukkan?
13. ~~Pilkades~~ → dihapus, diganti Rapat Evaluasi.
15. ~~Game over~~ → diputuskan: tidak ada game over, ada Desa Krisis/Hancur + New Game.
16. Kepala Hansip punya batas masa tugas/pensiun?
14. Opsi "Mode Santai" (matikan prank notifikasi)?

## 23. Tahapan pengerjaan
1. **MVP**: peta + 3 hansip dengan tugas (jaga pos/keliling/ketuk tiang) + **Bar Maling** + papan dispatch + kelelahan/stres + kopi/gorengan + tidur + 1 healing (catur) + laporan pagi + Kas Desa harian (iuran, gaji, perawatan) + event mati listrik.
2. Balai desa Lv1–3, pos ronda, rumah hansip, gudang supply.
3. Kustomisasi Kades, misi harian, 3 jenis laporan tambahan.
4. Babak 1 lengkap → playtest.
5. Seksi desa, kendaraan, babak 2–3, endless, polish, rilis itch.io.
