# Hello Hansip — Daftar Aset Gambar (sesuai GDD v1.6)

> Gaya: pixel art top-down. **Tile 16×16**, karakter **16×24**, bangunan kelipatan 16, ikon UI 16×16 / 24×24, potret 48×48.
> **Malam tidak digambar ulang**: gelap & cahaya dibuat otomatis oleh Godot.
> Prioritas: **[MVP]** prototipe pertama · **[2]** tahap berikutnya · **[3]** belakangan.

## Cara menghemat kerja
1. **Palet terbatas** (±32 warna, contoh dari Lospec) supaya konsisten.
2. **Karakter berlapis** (badan, rambut, baju, topi terpisah) → ratusan kombinasi.
3. **3 arah jalan** saja (bawah, atas, samping; kiri = samping di-flip).
4. **Recolor**: satu bentuk rumah/kendaraan → banyak variasi warna.
5. **Autotile dual-grid**: ±16 tile per jenis jalan/air.
6. **Level bangunan bertahap**: level berikutnya = level sebelumnya + tambahan (atap, dinding), bukan gambar dari nol.
7. **Placeholder dulu** (kotak atau aset gratis CC0 dari Kenney.nl) sampai gameplay terasa seru.

---

## 1. Tile peta
| Aset | Jumlah | Prioritas |
|---|---|---|
| Tanah/rumput + 3 variasi | 4 | [MVP] |
| **Jalan tanah/berlumpur** (autotile) + overlay becek musim hujan | ±16 + 1 | [MVP] |
| **Jalan batu/makadam** (autotile) | ±16 | [2] |
| Selokan/got (autotile) + versi mampet/meluap | ±16 + 2 | [2] |
| Air empang/sungai (autotile, animasi 2–3 frame) | ±16 | [2] |
| Sawah + versi panen | 3 | [3] |
| Pagar bambu, pagar tembok, **pagar seng proyek** | 3 jenis × ±6 | [2] |
| Pohon (mangga, pisang, kelapa, bambu), semak | 6 | [MVP]: 2 |

## 2. Hunian
| Aset | Ukuran (tile) | Varian | Prioritas |
|---|---|---|---|
| 🏠 Rumah biasa | 3×3 | 3 bentuk × recolor | [MVP] |
| 🏡 Rumah 2 lantai | 3×4 | 2 | [2] |
| 🏘️ Kontrakan/kos petak | 5×3 | 2 | [3] |
| 🏢 Rusun desa | 6×5 | 1 | [3] |
| Overlay rumah kosong/rusak (krisis) | – | 1 | [3] |

## 3. Bangunan keamanan & desa
| Aset | Ukuran | Varian | Prioritas |
|---|---|---|---|
| **Balai desa Lv1–6** (dengan Posko Induk) | 4×3 → 8×5 | 6 | [MVP]: Lv1 |
| **Pos Kamling Lv1–5** (+ kentongan) | 2×2 → 4×3 | 5 | [MVP]: Lv1 |
| **Pos Sementara** (tenda) | 2×2 | 1 | [2] |
| Rumah hansip Lv1–4 | 2×2 / 3×3 | 4 | [2] |
| Gudang supply, mushola, lapangan voli | bervariasi | 3 | [2] |
| **Ruang Kontrol** (interior kecil/ikon) | – | 1 | [3] |

## 4. Usaha warga (11)
Warung kopi · warung makan · toko kelontong · pemancingan · food court · toko pakaian · bengkel motor · toko bangunan · apotek · konter pulsa · laundry. Ukuran 2×2 – 5×4. **[2]** untuk 3 usaha kecil, sisanya **[3]**.

## 5. Proyek pembangunan
| Aset | Jumlah | Prioritas |
|---|---|---|
| Tumpukan material: semen, besi, kayu, genteng, batu (jalan) | 5 | [2] |
| Perancah bambu + bangunan setengah jadi (overlay umum) | 2 | [2] |

## 6. Listrik, penerangan, pemantauan
| Aset | Jumlah | Prioritas |
|---|---|---|
| **Tiang listrik** + efek "diketuk" | 1 + 2 frame | [MVP] |
| Lampu jalan listrik | 1 | [MVP] |
| Lampu tenaga surya | 1 | [2] |
| Lampu teplok | 1 | [2] |
| **CCTV**: cukup **3 bentuk** untuk 6 kualitas (kotak analog, kubah IP/IR, PTZ) + CCTV solar | 4 | [2] |
| Perangkat: DVR+TV tabung, NVR+monitor, video wall | 3 | [2]–[3] |
| **Genset** kecil, sedang, besar (+ rumah genset), panel surya + baterai, jeriken solar | 6 | [2] |

## 7. Kendaraan (3 arah)
Sepeda onthel · motor bebek · motor trail · mobil siaga desa. Level 3 = tambahan **lampu sorot + sirine** (overlay). Recolor untuk banyak unit. **[2]–[3]**

## 8. Karakter (16×24, 3 arah)
Animasi dasar: diam (1–2 frame), jalan (4 frame), plus aksi khusus.
| Karakter | Aksi khusus | Prioritas |
|---|---|---|
| **Hansip** (modular) | ketuk tiang, lari, ngopi, ketiduran, tumbang | [MVP] |
| **Maling biasa** | mengendap, mencuri, kabur, tertangkap | [MVP] |
| Kepala Hansip (seragam + tanda pangkat) | – | [2] |
| Kades (modular, untuk kustomisasi) | jalan, pidato | [2] |
| Maling ayam (+ ayam), maling motor, penyamar, komplotan | sesuai jenis | [2]–[3] |
| **7 Maling Buronan**: Mas Jemur, Pak Kokok, Si Belut, Bu Topeng, Bang Semen, Kang Kabel, Juragan Gelap (+ 3 letnan) | ciri khas masing-masing | [3] |
| Warga NPC (hiasan), pengusaha, Pak Camat, Mbok Sum (pijat) | jalan | [3] |
| Hewan: kambing, ayam, kucing, anjing, ular | jalan/lari | [3] |

**Lapisan modular**: badan (3 warna kulit) · rambut/jilbab (±8) · kumis/jenggot (±4) · baju (batik, koko, kemeja dinas, seragam hansip, kaos: ±8) · celana/sarung (±4) · topi/peci (±6) · aksesori (±4).

## 9. Potret (48×48)
Kartu hansip, calon rekrut, Kepala Hansip, pengusaha, **foto buronan** (versi samar + jelas). Dibuat **modular** dari lapisan yang sama. **[2]**

## 10. UI & ikon
| Aset | Jumlah | Prioritas |
|---|---|---|
| Panel, tombol, tab, kartu (9-slice) | ±8 | [MVP] |
| **Ikon navigasi bawah** (Dispatch, Hansip, Kendaraan, Bangun, Keuangan, Misi, Warga & Usaha, Laporan, Pengaturan) | 9 | [MVP] |
| Ikon sumber daya (Anggaran Pembangunan, Kas Operasional, Kepercayaan, Keamanan, Kemakmuran) | 5 | [MVP] |
| **Bar Maling** (bingkai, isi, efek penuh/terkunci) + mini-bar per RT | 1 set | [MVP] |
| Ikon laporan (maling, banjir, kambing, ular, ribut, copet, anak hilang) | 7 | [MVP]: 3 |
| **Ikon peringatan prank** 🔴🟡🔵 | 3 | [MVP] |
| Ikon status hansip (capek, ngantuk, tumbang, stres, protes, mogok) | 6 | [MVP] |
| Ikon supply & healing (kopi, gorengan, catur, mancing, voli, nonton bola, karaoke, pijat) | 8 | [MVP]: 3 |
| Ikon tugas hansip (jaga pos, keliling, ketuk tiang, jaga monitor, jaga material, patroli usaha, isi solar) | 7 | [MVP]: 3 |
| Pip level ●○, centang syarat ✔/✘, gembok fitur terkunci | 4 | [MVP] |
| Penanda peta: laporan + timer, label hansip, rute patroli, radius pos | 4 | [MVP] |
| **Overlay Peta Keamanan** (hijau/kuning/merah) | 3 warna | [2] |
| Ikon trait (±12) | 12 | [2] |
| Trofi buronan, lencana pencapaian | ±10 | [3] |
| Logo "Hello Hansip", ikon aplikasi | 2 | [3] |
| Font pixel gratis (cek lisensi) | – | [MVP] |

## 11. Efek
Debu lari, "Zzz", tanda "!" dan "?", percikan banjir, kilat lampu padam, asap genset, confetti/kembang api event, "+Rp" melayang. ±10 animasi kecil. **[2]**

## 12. Dekorasi event
Tenda nikahan + kursi, panggung dangdut, lapak & bianglala pasar malam, umbul-umbul 17an, layar tancap/wayang. **[3]**

---

## Perkiraan jumlah
| Tahap | Jumlah sprite/tile |
|---|---|
| **MVP** | ±70–90 → 2–4 minggu kerja santai |
| Tahap 2 | ±+200 |
| Lengkap | ±500–700 (belum termasuk recolor & kombinasi modular) |

## Alat
Aseprite (berbayar) · LibreSprite / Pixelorama (gratis). Ekspor **spritesheet PNG**; di Godot: `AnimatedSprite2D` untuk karakter, `TileSet` + terrain untuk peta.

---

## Rincian per file
Daftar lengkap per file (206 baris: ukuran, frame, arah, varian, prioritas, nama file, kolom **Status** untuk dicentang) ada di **ASSET-RINCIAN.csv** (buka dengan Excel/Google Sheets, pemisah `;`).

## Aturan teknis gambar
- **Folder**: `assets/tiles`, `assets/buildings`, `assets/characters`, `assets/objects`, `assets/vehicles`, `assets/ui`, `assets/fx`, `assets/portraits`.
- **Nama file**: `kategori_nama_varian.png`, huruf kecil + garis bawah (contoh `bld_pos_lv1.png`, `chr_baju_seragam_hansip.png`).
- **Spritesheet karakter**: frame 16×24, **baris = arah** (1 bawah, 2 atas, 3 samping), **kolom = frame**. Semua layer modular (badan, baju, topi, dll.) wajib pakai layout yang sama persis supaya bisa ditumpuk.
- **Bangunan**: gaya top-down 3/4 → sprite lebih tinggi dari footprint (bagian atap/dinding menjulang). Titik pivot di tengah bawah footprint.
- **Lampu jendela malam**: gambar terpisah `*_lights.png` (hanya jendela kuning) → ditampilkan saat malam supaya rumah terlihat berpenghuni.
- **Bayangan**: elips gelap transparan terpisah, satu untuk semua karakter/pohon.
- **Outline** 1 px warna gelap (bukan hitam murni), **cahaya dari kiri atas**.
- **Ekspor**: PNG tanpa kompresi, tanpa anti-aliasing. Di Godot set filter **Nearest** (Project Settings → Rendering → Textures → Default Texture Filter).
- Yang **tidak perlu digambar**: kegelapan malam, cahaya lampu, lingkaran radius, overlay Peta Keamanan (semuanya dibuat Godot/shader).
