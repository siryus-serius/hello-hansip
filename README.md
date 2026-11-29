# Hello Hansip

Game top-down 2D tentang Pak Hansip yang ronda malam menjaga kampung. Dibuat dengan Godot 4 (diuji di 4.3).

## Cara menjalankan

1. Buka Godot 4, pilih **Import**, lalu pilih file `project.godot` di folder ini.
2. Tekan **F5** untuk main.

## Kontrol

| Tombol | Aksi |
|---|---|
| WASD / Panah | Jalan |
| Shift | Lari (menghabiskan stamina) |
| Spasi | Tangkap maling di dekatmu |
| E | Pukul kentongan (harus di dekat pos ronda) |
| R | Main lagi setelah game selesai |

## Aturan

- Ronda dimulai jam 22:00. Bertahan sampai 05:00 (sekitar 3,5 menit nyata) untuk menang.
- Maling datang dari tepi peta, mendekati rumah, lalu mencuri selama beberapa detik. Tanda **!** merah (atau panah di tepi layar) menunjukkan maling yang sedang beraksi.
- Kalau kamu mendekat, maling akan kabur. Kejar dengan Shift lalu tekan Spasi untuk menangkapnya. Maling yang tertangkap sambil membawa karung mengembalikan barang curian.
- Kentongan membuat semua maling lari dan menunda maling berikutnya, tapi harus menunggu 20 detik sebelum bisa dipukul lagi.
- Kalau 3 rumah kecurian, kampung kebobolan dan game berakhir.

## Struktur

```
project.godot
scenes/main.tscn      scene utama
scripts/main.gd       peta, lampu, spawn maling, HUD, aturan game
scripts/player.gd     gerak Pak Hansip, stamina, teriak
scripts/maling.gd     perilaku maling (mendekat, mencuri, kabur)
scripts/indicator.gd  penanda maling di HUD
```

Semua grafis masih digambar dengan kode (`_draw`), jadi mudah diganti sprite nanti.

## Ide pengembangan

- Sprite dan animasi Pak Hansip, maling, rumah
- Suara kentongan, jangkrik, anjing menggonggong
- Warga yang bisa diajak ngobrol, kopi di pos ronda untuk isi stamina
- Beberapa malam/level dengan peta berbeda
