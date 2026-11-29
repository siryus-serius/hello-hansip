# Hello Hansip — Desain Detail: Ekonomi, Perlengkapan, Fasilitas, Item

> ⚠️ **PERLU REVISI mengikuti GDD v0.2** (pemain = Kepala Desa):
> - Dua dompet → **Anggaran Desa** yang dibagi ke pos-pos anggaran (GDD §9). Angka pemasukan §1 dihitung ulang per ronde.
> - Perlengkapan §3 dipakai oleh **hansip** (dibeli Kades), bukan Pak Hansip sebagai pemain.
> - Balai desa §5 → **6 tingkat**. Tambah tabel **Rumah Hansip** (Lv1–4), **Rumah Warga** (Lv1–3), fasilitas umum (empang, lapangan voli).
> - Item §7 → jadi **supply**: kopi & gorengan untuk **kelelahan**; stres dipulihkan lewat **kegiatan healing** (GDD §6). Item stres (kacang rebus, martabak) dipindah/disesuaikan.

> Turunan dari GDD.md v0.1. Semua angka adalah **angka awal untuk balancing**, nanti disetel lewat playtest.
> Tanda ❓ = belum diputuskan. Satuan uang: **Rp** (uang dalam game, bukan uang asli).
> **Tidak ada pembelian pakai uang asli.** Semua didapat dari hasil kerja di dalam game.

---

## 1. Ekonomi

### 1.1 Dua dompet ❓
| Dompet | Untuk | Sumber |
|---|---|---|
| **Kas Desa** | Level & fasilitas balai desa / pos ronda, honor hansip, rekrut | Iuran warga tiap pagi, hadiah event musyawarah |
| **Dompet Pak Hansip** | Perlengkapan pribadi & tim, item penunjang di Warung | Bonus tangkap maling, hadiah misi warga, "uang rokok" dari warga yang terbantu, sebagian sisa kas (lihat 1.3) |

Alasan dipisah: pemain tetap bisa memperkuat diri walau kas desa habis untuk fasilitas, dan ada keputusan menarik: "uang kas dipakai buat upgrade atau buat insentif?"
*Alternatif lebih sederhana:* satu dompet saja.

### 1.2 Pemasukan (per hari)
| Sumber | Nilai | Catatan |
|---|---|---|
| Iuran warga (Kas) | 24 KK × Rp 2.000 × (Kepercayaan/100) | Kepercayaan 50 → Rp 24.000/hari |
| Tangkap maling (Dompet) | Rp 5.000 – 25.000 | Sesuai jenis maling (lihat §6) |
| Barang curian kembali (Dompet) | + Rp 5.000 | Bonus terima kasih pemilik rumah |
| Misi warga (Dompet) | Rp 5.000 – 20.000 | |
| Event berhasil (Kas) | Rp 10.000 – 50.000 | Banjir ditangani, kerja bakti, dll |
| Malam sempurna (Kas) | Rp 15.000 | 0 rumah kecurian |

### 1.3 Pengeluaran rutin
- **Honor ronda**: Rp 3.000 per hansip per shift (dipotong dari Kas tiap pagi). Kas kurang → hansip tidak dibayar → **stres +15**.
- **Insentif** (opsional): Rp 5.000/hansip → stres −10.
- **Bagi hasil** ❓: pemain bisa memindahkan sisa kas ke dompet, tapi warga bisa curiga (kepercayaan −3 per Rp 10.000).

### 1.4 Target kasar
Mode cerita (15 malam): total pemasukan sekitar **Rp 700.000 – 1.000.000**. Artinya pemain **tidak bisa membeli semuanya** dan harus memilih jalur upgrade.

---

## 2. Statistik dasar (dipakai semua sistem)
| Stat | Arti | Nilai awal Pak Hansip |
|---|---|---|
| **KEC** | Kecepatan jalan (px/detik) | 240 |
| **STA** | Stamina maks untuk lari | 100 |
| **CAHAYA** | Radius senter (px) | 256 |
| **TANGKAP** | Jarak tangkap (px) | 70 |
| **LELAH** | Laju kelelahan per jam ronda | 10/jam |
| **TAHAN** | Ketahanan stres (mengurangi kenaikan stres %) | 0% |
| **BATERAI** | Lama senter menyala (menit game) | 300 (senter redup setelah habis) |

Kenaikan stat dari perlengkapan dihitung **dijumlah**. Efek item penunjang dikalikan di akhir.

---

## 3. Perlengkapan Hansip
Setiap hansip (termasuk Pak Hansip) punya **6 slot**. Perlengkapan dibeli di **Toko Pak Darto** (buka siang hari) memakai **Dompet**. Perlengkapan permanen, bisa dipindah antar hansip lewat **Gudang Alat** di balai desa (perlu Balai Lv2).

Tingkat: **T1 Biasa → T2 Bagus → T3 Mantap → T4 Legendaris** (T4 hanya dari event/misi khusus).

### 3.1 Kepala
| Nama | T | Harga | Efek |
|---|---|---|---|
| Peci Hitam | 1 | awal | – |
| Topi Hansip Hijau | 2 | 15.000 | TAHAN +5% |
| Senter Kepala | 3 | 60.000 | CAHAYA +40 (menyala bersamaan dengan senter tangan) |
| Peci Pak Haji (hadiah misi) | 4 | – | TAHAN +15%, kepercayaan +1/malam |

### 3.2 Badan
| Nama | T | Harga | Efek |
|---|---|---|---|
| Kaos Oblong | 1 | awal | – |
| Seragam Hansip | 2 | 20.000 | LELAH −10%, warga lebih percaya (penyamar lebih mudah dikenali) |
| Jaket Parasut | 3 | 55.000 | LELAH −20%, kebal efek hujan/dingin |
| Seragam Linmas Resmi (babak 3) | 4 | – | LELAH −25%, TAHAN +10% |

### 3.3 Kaki
| Nama | T | Harga | Efek |
|---|---|---|---|
| Sandal Jepit | 1 | awal | – (kadang putus saat lari? ❓ komedi) |
| Sandal Gunung | 2 | 18.000 | KEC +15 |
| Sepatu Kets | 3 | 50.000 | KEC +30, STA +20 |
| Sepatu Lari Bekas Atlet | 4 | – | KEC +45, STA +30 |

### 3.4 Senter (alat utama)
| Nama | T | Harga | Efek |
|---|---|---|---|
| Senter Kecil | 1 | awal | CAHAYA 256, BATERAI 300 |
| Senter Kaleng Besar | 2 | 25.000 | CAHAYA +50, BATERAI 360 |
| Senter LED Cas | 3 | 70.000 | CAHAYA +100, BATERAI 600 |
| Senter Sorot Polisi | 4 | – | CAHAYA +140, sorot bisa membuat maling terpaku 1 detik |

### 3.5 Alat sekunder (tombol E saat jauh dari pos)
| Nama | T | Harga | Efek |
|---|---|---|---|
| (kosong) | – | – | – |
| Peluit | 1 | 10.000 | Maling dalam radius 150 berhenti 0,8 detik. Cooldown 10 detik |
| Sarung Penangkap | 2 | 30.000 | TANGKAP +25 |
| Pentungan Karet ❓ | 2 | 30.000 | TANGKAP +15, maling yang dikejar melambat ❓ (tetap ramah keluarga, tanpa darah) |
| Jaring Ikan | 3 | 65.000 | Lempar: maling di area terjerat 2 detik. 3x per malam |

### 3.6 Aksesori
| Nama | T | Harga | Efek |
|---|---|---|---|
| Jam Tangan | 1 | 12.000 | Menampilkan jam di HUD (tanpa ini jam hanya muncul saat kentongan/pos) ❓ |
| Radio HT | 2 | 45.000 | Melihat posisi hansip lain di peta, terima laporan maling dari mereka |
| Buku Catatan Ronda | 2 | 20.000 | Laporan pagi lebih detail, +5% bonus kas |
| Jimat Kakek ❓ | 4 | – | Kebal 1x efek "ketiduran" per malam (komedi) |

### 3.7 Set bonus (pakai 3 bagian set yang sama)
- **Set Hansip Teladan** (Topi Hansip + Seragam Hansip + Peluit): kepercayaan +2 setiap malam sempurna.
- **Set Pelari Kampung** (Sandal Gunung/Sepatu Kets + Jaket Parasut + Jam Tangan): STA regen +30%.

---

## 4. Pos Ronda — Level & Fasilitas

### 4.1 Level pos
Upgrade pakai **Kas Desa**, dikerjakan **1 siang** (pos tidak bisa dipakai malam itu ❓ atau tetap bisa).

| Lv | Nama | Biaya | Syarat | Kapasitas hansip | Slot fasilitas | Radius terang | Kentongan |
|---|---|---|---|---|---|---|---|
| 1 | Pos Bambu Reyot | awal | – | 2 | 1 | 160 | Radius 140, cooldown 20 dtk |
| 2 | Pos Papan | 40.000 | Malam ≥3 | 2 | 2 | 200 | Radius 180, cd 18 |
| 3 | Pos Permanen (tembok, atap genteng) | 110.000 | Malam ≥6, Kepercayaan ≥40 | 3 | 3 | 240 | Radius 250, cd 15 |
| 4 | Pos Siaga | 220.000 | Malam ≥9, Balai Lv3 | 4 | 4 | 280 | Radius 350, cd 12 |
| 5 | Markas Siskamling | 400.000 | Malam ≥12, Kepercayaan ≥70 | 5 | 5 | 320 | Seluruh kampung, cd 10 |

**Pos tambahan**: Pos 2 (Rp 80.000, butuh Balai Lv2), Pos 3 (Rp 150.000, butuh Balai Lv3). Pos baru mulai dari Lv1.

### 4.2 Fasilitas pos (dipasang di slot)
| Fasilitas | Biaya | Min Lv pos | Efek untuk hansip yang berjaga di pos ini |
|---|---|---|---|
| Termos Kopi | 10.000 | 1 | Peluang ketiduran −50% |
| Dipan Bambu | 15.000 | 1 | Kelelahan turun 5/jam saat diam di pos |
| Lampu Petromaks | 20.000 | 1 | Radius terang pos +60 |
| Papan Catur | 15.000 | 2 | Stres −3/jam saat berjaga di pos (malam sepi) |
| Kentongan Jati | 35.000 | 2 | Cooldown kentongan −5 dtk |
| Radio Transistor | 25.000 | 2 | Stres −5/jam, tapi radius dengar maling −20% ❓ (trade-off) |
| Kotak P3K | 20.000 | 3 | Hansip yang kelelahan > 80 pulih ke 60 sekali per malam |
| Kalender & Peta Kampung | 30.000 | 3 | Menampilkan rumah yang paling rawan malam ini |
| TV Tabung Kecil | 60.000 | 4 | Stres −8/jam, peluang ketiduran +10% (trade-off) |
| CCTV Bekas | 120.000 | 5 | Melihat area di sekitar 2 rumah pilihan dari mana saja |

---

## 5. Balai Desa — Level & Ruangan

### 5.1 Level balai
| Lv | Nama | Biaya (Kas) | Syarat | Maks hansip di tim | Slot ruangan | Bonus |
|---|---|---|---|---|---|---|
| 1 | Balai Sederhana | awal | – | 3 | 1 | Musyawarah dasar |
| 2 | Balai Renovasi | 75.000 | Malam ≥4 | 4 | 2 | Gudang alat terbuka (pindah perlengkapan), Pos 2 bisa dibangun |
| 3 | Balai Desa | 180.000 | Malam ≥7, Kepercayaan ≥50 | 6 | 3 | Iuran ×1,1; event kerja bakti terbuka; Pos 3 bisa dibangun |
| 4 | Balai Serbaguna | 320.000 | Malam ≥10 | 7 | 4 | Iuran ×1,2; event hajatan/lomba memberi kas lebih besar |
| 5 | Pusat Kegiatan Warga | 550.000 | Malam ≥13, Kepercayaan ≥75 | 8 | 5 | Iuran ×1,3; mogok massal tidak mungkin terjadi selama Kepercayaan ≥60 |

### 5.2 Ruangan (dipasang di slot)
| Ruangan | Biaya | Min Lv | Efek |
|---|---|---|---|
| Ruang Istirahat | 30.000 | 1 | Hansip libur: kelelahan pulih +50% |
| Dapur Umum | 35.000 | 1 | Semua hansip mulai ronda dengan STA penuh +20; jual "nasi kotak" ke warga saat event (+kas) |
| Gudang Alat | 25.000 | 2 | Simpan & pindah perlengkapan antar hansip; alat event (cangkul, pompa air) |
| Ruang Hiburan (TV + catur) | 45.000 | 2 | Stres hansip libur turun 2× lebih cepat |
| Toa / Pengeras Suara | 40.000 | 2 | Musyawarah: satu pilihan tambahan (kompromi); pengumuman: maling malam itu −10% |
| Mushola Kecil | 50.000 | 3 | TAHAN +10% semua hansip; event syukuran lebih murah |
| Kantor Kas | 60.000 | 3 | Iuran +10%; laporan keuangan; bisa simpan dana darurat |
| Pos Kesehatan | 80.000 | 4 | Hansip berstatus "Protes" bisa disembuhkan (stres −30) sekali per 3 hari |
| Ruang Pelatihan | 90.000 | 4 | Hansip naik **pangkat** (lihat 5.3) |

### 5.3 Pangkat hansip (butuh Ruang Pelatihan) ❓
Anggota → Senior → Kepala Regu. Setiap naik pangkat: biaya Rp 20.000 / Rp 50.000, efek KEC +10, TAHAN +10%, kemampuan pasif unik (misal Kepala Regu: hansip lain di dekatnya stres −2/jam).

---

## 6. Jenis maling & hadiah (ringkas, detail di GDD §7)
| Maling | Muncul mulai | Hadiah tangkap |
|---|---|---|
| Maling Jemuran | Malam 1 | 5.000 |
| Maling Ayam | Malam 3 | 8.000 |
| Maling Motor | Malam 5 | 15.000 |
| Maling Penyamar | Malam 7 | 15.000 (salah tangkap warga: kepercayaan −8) |
| Komplotan (3) | Malam 10 | 8.000/orang, bonus 10.000 kalau semua tertangkap |
| Bos Maling | Malam 15 | 100.000 |

---

## 7. Item Penunjang (habis pakai)
Dibeli di **Warung Bu Siti** sebelum ronda (layar persiapan malam) memakai **Dompet**.
- **Tas ronda** awal: 2 slot item. Bertambah jadi 3 (Pos Lv3) dan 4 (Pos Lv5).
- Item dipakai dengan tombol angka **1–4** saat ronda. Efek berlaku **hanya malam itu**.
- Stok terbatas per hari (biar tidak bisa borong). Beberapa item baru muncul setelah malam tertentu.

### 7.1 Stamina & kelelahan
| Item | Harga | Stok/hari | Buka | Efek |
|---|---|---|---|---|
| Kopi Hitam | 2.000 | 5 | Awal | STA regen +50% selama 60 menit game |
| Gorengan | 1.500 | 5 | Awal | STA langsung +40 |
| Kopi Tubruk Spesial | 5.000 | 2 | Malam 4 | STA tidak berkurang saat lari selama 30 menit game |
| Jamu Beras Kencur | 4.000 | 3 | Malam 3 | Kelelahan −20 |
| Balsem | 3.000 | 3 | Awal | Laju kelelahan −30% sepanjang malam |

### 7.2 Stres & tim
| Item | Harga | Stok/hari | Buka | Efek |
|---|---|---|---|---|
| Kacang Rebus | 3.000 | 3 | Awal | Stres −10 untuk semua hansip yang ada di pos |
| Martabak Manis | 12.000 | 1 | Malam 5 | Stres −20 semua hansip, kinerja +10% malam itu |
| Rokok? ❌ | – | – | – | Sengaja **tidak dimasukkan** (game ramah semua umur) |

### 7.3 Senter & penglihatan
| Item | Harga | Stok/hari | Buka | Efek |
|---|---|---|---|---|
| Baterai Cadangan | 3.000 | 4 | Awal | Isi ulang baterai senter penuh |
| Lampu Teplok | 4.000 | 3 | Malam 2 | Taruh lampu di titik gelap (radius 150) sampai subuh |
| Kembang Api Kecil ❓ | 6.000 | 2 | Malam 6 | Terangi area luas 5 detik; maling di area panik 1 detik |

### 7.4 Jebakan & pertahanan
| Item | Harga | Stok/hari | Buka | Efek |
|---|---|---|---|---|
| Kaleng Bekas Berisi Kerikil | 2.000 | 4 | Awal | Pasang di jalan: berbunyi saat maling lewat → tanda di peta |
| Gembok Besar | 6.000 | 2 | Malam 2 | Satu rumah pilihan tidak bisa dibobol malam ini |
| Tali Rafia | 3.000 | 3 | Malam 4 | Maling yang tertangkap diikat di tempat; hansip tidak perlu menggiring ❓ |
| Anjing Pinjaman Pak Kadus | 15.000 | 1 | Malam 8 | Menggonggong saat maling dekat rumah tertentu, maling kabur tanpa mencuri |
| Selebaran "Awas Maling!" | 5.000 | 1 | Malam 3 | Jumlah maling malam ini −15% |

### 7.5 Khusus event
| Item | Harga | Buka | Efek |
|---|---|---|---|
| Sekop & Karung Pasir | 8.000 | Event banjir pertama | Banjir selokan ditangani 2× lebih cepat |
| Genset Sewaan | 20.000 | Event mati listrik pertama | Lampu jalan di 1 perempatan tetap menyala |
| Payung/Jas Hujan | 4.000 | Malam hujan | Hilangkan penalti hujan (KEC −15%, lelah +20%) |

---

## 8. Alur belanja dalam satu hari
```
PAGI   Laporan: kepercayaan, iuran masuk (Kas), honor dibayar, bonus (Dompet)
SIANG  Balai Desa: jadwal, musyawarah/event, upgrade pos/balai (Kas)
       Toko Pak Darto: perlengkapan (Dompet)
SORE   Warung Bu Siti: item penunjang untuk tas ronda (Dompet)
MALAM  Ronda
```

## 9. Pertanyaan terbuka ❓
1. Dua dompet (Kas Desa + Dompet Pak Hansip) atau satu dompet?
2. Alat sekunder "Pentungan Karet": dimasukkan atau tidak (nuansa komedi santai)?
3. Upgrade pos membutuhkan waktu 1 siang dan pos tidak bisa dipakai malam itu?
4. Jam di HUD hanya muncul kalau punya Jam Tangan? (menambah tantangan, tapi bisa merepotkan)
5. Pangkat hansip dimasukkan di versi pertama, atau ditunda?
