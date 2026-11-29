class_name Perk
extends RefCounted
## Perk = item/kemampuan pasif yang didapat dari event acak (pedagang keliling, kunjungan Pak Camat, hadiah warga).
## Tiap world (seed) memunculkan tawaran berbeda. Efek dijumlahkan GameState.efek(kunci) / pengali(kunci).
##
## Kunci efek (nilai = perubahan relatif, mis. -0.2 = 20% lebih kecil; kecuali disebut lain):
##   lelah, stres          laju kelelahan / stres hansip
##   tangkap               + peluang berhasil menindak (absolut, 0.02 = +2%)
##   kec_hansip            kecepatan hansip ke lokasi
##   bar, maling           laju Bar Maling / peluang maling datang
##   iuran, gaji, harga_supply, dana_desa, bumdes
##   kopi, gorengan, healing   kekuatan efek pemulihan
##   misi_hadiah, misi_kerja, sisir    hadiah misi / lama mengerjakan misi / lama menyisir area
##   lapor_cepat, radius   tunda laporan warga / luas area perkiraan
##   alarm_palsu, padam    peluang alarm palsu / mati listrik
##   massa_reda            kecepatan massa protes bubar
##   percaya_harian        + poin kepercayaan tiap pagi (absolut)
##   proposal              + peluang proposal Kabupaten disetujui (absolut)
##   xp                    + xp tambahan tiap keberhasilan (absolut)

## langka: 1 = biasa, 2 = jarang, 3 = langka (mempengaruhi peluang muncul & harga)
const DAFTAR: Dictionary = {
	"kopi_setarbal": {"nama": "Kopi Setarbal", "ikon": "kopi", "langka": 1, "efek": {"lelah": -0.2},
		"teks": "Kelelahan hansip naik 20% lebih lambat."},
	"gorengan_airfryer": {"nama": "Gorengan Air Fryer", "ikon": "gorengan", "langka": 1, "efek": {"tangkap": 0.02},
		"teks": "Peluang berhasil menindak masalah +2%."},
	"sandal_swallow": {"nama": "Sandal Anti Putus", "ikon": "cepat", "langka": 1, "efek": {"kec_hansip": 0.1},
		"teks": "Hansip 10% lebih cepat sampai lokasi."},
	"senter_led": {"nama": "Senter LED 1000 Watt", "ikon": "senter", "langka": 2, "efek": {"tangkap": 0.04},
		"teks": "Peluang berhasil menindak +4%. Maling silau!"},
	"peluit_emas": {"nama": "Peluit Emas", "ikon": "bintang", "langka": 2, "efek": {"bar": -0.08},
		"teks": "Bar Maling naik 8% lebih lambat."},
	"ht_bekas_ojol": {"nama": "HT Bekas Ojol", "ikon": "cepat", "langka": 1, "efek": {"sisir": -0.3},
		"teks": "Menyisir area perkiraan 30% lebih cepat."},
	"kentongan_petung": {"nama": "Kentongan Bambu Petung", "ikon": "bintang", "langka": 1, "efek": {"bar": -0.05, "percaya_harian": 0.3},
		"teks": "Bar Maling −5% dan kepercayaan +0,3 tiap pagi."},
	"sarung_wadimor": {"nama": "Sarung Anti Masuk Angin", "ikon": "hati", "langka": 1, "efek": {"stres": -0.15},
		"teks": "Stres hansip naik 15% lebih lambat."},
	"kasur_lipat": {"nama": "Kasur Lipat Pos Ronda", "ikon": "hati", "langka": 1, "efek": {"lelah": -0.1, "stres": -0.05},
		"teks": "Kelelahan −10% dan stres −5% lebih lambat."},
	"grup_wa_rt": {"nama": "Grup WA RT Aktif", "ikon": "seru", "langka": 1, "efek": {"lapor_cepat": -0.35},
		"teks": "Laporan warga datang 35% lebih cepat."},
	"peta_laminating": {"nama": "Peta Desa Laminating", "ikon": "seru", "langka": 1, "efek": {"radius": -0.35},
		"teks": "Area perkiraan laporan warga 35% lebih sempit."},
	"kucing_penjaga": {"nama": "Kucing Penjaga Genteng", "ikon": "hati", "langka": 1, "efek": {"alarm_palsu": -0.5},
		"teks": "Alarm palsu berkurang setengahnya (kucingnya sudah jinak)."},
	"papan_catur_magnet": {"nama": "Papan Catur Magnet", "ikon": "catur", "langka": 1, "efek": {"healing": 0.3},
		"teks": "Catur & healing lain 30% lebih ampuh."},
	"termos_jumbo": {"nama": "Termos Jumbo", "ikon": "kopi", "langka": 1, "efek": {"kopi": 0.5},
		"teks": "Kopi memulihkan kelelahan 50% lebih banyak."},
	"sambal_bu_siti": {"nama": "Sambal Bu Siti", "ikon": "gorengan", "langka": 1, "efek": {"gorengan": 0.5},
		"teks": "Gorengan memulihkan 50% lebih banyak."},
	"toa_masjid": {"nama": "Pengumuman Toa Masjid", "ikon": "seru", "langka": 2, "efek": {"percaya_harian": 0.8},
		"teks": "Kepercayaan warga +0,8 tiap pagi."},
	"iuran_qris": {"nama": "Iuran Pakai QRIS", "ikon": "uang", "langka": 1, "efek": {"iuran": 0.12},
		"teks": "Iuran warga +12% (bayarnya tinggal scan)."},
	"koperasi_hansip": {"nama": "Koperasi Hansip", "ikon": "uang", "langka": 2, "efek": {"gaji": -0.15},
		"teks": "Gaji hansip 15% lebih hemat."},
	"langganan_grosir": {"nama": "Langganan Grosir", "ikon": "uang", "langka": 1, "efek": {"harga_supply": -0.25},
		"teks": "Kopi, gorengan & minyak tanah 25% lebih murah."},
	"stempel_camat": {"nama": "Stempel Pak Camat", "ikon": "bintang", "langka": 2, "efek": {"dana_desa": 0.1},
		"teks": "Dana Desa bulanan +10%."},
	"template_proposal": {"nama": "Template Proposal Sakti", "ikon": "bintang", "langka": 1, "efek": {"proposal": 0.15},
		"teks": "Peluang proposal Kabupaten disetujui +15%."},
	"mentor_bumdes": {"nama": "Mentor BUMDes", "ikon": "uang", "langka": 2, "efek": {"bumdes": 0.25},
		"teks": "Setoran BUMDes +25%."},
	"genset_tetangga": {"nama": "Genset Pinjaman Tetangga", "ikon": "seru", "langka": 2, "efek": {"padam": -0.5},
		"teks": "Peluang mati listrik berkurang setengahnya."},
	"anjing_kampung": {"nama": "Anjing Kampung Galak", "ikon": "seru", "langka": 2, "efek": {"maling": -0.1},
		"teks": "Maling 10% lebih jarang datang. Guk!"},
	"jamu_kencur": {"nama": "Jamu Beras Kencur", "ikon": "hati", "langka": 2, "efek": {"lelah": -0.1, "stres": -0.1},
		"teks": "Kelelahan & stres naik 10% lebih lambat."},
	"sepatu_boots": {"nama": "Sepatu Boots Ronda", "ikon": "cepat", "langka": 1, "efek": {"misi_kerja": -0.2},
		"teks": "Misi Balai Desa dikerjakan 20% lebih cepat."},
	"nasi_kotak": {"nama": "Nasi Kotak Syukuran", "ikon": "uang", "langka": 1, "efek": {"misi_hadiah": 0.25},
		"teks": "Hadiah uang misi +25%."},
	"buku_silat": {"nama": "Buku Silat Warisan Kakek", "ikon": "bintang", "langka": 3, "efek": {"tangkap": 0.03, "xp": 1.0},
		"teks": "Peluang menindak +3% dan pengalaman hansip ×2."},
	"rompi_glow": {"nama": "Rompi Hansip Glow", "ikon": "senter", "langka": 2, "efek": {"maling": -0.05, "percaya_harian": 0.3},
		"teks": "Maling −5% dan kepercayaan +0,3 tiap pagi."},
	"megafon_merah": {"nama": "Megafon Merah", "ikon": "seru", "langka": 1, "efek": {"massa_reda": 0.6},
		"teks": "Massa protes bubar 60% lebih cepat."},
	"motor_modif": {"nama": "Knalpot Racing (Izin RT)", "ikon": "cepat", "langka": 3, "efek": {"kec_hansip": 0.2, "stres": -0.05},
		"teks": "Hansip 20% lebih cepat dan sedikit lebih bahagia."},
	"ayam_jago": {"nama": "Ayam Jago Alarm Subuh", "ikon": "bintang", "langka": 2, "efek": {"bar": -0.06, "lelah": -0.05},
		"teks": "Bar Maling −6% dan kelelahan −5% lebih lambat."},
}

## Harga dasar per kelangkaan (Anggaran Pembangunan) untuk tawaran pedagang.
const HARGA_LANGKA: Array[int] = [0, 60000, 120000, 220000]
## Peluang bobot muncul per kelangkaan.
const BOBOT_LANGKA: Array[float] = [0.0, 6.0, 3.0, 1.0]
## Ikon (dari aset yang ada) per jenis.
const IKON: Dictionary = {
	"kopi": "res://assets/ui/trait/upgrade_cepat.png", "gorengan": "res://assets/ui/trait/senang_hansip.png",
	"cepat": "res://assets/ui/trait/kecepatan_hansip.png", "senter": "res://assets/ui/trait/event.png",
	"bintang": "res://assets/ui/emote/star.png", "hati": "res://assets/ui/emote/heart.png",
	"seru": "res://assets/ui/emote/exclamation.png", "catur": "res://assets/ui/trait/senang_hansip.png",
	"uang": "res://assets/ui/trait/penghasilan.png",
}


static func tekstur_ikon(kunci: String) -> Texture2D:
	var path: String = IKON.get(DAFTAR[kunci]["ikon"], IKON["bintang"])
	var tex: Texture2D = load(path)
	if path.contains("/emote/"):   # strip 4 frame: ambil frame terakhir
		var a: AtlasTexture = AtlasTexture.new()
		a.atlas = tex
		a.region = Rect2(48, 0, 16, 16)
		return a
	return tex
