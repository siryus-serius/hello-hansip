extends Node
## Status global desa: waktu, uang, RT & Bar Maling, hansip, supply, dispatch, pembangunan,
## rekrut, mati listrik (GDD §4, §6, §9, §24–§26).

signal waktu_berubah
signal kecepatan_berubah(kecepatan: int)
signal uang_berubah
signal hansip_berubah
signal kejadian(teks: String, bahaya: bool)
signal laporan_pagi(ringkasan: Dictionary)
signal laporan_baru(l: Laporan)
signal laporan_berubah
signal laporan_dikirim(l: Laporan)                  # hansip berangkat (dipakai Audio)
signal laporan_ditutup(l: Laporan, berhasil: bool)  # laporan selesai/gagal (dipakai Audio)
signal misi_baru(l: Laporan)                        # misi dari Balai Desa (HUD notif + Audio)
signal massa_berubah                                # jumlah warga protes di depan balai berubah (peta)
signal ketuk_tiang(jumlah: int)                     # kentongan tiang listrik tiap jam 00–04 (Audio)
signal wilayah_meluas                               # Balai naik level → area peta baru terbuka (desa.gd)
signal game_over(alasan: String)                    # kalah: kepercayaan habis (HUD menampilkan layar kalah)
signal tawaran_perk(tawaran: Dictionary)            # {sumber, judul, teks, perk: [kunci×3], gratis} → HUD popup
signal perk_berubah
signal bangunan_berubah
signal listrik_berubah(padam: bool)
signal rt_berubah                 # jumlah/wilayah RT berubah (status desa naik)
signal warga_berubah              # pengajuan pindah/usaha, daftar usaha
signal bonus_uang(pos: Vector2, jumlah: int)   # bonus dispatch berhasil (teks "+Rp" melayang di peta)

# --- Waktu (GDD §24) ---
const JAM_MULAI: float = 20.0            # sementara: dekat malam agar cepat dites
const JAM_MALAM_MULAI: int = 22
const JAM_MALAM_SELESAI: int = 5
const DETIK_PER_JAM_SIANG: float = 10.0
const DETIK_PER_JAM_MALAM: float = 40.0
const HARI_PER_BULAN: int = 10
const BULAN_PER_TAHUN: int = 12
const PILIHAN_KECEPATAN: Array[int] = [0, 1, 3, 8]   # jeda, normal, cepat, sangat cepat
## Wilayah desa yang terbuka per level Balai (indeks = level). Di luar ini berkabut: rumah & lampu belum terdaftar.
const WILAYAH_TERBUKA: Array[Rect2] = [
	Rect2(440, 260, 1520, 1080), Rect2(440, 260, 1520, 1080), Rect2(240, 140, 1920, 1320),
	Rect2(100, 60, 2200, 1480), Rect2(0, 0, 2400, 1600), Rect2(0, 0, 2400, 1600), Rect2(0, 0, 2400, 1600),
]
const JEDA_SAAT_LAPORAN_PAGI: bool = true

# --- RT & Bar Maling (GDD §4.2, §25) ---
const RT_WILAYAH: Array[Rect2] = [Rect2(0, 0, 1200, 1600), Rect2(1200, 0, 1200, 1600)]
# Pembagian RT saat desa tumbuh (GDD §18.2): jumlah RT → wilayah
const RT_PARTISI: Dictionary[int, Array] = {
	2: [Rect2(0, 0, 1200, 1600), Rect2(1200, 0, 1200, 1600)],
	4: [Rect2(0, 0, 1200, 800), Rect2(1200, 0, 1200, 800), Rect2(0, 800, 1200, 800), Rect2(1200, 800, 1200, 800)],
	6: [Rect2(0, 0, 800, 800), Rect2(800, 0, 800, 800), Rect2(1600, 0, 800, 800),
		Rect2(0, 800, 800, 800), Rect2(800, 800, 800, 800), Rect2(1600, 800, 800, 800)],
}
const JUMLAH_RT_STATUS: Array[int] = [2, 4, 6, 6]   # per indeks STATUS_URUT
const KK_ACUAN_BAR: float = 600.0                   # makin banyak KK, bar naik lebih cepat
const FAKTOR_KK_BAR: float = 0.4
const BAR_PER_USAHA: float = 0.5                    # usaha = target maling
const BAR_WARUNG_KOPI: float = -1.0                 # warung kopi ramai sampai malam

# --- Pertumbuhan desa (GDD §18.1, §21) ---
const KEMAKMURAN_MIN_PINDAH: float = 25.0
const KEAMANAN_MIN_PINDAH: float = 30.0
const PELUANG_PENGAJUAN_PINDAH: float = 0.7
const KK_PINDAH_MIN: int = 8
const KK_PINDAH_MAKS: int = 25
const PENGAJUAN_MAKS: int = 3
const HARI_PENGAJUAN_BERLAKU: int = 2
const HARI_RIWAYAT_KEAMANAN: int = 7
const KEAMANAN_AWAL: float = 60.0
const PENALTI_KEAMANAN_KECURIAN: float = 4.0
const BOBOT_BAR_KEAMANAN: float = 0.6
const JUMLAH_PINDAH_DANA: int = 100000
const SYARAT_USAHA_STATUS: Array[int] = [0, 0, 3, 5]

# --- Usaha warga (GDD §21): tingkat 0 Kecil, 1 Menengah, 2 Besar ---
const NAMA_TINGKAT_USAHA: Array[String] = ["Kecil", "Menengah", "Besar"]
const SYARAT_USAHA: Array[Vector2] = [Vector2(20, 30), Vector2(40, 50), Vector2(60, 65)]  # (kemakmuran, keamanan)
const TINGKAT_USAHA_BALAI: Array[int] = [-1, -1, 0, 1, 2, 2, 3]   # tingkat usaha maks per level balai
const JENIS_USAHA: Dictionary[String, Dictionary] = {
	"Warung Kopi": {"tingkat": 0, "retribusi": 1500, "efek": "Bar Maling RT −1/jam (ramai sampai malam)"},
	"Warung Makan": {"tingkat": 0, "retribusi": 1500, "efek": "Gorengan 30% lebih murah"},
	"Konter Pulsa": {"tingkat": 0, "retribusi": 1500, "efek": "Laporan warga masuk lebih cepat"},
	"Laundry": {"tingkat": 0, "retribusi": 1200, "efek": "Kemakmuran +"},
	"Toko Kelontong": {"tingkat": 1, "retribusi": 3000, "efek": "Kemakmuran ++"},
	"Pemancingan": {"tingkat": 1, "retribusi": 3000, "efek": "Healing mancing +20%"},
	"Bengkel Motor": {"tingkat": 1, "retribusi": 3000, "efek": "Perawatan kendaraan −50%"},
	"Apotek": {"tingkat": 1, "retribusi": 3000, "efek": "Hansip tumbang pulih lebih cepat"},
	"Toko Bangunan": {"tingkat": 2, "retribusi": 6000, "efek": "Biaya bangun −15%"},
	"Toko Pakaian": {"tingkat": 2, "retribusi": 6000, "efek": "Kepercayaan +0,2/hari"},
}
const PELUANG_PENGAJUAN_USAHA: float = 0.4
const KEPUASAN_AWAL: float = 70.0
const KEPUASAN_NAIK: float = 3.0
const KEPUASAN_TURUN: float = 10.0
const KEPUASAN_KECURIAN: float = 5.0
const DISKON_WARUNG_MAKAN: float = 0.7
const FAKTOR_KONTER_PULSA: float = 0.7
const DISKON_BENGKEL: float = 0.5
const PULIH_APOTEK: float = 15.0
const DISKON_TOKO_BANGUNAN: float = 0.85
const KEPERCAYAAN_TOKO_PAKAIAN: float = 0.2
const BONUS_PEMANCINGAN: float = 1.2

# --- CCTV & pemantauan (GDD §27) ---
const KUALITAS_CCTV: Dictionary[String, Dictionary] = {
	"Analog Bekas": {"jangkauan": 4, "akurasi": 0.5, "harga": 25000, "rawat": 300, "level": 3, "gelap": 0.5},
	"Analog": {"jangkauan": 5, "akurasi": 0.65, "harga": 40000, "rawat": 300, "level": 3, "gelap": 0.6},
	"IP HD": {"jangkauan": 6, "akurasi": 0.8, "harga": 80000, "rawat": 500, "level": 4, "gelap": 0.7},
}
const CCTV_MAKS: Array[int] = [0, 0, 0, 8, 16, 24, 50]
const UKURAN_TILE: float = 64.0
const JARAK_LAMPU_TERANG: float = 160.0
const BIAYA_DVR: int = 50000
const BIAYA_NVR: int = 150000
const KAMERA_PER_OPERATOR_DVR: int = 4
const KAMERA_PER_OPERATOR_NVR: int = 12
const JEDA_DVR: float = 15.0
const JEDA_NVR: float = 5.0
const LEVEL_DVR: int = 3
const LEVEL_NVR: int = 4

# --- Kendaraan (GDD §11) ---
const JENIS_KENDARAAN: Dictionary[String, Dictionary] = {
	"Onthel": {"bonus": 0.2, "harga": 15000, "rawat": 200, "level": 1},
	"Motor Bebek": {"bonus": 0.6, "harga": 120000, "rawat": 800, "level": 3},
	"Motor Trail": {"bonus": 0.7, "harga": 250000, "rawat": 1200, "level": 4},
}
const KENDARAAN_MAKS: Array[int] = [0, 2, 3, 5, 8, 12, 16]
const KENDARAAN_MAKS_JENIS: Dictionary[String, int] = {"Onthel": 6, "Motor Bebek": 4, "Motor Trail": 3}
const PENGEMBALIAN_JUAL: float = 0.5        # jual kendaraan: 50% harga kembali ke Anggaran Pembangunan
const PEMEGANG_UMUM: String = ""            # kendaraan dipakai siapa saja

# --- Genset & lampu surya (GDD §28, §20) ---
const JENIS_GENSET: Dictionary[String, Dictionary] = {
	"Genset Kecil": {"titik": 6, "harga": 80000, "level": 3, "manual": true},
	"Genset Sedang": {"titik": 15, "harga": 200000, "level": 4, "manual": true},
	"Panel Surya": {"titik": 8, "harga": 250000, "level": 4, "manual": false},
}
const GENSET_MAKS: Array[int] = [0, 0, 0, 1, 2, 3, 4]
const TITIK_POS: int = 2
const TITIK_CCTV: int = 1
const LAMA_NYALAKAN_GENSET: float = 5.0
const BIAYA_LAMPU_SURYA: int = 40000
const LEVEL_LAMPU_SURYA: int = 4

# --- Kepala Hansip (GDD §14.5): aura ke junior per poin stat ---
const KEPALA_AWAL: int = 1                    # Pak Darto
const AURA_STRES_PER_POIN: float = 0.03       # Kepemimpinan
const AURA_LELAH_PER_POIN: float = 0.02       # Ketahanan
const AURA_TAKTIK_PER_POIN: float = 0.03      # Taktik: efek tugas ke Bar
const AURA_LATIH_PER_POIN: float = 0.2        # Pelatihan: skill/hari
const AURA_WIBAWA_PER_POIN: float = 0.02      # Wibawa: Bar naik lebih lambat
const DETEKSI_PER_TAKTIK: float = 0.01
const SKILL_MAKS: int = 90
const STRES_AURA_SETENGAH: float = 70.0
const TRAIT_STRES: Dictionary[String, float] = {"Mantan Tentara": 0.10, "Galak": 0.15, "Tukang Ngomel": 0.05, "Bapak Kos": -0.15}
const BONUS_GALAK: float = 0.1
const BONUS_MELEK_TEKNOLOGI: float = 1.15
const BONUS_MANTAN_MALING: float = 1.1
const KEPERCAYAAN_MANTAN_MALING: float = -5.0
const AUTO_SALAH_DASAR: float = 0.5           # peluang auto dispatch salah pilih tanpa taktik
const AUTO_SALAH_PER_TAKTIK: float = 0.05
const BIAYA_GANTI_KEPALA: int = 30000
const STRES_GANTI_KEPALA: float = 10.0
const JEDA_GANTI_KEPALA: int = 30

# --- Korupsi & penyelidikan (GDD §14.6) ---
const BATAS_JUJUR: int = 60                   # di bawah ini kepala bisa korupsi
const FAKTOR_SERAKAH: float = 1.5
const FAKTOR_LOYAL: float = 0.5
const PELUANG_TANDA: float = 0.6              # tanda tersirat muncul di laporan pagi
const BIAYA_AUDIT: int = 20000
const JEDA_AUDIT: int = 5
const JUJUR_TURUN_TERSINGGUNG: int = 5
const STRES_TERSINGGUNG: float = 15.0
const PELUANG_JUNIOR_JUJUR: float = 0.65      # junior memberi petunjuk benar kalau ada korupsi
const PELUANG_JUNIOR_ASAL: float = 0.2        # junior salah sangka kalau bersih
const PELUANG_SIDAK_BONGKAR: float = 0.35
const PELUANG_BPD_BONGKAR: float = 0.35       # rapat bulanan membongkar korupsi yang dibiarkan
const PENALTI_BPD: float = -15.0
const KEPERCAYAAN_PECAT_KORUP: float = 5.0
const KEPERCAYAAN_PECAT_SALAH: float = -5.0
const STRES_PECAT_SALAH: float = 15.0
const PELUANG_JUNIOR_KELUAR: float = 0.3
const HARI_DENDAM: int = 14
const FAKTOR_DENDAM: float = 1.2
const TANDA_KORUPSI: Dictionary[String, String] = {
	"supply": "Hansip mengeluh tidak kebagian kopi, padahal stok baru dibeli…",
	"rawat": "Biaya perawatan pos naik lagi, tapi posnya tetap reyot.",
	"honor": "Beberapa hansip junior murung tanpa sebab jelas.",
	"pungli": "Pengusaha mengeluh sudah bayar 'uang keamanan', patroli tidak datang.",
}

# --- Evaluasi bulanan (nilai A–E ada di NILAI_EVALUASI): skandal korupsi memotong Dana Desa ---
const POTONG_DANA_SKANDAL: float = 0.5

# --- Healing & pangkat (GDD §6.2, §5) ---
const BIAYA_NAIK_PANGKAT: int = 20000
const LEVEL_SENIOR: int = 3
const BAR_AWAL: float = 20.0
const BAR_MALING_NAIK_PER_JAM: float = 8.0   # GDD 6 → disetel 8
const BAR_MALING_SISA_MALAM: float = 0.5
const PENALTI_TANPA_POS: float = 2.0         # bar/jam tambahan di RT tanpa pos (titik buta)
const REDAM_PER_LAMPU: float = 0.05          # tiap lampu menyala memperlambat kenaikan bar 5%
const REDAM_LAMPU_MAKS: float = 0.4          # GDD §20: lampu = bar naik 40% lebih lambat
const BOBOT_MALING_RT: float = 0.35          # pengali peluang maling per RT per 30 menit
const MENIT_CEK_MALING: int = 30
const DETEKSI_MAKS: float = 0.9
const KEPERCAYAAN_TANGKAP: float = 2.0
const KEPERCAYAAN_KECURIAN: float = -1.5
const STRES_KECURIAN: float = 1.5          # hanya hansip di RT kejadian
const KEPERCAYAAN_KETUK_PER_JAM: float = 0.15   # GDD §4.1: ketuk tiang bikin warga merasa aman
const KEPERCAYAAN_MALAM_AMAN: float = 2.0       # malam tanpa kecurian
const KEPERCAYAAN_SIMPATI: float = 0.5          # per hari, menarik kepercayaan pelan ke titik tengah
const KEPERCAYAAN_TENGAH: float = 50.0
const HADIAH_TANGKAP: int = 5000            # hadiah dasar maling yang tidak ada di HADIAH_MALING
# Bonus dispatch berhasil (masuk Kas Operasional)
const HADIAH_MALING: Dictionary[String, int] = {"Maling Jemuran": 5000, "Maling Ayam": 8000}
const BONUS_TEPAT_WAKTU: int = 3000
const BATAS_TEPAT_WAKTU: float = 0.5        # selesai saat sisa waktu masih ≥ 50%
const BONUS_PER_BERUNTUN: float = 0.1       # +10% per keberhasilan berturut-turut
const BERUNTUN_MAKS: int = 5                # maks +50%

# --- Dispatch (GDD §4.3–4.7) ---
const LAMA_MALING_MIN: float = 120.0       # menit game sejak maling datang sampai kabur
const LAMA_MALING_MAKS: float = 180.0
const LAPOR_WARGA_MIN: float = 30.0
const LAPOR_WARGA_MAKS: float = 120.0
const FAKTOR_LAPOR_LOBI: float = 0.7
const SISA_MINIMAL_LAPOR: float = 10.0
const RADIUS_PERKIRAAN: float = 140.0
const PENALTI_PERKIRAAN: float = 0.15
const LAMA_SISIR: float = 15.0
const KEC_HANSIP: float = 45.0             # px per menit game
const PELUANG_ALARM_PALSU: float = 0.06
# Misi Balai Desa (data per jenis di Laporan.MISI)
const PELUANG_MISI: float = 0.07             # per 30 menit game, siang & malam
const MISI_MAKS: int = 3                     # misi aktif sekaligus
const KEPERCAYAAN_MISI_GAGAL: float = -0.5   # misi kedaluwarsa / gagal (bisa ditimpa "gagal" per misi)
# Massa protes di depan Balai Desa: datang tiap misi gagal ("massa" per misi), menurunkan kepercayaan tiap jam.
const BAHASA_BAWAAN: String = "id"
const VERSI_SIMPANAN: int = 1
const SLOT_OTOMATIS: int = 0                  # disimpan otomatis tiap laporan pagi (05:00)
## Variabel GameState yang disimpan apa adanya. Yang berasal dari peta (rumah, lampu bawaan) dibangun ulang dari seed.
const KUNCI_SIMPAN: Array[String] = [
	"nama_desa", "level_balai", "hari", "menit", "anggaran_pembangunan", "kas_operasional", "kepercayaan",
	"jumlah_kk", "stok_kopi", "stok_gorengan", "stok_minyak", "hari_kas_minus", "biji_dunia", "massa_protes",
	"listrik_padam", "sisa_padam", "_jam_padam", "_durasi_padam", "_hari_padam_terakhir",
	"usaha", "pengajuan_pindah", "pengajuan_usaha", "cctv", "jumlah_dvr", "punya_nvr", "kendaraan", "genset",
	"_riwayat_keamanan", "_id_usaha", "_status_tercapai", "_malam",
	# Kepala Hansip, korupsi, evaluasi bulanan, peralatan dispatch, bonus beruntun
	"upgrade", "auto_dispatch", "korupsi_total", "korupsi_terbukti", "korupsi_tercatat", "hari_dendam",
	"hari_ganti_kepala_terakhir", "hari_audit_terakhir", "nilai_rapat_terakhir", "beruntun",
	"level_bumdes", "kecurian_bulan", "total_tertangkap", "total_kecurian", "perk_aktif", "level_jalan", "hari_iuran_sukarela", "hari_proposal", "hari_hasil_proposal", "sisa_cicilan",
]
## Properti RT yang disimpan (sisanya — rumah & lampu — dihitung ulang dari peta).
const KUNCI_RT: Array[String] = ["bar", "ada_pos", "level_pos", "posisi_pos", "teplok", "berdaya", "bar_sebelum_padam"]
const JAM_KENTONGAN_TERAKHIR: int = 4         # kentongan dipukul tiap jam 00..04
const KETUKAN_TENGAH_MALAM: int = 12          # jam 00:00 = 12 ketukan
const MASSA_MAKS: int = 24
const KEPERCAYAAN_PER_MASSA_JAM: float = -0.05   # per orang per jam
const MASSA_REDA_PER_JAM: float = 0.5            # bubar sendiri pelan-pelan
const MASSA_BUBAR_SUKSES: float = 1.0            # tiap misi berhasil, 1 orang pulang
const PELUANG_MALING_AYAM: float = 0.25

# --- Upgrade dispatch (GDD §4.8): indeks = level upgrade (0 = belum punya) ---
const UPGRADE_DISPATCH: Dictionary[String, Dictionary] = {
	"ht": {"nama": "Radio HT", "harga": [0, 40000, 90000, 180000], "balai": [0, 1, 2, 3],
		"efek": ["Waktu tanggap 8 mnt", "Tanggap 4 mnt", "Tanggap 2 mnt", "Tanggap 1 mnt"]},
	"peta": {"nama": "Peta Desa & Papan Rute di Posko", "harga": [0, 50000, 120000], "balai": [0, 2, 3],
		"efek": ["Area perkiraan 140 px, sisir 15 mnt", "Area 100 px, sisir 10 mnt", "Area 60 px, sisir 6 mnt"]},
	"kentongan": {"nama": "Kentongan Elektrik", "harga": [0, 60000], "balai": [0, 2],
		"efek": ["Belum punya", "Maling panik: peluang tangkap +10%"]},
	"telepon": {"nama": "Telepon Kabel Aduan Warga", "harga": [0, 120000], "balai": [0, 3],
		"efek": ["Belum punya", "Laporan warga 2× lebih cepat, warga lebih sering lapor, AUTO DISPATCH"]},
}
const WAKTU_TANGGAP: Array[float] = [8.0, 4.0, 2.0, 1.0]
const RADIUS_PERKIRAAN_LV: Array[float] = [140.0, 100.0, 60.0]
const LAMA_SISIR_LV: Array[float] = [15.0, 10.0, 6.0]
const BONUS_KENTONGAN: float = 0.1
const FAKTOR_TELEPON: float = 0.5
const BONUS_LAPOR_TELEPON: float = 0.15

# --- Mati listrik (GDD §4.2) ---
const JAM_CEK_PADAM: int = 17
const PELUANG_PADAM: float = 0.15          # per hari, kalau sudah lewat jeda
const JEDA_PADAM_HARI: int = 7             # maks 1× per minggu
const PELUANG_PENGUMUMAN: float = 0.5
const JAM_PADAM_PILIHAN: Array[int] = [22, 23, 0, 1, 2, 3]
const PADAM_MIN: float = 60.0
const PADAM_MAKS: float = 180.0
const LAMA_PASANG_TEPLOK: float = 10.0
const HARGA_MINYAK: int = 3000
const BAR_SETELAH_TEPLOK: float = 15.0     # bar RT = sebelum padam + ini saat teplok menyala
const BAR_SETELAH_PADAM: float = 10.0      # saat PLN pulih, bar tidak lebih dari sebelum padam + ini

# --- Ekonomi (GDD §9) ---
const IURAN_PER_KK: int = 500
const GAJI_HANSIP_PER_HARI: int = 2000
const LISTRIK_PER_LAMPU: int = 200
const PERAWATAN_HARIAN: int = 1000
const PERAWATAN_PER_POS: int = 500
const DANA_DESA_DASAR: int = 300000
# Evaluasi bulanan → pengali Dana Desa. Skor = 0,4 keamanan + 0,4 kepercayaan + 0,2 kemakmuran − kecurian bulan ini.
const NILAI_EVALUASI: Array = [[80.0, "A", 1.4], [65.0, "B", 1.15], [45.0, "C", 1.0], [30.0, "D", 0.8], [0.0, "E", 0.6]]
const PENALTI_EVALUASI_KECURIAN: float = 2.0   # per kecurian bulan ini
const PENALTI_EVALUASI_MAKS: float = 25.0
# BUMDes (pendapatan pasif ke Kas Operasional tiap 05:00, × (0,5 + kepercayaan/100))
const BUMDES: Array[Dictionary] = [
	{"nama": "Kios BUMDes", "biaya": 150000, "balai": 2, "hasil": 6000},
	{"nama": "Unit Simpan Pinjam", "biaya": 300000, "balai": 3, "hasil": 14000},
	{"nama": "Wisata Pemancingan", "biaya": 600000, "balai": 4, "hasil": 28000},
]
# Galang dana (aksi pemain, menu Keuangan)
const IURAN_SUKARELA_PER_KK: int = 400
const KEPERCAYAAN_IURAN_SUKARELA: float = -3.0
const JEDA_IURAN_SUKARELA: int = 5           # hari
const PROPOSAL_MIN: int = 100000
const PROPOSAL_MAKS: int = 250000
const TUNGGU_PROPOSAL: int = 3               # hari sampai ada jawaban
const JEDA_PROPOSAL: int = 10                # hari (sekali sebulan)
const PINJAMAN: int = 200000
const CICILAN: int = 25000
const LAMA_CICILAN: int = 10                 # hari (total kembali Rp 250.000)
# Perk (scripts/data/perk.gd): tawaran acak per world, dicek tiap hari jam JAM_TAWARAN.
const JAM_TAWARAN: int = 10
const PELUANG_TAWARAN: float = 0.45           # per hari
const PELUANG_CAMAT: float = 0.15             # tawaran gratis dari Pak Camat (bagian dari tawaran)
const KEPERCAYAAN_HADIAH_WARGA: float = 70.0  # warga memberi hadiah gratis kalau kepercayaan setinggi ini
const PELUANG_HADIAH_WARGA: float = 0.25
const JUMLAH_PILIHAN_PERK: int = 3
# Upgrade jalan (seluruh desa): bonus kecepatan hansip & kemakmuran.
const JALAN_LEVEL: Array[Dictionary] = [
	{"nama": "Jalan Tanah", "biaya": 0, "balai": 1, "kec": 0.0, "makmur": 0.0},
	{"nama": "Jalan Paving", "biaya": 200000, "balai": 2, "kec": 0.15, "makmur": 4.0},
	{"nama": "Jalan Aspal", "biaya": 500000, "balai": 3, "kec": 0.3, "makmur": 8.0},
]
const HARGA_KOPI: int = 2000
const HARGA_GORENGAN: int = 1500
const HARI_KAS_MINUS_PROTES: int = 3
const KEPERCAYAAN_KAS_MINUS: float = -5.0
const STRES_GAJI_TELAT: float = 15.0

# --- Balai & bangunan (GDD §26; indeks = level) ---
const STATUS_URUT: Array[String] = ["Tertinggal", "Berkembang", "Maju", "Mandiri"]
const HANSIP_MAKS: Array[int] = [0, 3, 6, 10, 16, 24, 40]
const POS_MAKS: Array[int] = [0, 1, 2, 4, 6, 8, 10]
const POS_LEVEL_MAKS: Array[int] = [0, 2, 2, 3, 4, 5, 5]
const LAMPU_MAKS: Array[int] = [0, 10, 15, 25, 40, 55, 80]
const BALAI_SYARAT_STATUS: Array[String] = ["", "Tertinggal", "Tertinggal", "Berkembang", "Maju", "Maju", "Mandiri"]
const BALAI_BIAYA: Array[int] = [0, 0, 150000, 400000, 900000, 1800000, 3500000]
const BALAI_LEVEL_MAKS: int = 4            # Lv5–6 (Ruang Kontrol, PTZ, mobil siaga, dst) menyusul
const BIAYA_POS_BARU: int = 100000
const BIAYA_UPGRADE_POS: Array[int] = [0, 0, 60000, 120000, 250000, 400000]
const KAPASITAS_POS: Array[int] = [0, 2, 3, 4, 5, 6]
const BONUS_LEVEL_POS: float = 0.25        # efek Jaga Pos +25% per level di atas 1
const BIAYA_LAMPU: int = 15000
const SYARAT_KK: Array[int] = [0, 250, 600, 1000]
const SYARAT_KEPERCAYAAN: Array[float] = [0.0, 50.0, 50.0, 75.0]

# --- Rekrut ---
const BIAYA_REKRUT: int = 20000
const JUMLAH_CALON: int = 3
const HARI_GANTI_CALON: int = 3
const BIAYA_PENGUMUMAN: int = 5000
const SKILL_CALON_MIN: int = 15
const SKILL_CALON_MAKS: int = 50
const NAMA_CALON: Array[String] = ["Mas Bayu", "Pak Slamet", "Bang Roni", "Kang Asep", "Pak Wiryo", "Mas Eko",
	"Cak Mamat", "Bang Ucok", "Pak Harto", "Mas Gilang", "Kang Dadang", "Pak Bejo", "Mas Tono", "Bang Jali"]
const POTRET_CALON: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9]
const LEMBAR_NPC: int = 15

# --- Hansip awal (GDD §25.6) ---
const HANSIP_AWAL: Array = [
	["Mas Joko", 35, "Cekatan", "catur", 3, 1],
	["Pak Darto", 45, "Tukang Tidur", "mancing", 7, 2],
	["Bang Udin", 25, "Jago Lobi Warga", "voli", 11, 4],
]

var nama_desa: String = "Desa Sukamaju"
var level_balai: int = 1

var hari: int = 1
var menit: float = JAM_MULAI * 60.0
var kecepatan: int = 1

var anggaran_pembangunan: int = 500000
var kas_operasional: int = 50000
var kepercayaan: float = 50.0
var jumlah_kk: int = 60
var stok_kopi: int = 6
var stok_gorengan: int = 6
var stok_minyak: int = 2
var hari_kas_minus: int = 0

var hansip: Array[Hansip] = []
var calon: Array[Hansip] = []
var rt: Array[RT] = []
var laporan_aktif: Array[Laporan] = []
var misi_aktif: Array[Laporan] = []        # misi Balai Desa (tugas == "misi"), tampil di tab Misi
var biji_dunia: int = 0                    # seed peta; acak tiap start, kunci dengan argumen --seed=N
var massa_protes: float = 0.0              # warga berkumpul di depan balai (dibulatkan ke bawah untuk tampil)
var level_bumdes: int = 0                  # 0 = belum ada, 1..BUMDES.size()
var kecurian_bulan: int = 0                # untuk evaluasi bulanan Dana Desa
var hari_iuran_sukarela: int = -100
var hari_proposal: int = -100
var hari_hasil_proposal: int = -1          # hari jawaban proposal keluar (-1 = tidak ada proposal)
var sisa_cicilan: int = 0                  # hari cicilan pinjaman tersisa
var total_tertangkap: int = 0              # statistik sepanjang permainan (layar kalah)
var total_kecurian: int = 0
var sudah_kalah: bool = false
var perk_aktif: Array[String] = []         # kunci Perk.DAFTAR yang dimiliki
var level_jalan: int = 0                   # indeks JALAN_LEVEL
var tutorial_diminta: bool = false         # diisi menu "Main Baru" kalau tutorial belum pernah selesai
var jumlah_lampu_awal: int = 0             # lampu bawaan peta (yang lebih dari ini = dibeli pemain, disimpan)
var _muatan: Dictionary = {}               # data simpanan yang menunggu diterapkan setelah peta dibangun
var lokasi_rumah: Array[Dictionary] = []   # {"pos", "tempat", "rt"}, diisi peta

var listrik_padam: bool = false
var sisa_padam: float = 0.0
var _jam_padam: int = -1                    # jadwal malam ini (-1 = tidak ada)
var _durasi_padam: float = 0.0
var _hari_padam_terakhir: int = -100

## Diisi peta: memasang sprite pos/lampu. Mengembalikan true kalau berhasil.
var penempat_pos: Callable
var penempat_lampu: Callable

var usaha: Array[Dictionary] = []              # {nama, tingkat, rt, pos, kepuasan}
var pengajuan_pindah: Array[Dictionary] = []   # {kk, sampai_hari}
var pengajuan_usaha: Array[Dictionary] = []    # {nama, tingkat, sampai_hari}
var cctv: Array[Dictionary] = []               # {kualitas, pos, rt}
var jumlah_dvr: int = 0
var punya_nvr: bool = false
var kendaraan: Array[Dictionary] = []          # {jenis, dipakai: bool}
var genset: Array[Dictionary] = []             # {jenis, nyala: bool}
var _riwayat_keamanan: Array[float] = []
var _id_usaha: int = 0
var upgrade: Dictionary[String, int] = {"ht": 0, "peta": 0, "kentongan": 0, "telepon": 0}

# Kepala Hansip & korupsi (GDD §14.5–14.6)
var kepala: Hansip = null
var korupsi_total: int = 0            # uang yang diselewengkan & belum ketahuan
var korupsi_terbukti: bool = false
var korupsi_tercatat: Array[String] = []   # jenis penyelewengan (untuk audit)
var hari_dendam: int = 0
var hari_ganti_kepala_terakhir: int = -100
var hari_audit_terakhir: int = -100
var sudah_tanya_hari_ini: bool = false
var sudah_sidak_malam_ini: bool = false
var nilai_rapat_terakhir: String = "-"
var auto_dispatch: bool = false
var beruntun: int = 0                 # keberhasilan dispatch/misi berturut-turut (bonus)
var _status_tercapai: int = 0
var _semua_lampu: Array[Dictionary] = []       # {pos, surya}

## Diisi peta: memasang tanda CCTV / usaha di peta.
var penempat_cctv: Callable
## Diisi peta: rute lewat jalan (asal, tujuan) -> PackedVector2Array.
var penentu_rute: Callable

var _malam: Dictionary = {}
var _maling_diam: Array[Dictionary] = []

# Pengaturan
var autosave_aktif: bool = true        # dimatikan oleh alat uji agar simpanan pemain tidak tertimpa


func _ready() -> void:
	TranslationServer.set_locale(String(Simpanan.ambil("bahasa", BAHASA_BAWAAN)))
	randomize()
	biji_dunia = randi() % 1000000
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			biji_dunia = int(arg.trim_prefix("--seed="))
		elif arg.begins_with("--bahasa="):   # uji: --bahasa=en (tidak disimpan)
			TranslationServer.set_locale(arg.trim_prefix("--bahasa="))
	print("Seed dunia: %d" % biji_dunia)
	_siapkan_awal()


## Isi awal desa baru: RT, hansip awal, calon rekrut.
func _siapkan_awal() -> void:
	for i in RT_WILAYAH.size():
		var r: RT = RT.new()
		r.nomor = i + 1
		r.wilayah = RT_WILAYAH[i]
		r.bar = BAR_AWAL
		rt.append(r)
	rt[0].ada_pos = true   # GDD §25.6: mulai dengan 1 Pos Kamling di RT 01
	rt[0].level_pos = 1
	for d in HANSIP_AWAL:
		var h: Hansip = Hansip.new()
		h.nama = d[0]
		h.skill = d[1]
		h.sifat = d[2]
		h.hobi = d[3]
		h.lembar_sprite = d[4]
		h.potret = d[5]
		h.kulit = randi_range(0, 2)
		h.acak_profil_kepala()
		hansip.append(h)
	hansip[1].tugas = Hansip.Tugas.KELILING
	hansip[2].tugas = Hansip.Tugas.KETUK_TIANG
	kepala = hansip[KEPALA_AWAL]
	_ganti_calon()
	_reset_malam()


# ---------------------------------------------------------------- game baru / simpan / muat

## Kembalikan semua variabel ke nilai awal (pakai instance segar script ini sebagai acuan nilai bawaan).
func _reset_semua() -> void:
	_exit_tree()
	var segar: Node = (get_script() as GDScript).new()
	for p in get_property_list():
		if p["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			set(p["name"], segar.get(p["name"]))
	segar.free()


## Dipanggil menu "Main Baru".
func mulai_baru(nama: String) -> void:
	_reset_semua()
	randomize()
	biji_dunia = randi() % 1000000
	nama_desa = nama
	_siapkan_awal()


func ke_simpanan() -> Dictionary:
	var d: Dictionary = {"versi": VERSI_SIMPANAN, "waktu": Time.get_datetime_string_from_system(false, true)}
	for k in KUNCI_SIMPAN:
		d[k] = get(k)
	d["hansip"] = hansip.map(func(h: Hansip) -> Dictionary: return _hansip_ke_dict(h))
	d["calon"] = calon.map(func(h: Hansip) -> Dictionary: return _hansip_ke_dict(h))
	var data_rt: Array = []
	for r in rt:
		var x: Dictionary = {}
		for k in KUNCI_RT:
			x[k] = r.get(k)
		data_rt.append(x)
	d["rt"] = data_rt
	# lampu bawaan peta (termasuk yang baru terdaftar saat wilayah meluas) dibangun ulang; simpan yang dibeli saja
	d["lampu_beli"] = _semua_lampu.filter(func(l: Dictionary) -> bool: return l.get("beli", false))
	d["kepala"] = hansip.find(kepala) if kepala else -1
	return d


func _hansip_ke_dict(h: Hansip) -> Dictionary:
	var x: Dictionary = {}
	for p in h.get_property_list():
		if p["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and not p["name"] in ["laporan", "rute", "kendaraan", "posisi"]:
			x[p["name"]] = h.get(p["name"])
	return x


func _dict_ke_hansip(x: Dictionary) -> Hansip:
	var h: Hansip = Hansip.new()
	for k: String in x:
		h.set(k, x[k])
	return h


func simpan_ke_slot(slot: int) -> bool:
	var ok: bool = Simpanan.simpan_game(slot, ke_simpanan())
	if slot != SLOT_OTOMATIS:
		kejadian.emit(tr("Game tersimpan di slot %d.") % slot if ok else tr("Gagal menyimpan game."), not ok)
	return ok


## Tahap 1 (di menu): baca slot, reset, pasang seed & nama. Tahap 2 terapkan_muatan() dipanggil peta.
func muat_dari_slot(slot: int) -> bool:
	var d: Dictionary = Simpanan.muat_game(slot)
	if d.is_empty():
		return false
	_reset_semua()
	_siapkan_awal()
	biji_dunia = int(d.get("biji_dunia", 0))
	nama_desa = String(d.get("nama_desa", nama_desa))
	_muatan = d
	return true


func ada_muatan() -> bool:
	return not _muatan.is_empty()


## Tahap 2: dipanggil desa.gd setelah rumah & lampu bawaan terdaftar dari seed.
## pasang_pos(pos) & pasang_lampu(pos, surya) memasang sprite di peta.
func terapkan_muatan(pasang_pos: Callable, pasang_lampu: Callable) -> void:
	var d: Dictionary = _muatan
	_muatan = {}
	jumlah_lampu_awal = _semua_lampu.size()
	var pos_bawaan: Vector2 = rt[0].posisi_pos   # pos RT 01 yang dipasang peta
	var data_rt: Array = d.get("rt", [])
	if data_rt.size() > rt.size():
		_bagi_rt(data_rt.size())
	for i in mini(data_rt.size(), rt.size()):
		for k: String in data_rt[i]:
			rt[i].set(k, data_rt[i][k])
		if rt[i].ada_pos and rt[i].posisi_pos.distance_to(pos_bawaan) > 1.0:
			pasang_pos.call(rt[i].posisi_pos)
	for k in KUNCI_SIMPAN:
		if not d.has(k) or k in ["biji_dunia", "nama_desa"]:
			continue
		var sekarang: Variant = get(k)
		if sekarang is Array:
			(sekarang as Array).assign(d[k])
		elif sekarang is Dictionary:
			(sekarang as Dictionary).assign(d[k])
		else:
			set(k, d[k])
	for l: Dictionary in d.get("lampu_beli", []):
		pasang_lampu.call(l["pos"], bool(l["surya"]))
		_semua_lampu.back()["beli"] = true
	for c in cctv:
		if penempat_cctv.is_valid():
			penempat_cctv.call(c["pos"], c["kualitas"])
	for k in kendaraan:
		k["dipakai"] = false
	hansip.clear()
	for x: Dictionary in d.get("hansip", []):
		hansip.append(_dict_ke_hansip(x))
	calon.clear()
	for x: Dictionary in d.get("calon", []):
		calon.append(_dict_ke_hansip(x))
	for h in hansip:
		h.rt = clampi(h.rt, 0, rt.size() - 1)
		h.posisi = rt[h.rt].pusat()
	var ik: int = int(d.get("kepala", -1))
	kepala = hansip[ik] if ik >= 0 and ik < hansip.size() else null
	_hitung_daya()
	kejadian.emit(tr("Selamat datang kembali di %s!") % nama_desa, false)
	for s: Signal in [waktu_berubah, uang_berubah, hansip_berubah, bangunan_berubah, rt_berubah, warga_berubah, laporan_berubah, massa_berubah]:
		s.emit()
	listrik_berubah.emit(listrik_padam)


## Putus referensi melingkar Hansip.laporan ↔ Laporan.dikirim (RefCounted) agar tidak bocor saat keluar.
func _exit_tree() -> void:
	for h in hansip:
		h.laporan = null
	for l in laporan_aktif + misi_aktif:
		l.dikirim.clear()
	laporan_aktif.clear()
	misi_aktif.clear()


func _process(delta: float) -> void:
	if kecepatan == 0:
		return
	var detik_per_jam: float = DETIK_PER_JAM_MALAM if is_malam() else DETIK_PER_JAM_SIANG
	var tambah: float = delta * float(kecepatan) * 60.0 / detik_per_jam
	var menit_lama: int = int(menit)
	if is_malam():
		for r in rt:
			if _rt_terkunci(r):
				r.bar = 100.0
			else:
				r.bar = clampf(r.bar + laju_bar(r) * tambah / 60.0, 0.0, 100.0)
	menit += tambah
	if menit >= 1440.0:
		menit -= 1440.0
		hari += 1
		menit_lama -= 1440
	var langkah: int = (floori(float(menit_lama) / MENIT_CEK_MALING) + 1) * MENIT_CEK_MALING
	while langkah <= int(menit):
		_tiap_setengah_jam(posmod(langkah, 1440))
		langkah += MENIT_CEK_MALING
	if listrik_padam:
		sisa_padam -= tambah
		if sisa_padam <= 0.0:
			_listrik_pulih()
	if not laporan_aktif.is_empty() or not _maling_diam.is_empty():
		_proses_dispatch(tambah)
	if not misi_aktif.is_empty():
		_proses_misi(tambah)
	waktu_berubah.emit()


# ---------------------------------------------------------------- info

func jam() -> int:
	return int(menit / 60.0)


func is_malam() -> bool:
	return is_malam_jam(jam())


func is_malam_jam(j: int) -> bool:
	return j >= JAM_MALAM_MULAI or j < JAM_MALAM_SELESAI


func teks_jam() -> String:
	return "%02d:%02d" % [jam(), int(menit) % 60]


func teks_tanggal() -> String:
	var h: int = hari - 1
	var hari_bulan: int = h % HARI_PER_BULAN + 1
	var bulan: int = (h / HARI_PER_BULAN) % BULAN_PER_TAHUN + 1
	var tahun: int = h / (HARI_PER_BULAN * BULAN_PER_TAHUN) + 1
	return tr("Hari %d · Bulan %d · Tahun %d") % [hari_bulan, bulan, tahun]


func set_kecepatan(k: int) -> void:
	if not PILIHAN_KECEPATAN.has(k) or k == kecepatan:
		return
	kecepatan = k
	kecepatan_berubah.emit(kecepatan)


## Status desa = pencapaian tertinggi (tidak turun lagi; desa yang memburuk tercermin di indeks & kepercayaan).
func indeks_status() -> int:
	for i in range(_status_tercapai + 1, STATUS_URUT.size()):
		if jumlah_kk >= SYARAT_KK[i] and kepercayaan >= SYARAT_KEPERCAYAAN[i] and jumlah_usaha_bumdes() >= SYARAT_USAHA_STATUS[i]:
			_status_tercapai = i
		else:
			break
	return _status_tercapai


func status_desa() -> String:
	return STATUS_URUT[indeks_status()]


## Syarat status berikutnya untuk ditampilkan: [[teks, terpenuhi], ...]
func syarat_status_berikutnya() -> Array:
	var n: int = indeks_status() + 1
	if n >= STATUS_URUT.size():
		return []
	return [
		[tr("%d KK (sekarang %d)") % [SYARAT_KK[n], jumlah_kk], jumlah_kk >= SYARAT_KK[n]],
		[tr("Kepercayaan %d (sekarang %d)") % [int(SYARAT_KEPERCAYAAN[n]), int(kepercayaan)], kepercayaan >= SYARAT_KEPERCAYAAN[n]],
		[tr("%d usaha/BUMDes (sekarang %d)") % [SYARAT_USAHA_STATUS[n], jumlah_usaha_bumdes()], jumlah_usaha_bumdes() >= SYARAT_USAHA_STATUS[n]],
	]


# ---------------------------------------------------------------- dana desa, BUMDes, galang dana

# ---------------------------------------------------------------- perk

## Jumlah efek perk yang dimiliki untuk satu kunci (lihat daftar kunci di perk.gd).
func efek(kunci: String) -> float:
	var total: float = 0.0
	for p in perk_aktif:
		total += float(Perk.DAFTAR.get(p, {}).get("efek", {}).get(kunci, 0.0))
	return total


## Pengali relatif: 1 + efek, minimal 0,1.
func pengali(kunci: String) -> float:
	return maxf(1.0 + efek(kunci), 0.1)


func punya_perk(kunci: String) -> bool:
	return perk_aktif.has(kunci)


func harga_perk(kunci: String) -> int:
	return Perk.HARGA_LANGKA[int(Perk.DAFTAR[kunci]["langka"])]


## Ambil perk dari tawaran. gratis = dari Pak Camat / hadiah warga.
func ambil_perk(kunci: String, gratis: bool) -> bool:
	if punya_perk(kunci) or not Perk.DAFTAR.has(kunci):
		return false
	if not gratis:
		var harga: int = harga_perk(kunci)
		if anggaran_pembangunan < harga:
			kejadian.emit(tr("Anggaran Pembangunan tidak cukup."), true)
			return false
		anggaran_pembangunan -= harga
	perk_aktif.append(kunci)
	kejadian.emit(tr("Perk baru: %s! %s") % [tr(Perk.DAFTAR[kunci]["nama"]), tr(Perk.DAFTAR[kunci]["teks"])], false)
	uang_berubah.emit()
	perk_berubah.emit()
	hansip_berubah.emit()
	return true


## Tiap hari jam JAM_TAWARAN: undian tawaran perk. Acak tapi tetap per world+hari (seed), jadi tiap world beda.
func _cek_tawaran_perk() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([biji_dunia, hari, "perk"])
	if rng.randf() >= PELUANG_TAWARAN:
		return
	var tersedia: Array[String] = []
	for k: String in Perk.DAFTAR:
		if not punya_perk(k):
			tersedia.append(k)
	if tersedia.is_empty():
		return
	var pilihan: Array[String] = []
	while pilihan.size() < mini(JUMLAH_PILIHAN_PERK, tersedia.size()):
		var total: float = 0.0
		for k in tersedia:
			total += Perk.BOBOT_LANGKA[int(Perk.DAFTAR[k]["langka"])]
		var undi: float = rng.randf() * total
		for k in tersedia:
			undi -= Perk.BOBOT_LANGKA[int(Perk.DAFTAR[k]["langka"])]
			if undi <= 0.0:
				pilihan.append(k)
				tersedia.erase(k)
				break
	var t: Dictionary = {"perk": pilihan, "gratis": false, "sumber": "pedagang",
		"judul": tr("Pedagang Keliling Mampir!"), "teks": tr("\"Barang bagus, Pak Kades! Khusus hari ini.\" Pilih satu (bayar pakai Anggaran Pembangunan).")}
	var r: float = rng.randf()
	if r < PELUANG_CAMAT:
		t.merge({"gratis": true, "sumber": "camat", "judul": tr("Kunjungan Pak Camat"),
			"teks": tr("Pak Camat terkesan dengan desamu. Pilih satu hadiah, gratis!")}, true)
	elif kepercayaan >= KEPERCAYAAN_HADIAH_WARGA and r < PELUANG_CAMAT + PELUANG_HADIAH_WARGA:
		t.merge({"gratis": true, "sumber": "warga", "judul": tr("Hadiah dari Warga"),
			"teks": tr("Warga patungan buat hansip karena kampung aman. Pilih satu, gratis!")}, true)
	tawaran_perk.emit(t)


# ---------------------------------------------------------------- jalan

func _pengali_jalan() -> float:
	return (1.0 + float(JALAN_LEVEL[level_jalan]["kec"])) * pengali("kec_hansip")


func upgrade_jalan() -> bool:
	if level_jalan + 1 >= JALAN_LEVEL.size():
		return false
	var n: Dictionary = JALAN_LEVEL[level_jalan + 1]
	if level_balai < int(n["balai"]):
		kejadian.emit(tr("%s butuh Balai Desa Lv%d.") % [tr(n["nama"]), int(n["balai"])], true)
		return false
	if anggaran_pembangunan < biaya(int(n["biaya"])):
		kejadian.emit(tr("Anggaran Pembangunan tidak cukup."), true)
		return false
	anggaran_pembangunan -= biaya(int(n["biaya"]))
	level_jalan += 1
	kejadian.emit(tr("Seluruh jalan desa jadi %s! Hansip lebih cepat, warga lebih makmur.") % tr(n["nama"]), false)
	uang_berubah.emit()
	bangunan_berubah.emit()
	return true


## Kondisi kalah: game berhenti, HUD menampilkan layar Game Over.
func kalah(alasan: String) -> void:
	if sudah_kalah:
		return
	sudah_kalah = true
	set_kecepatan(0)
	game_over.emit(alasan)


# ---------------------------------------------------------------- cheat (konsol uji, tombol `)

func cheat_naik_balai() -> void:
	if level_balai >= BALAI_LEVEL_MAKS:
		kejadian.emit(tr("Balai sudah level maksimal."), false)
		return
	level_balai += 1   # gratis, tanpa syarat
	kejadian.emit(tr("[Cheat] Balai Desa naik ke Lv%d.") % level_balai, false)
	uang_berubah.emit()
	bangunan_berubah.emit()
	hansip_berubah.emit()
	wilayah_meluas.emit()


func cheat_uang(kas: int, anggaran: int) -> void:
	kas_operasional += kas
	anggaran_pembangunan += anggaran
	uang_berubah.emit()


func cheat_kepercayaan(n: float) -> void:
	kepercayaan = clampf(kepercayaan + n, 0.0, 100.0)
	uang_berubah.emit()
	if kepercayaan <= 0.0:
		kalah(tr("Kepercayaan warga habis. Warga sepakat memberhentikan Pak Kades."))


func jumlah_usaha_bumdes() -> int:
	return usaha.size() + (1 if level_bumdes > 0 else 0)


func skor_evaluasi() -> float:
	var skor: float = 0.4 * indeks_keamanan() + 0.4 * kepercayaan + 0.2 * indeks_kemakmuran()
	skor -= minf(PENALTI_EVALUASI_KECURIAN * float(kecurian_bulan), PENALTI_EVALUASI_MAKS)
	return clampf(skor, 0.0, 100.0)


## [huruf, pengali] dari skor evaluasi saat ini.
func nilai_evaluasi() -> Array:
	var skor: float = skor_evaluasi()
	for n: Array in NILAI_EVALUASI:
		if skor >= float(n[0]):
			return [n[1], n[2]]
	return ["E", 0.6]


func perkiraan_dana_desa() -> int:
	return int(float(DANA_DESA_DASAR) * float(nilai_evaluasi()[1]) * pengali("dana_desa"))


func hasil_bumdes() -> int:
	if level_bumdes <= 0:
		return 0
	return int(float(BUMDES[level_bumdes - 1]["hasil"]) * (0.5 + kepercayaan / 100.0) * pengali("bumdes"))


func bangun_bumdes() -> bool:
	if level_bumdes >= BUMDES.size():
		return false
	var b: Dictionary = BUMDES[level_bumdes]
	if level_balai < int(b["balai"]):
		kejadian.emit(tr("%s butuh Balai Desa Lv%d.") % [tr(b["nama"]), int(b["balai"])], true)
		return false
	if anggaran_pembangunan < biaya(int(b["biaya"])):
		kejadian.emit(tr("Anggaran Pembangunan tidak cukup."), true)
		return false
	anggaran_pembangunan -= biaya(int(b["biaya"]))
	level_bumdes += 1
	kejadian.emit(tr("BUMDes berkembang: %s dibuka! Pendapatan harian bertambah.") % tr(b["nama"]), false)
	uang_berubah.emit()
	bangunan_berubah.emit()
	return true


func sisa_jeda_iuran() -> int:
	return maxi(hari_iuran_sukarela + JEDA_IURAN_SUKARELA - hari, 0)


func sisa_jeda_proposal() -> int:
	return maxi(hari_proposal + JEDA_PROPOSAL - hari, 0)


func hasil_iuran_sukarela() -> int:
	return int(float(jumlah_kk * IURAN_SUKARELA_PER_KK) * (0.5 + kepercayaan / 100.0))


func iuran_sukarela() -> bool:
	if sisa_jeda_iuran() > 0:
		return false
	var dapat: int = hasil_iuran_sukarela()
	hari_iuran_sukarela = hari
	kas_operasional += dapat
	kepercayaan = clampf(kepercayaan + KEPERCAYAAN_IURAN_SUKARELA, 0.0, 100.0)
	kejadian.emit(tr("Iuran sukarela terkumpul %s. Beberapa warga menggerutu (kepercayaan %d).") % [_rp(dapat), int(KEPERCAYAAN_IURAN_SUKARELA)], false)
	uang_berubah.emit()
	return true


func peluang_proposal() -> float:
	return clampf(0.15 + 0.005 * kepercayaan + 0.004 * indeks_keamanan() + efek("proposal"), 0.1, 0.95)


func ajukan_proposal() -> bool:
	if sisa_jeda_proposal() > 0 or hari_hasil_proposal >= 0:
		return false
	hari_proposal = hari
	hari_hasil_proposal = hari + TUNGGU_PROPOSAL
	kejadian.emit(tr("Proposal bantuan dikirim ke Kabupaten. Jawaban datang dalam %d hari.") % TUNGGU_PROPOSAL, false)
	uang_berubah.emit()
	return true


func pinjam_bank() -> bool:
	if sisa_cicilan > 0:
		return false
	kas_operasional += PINJAMAN
	sisa_cicilan = LAMA_CICILAN
	kejadian.emit(tr("Pinjaman %s cair! Cicilan %s per hari selama %d hari.") % [_rp(PINJAMAN), _rp(CICILAN), LAMA_CICILAN], false)
	uang_berubah.emit()
	return true


## Dipanggil tiap 05:00: BUMDes, cicilan, jawaban proposal, evaluasi bulanan + Dana Desa.
func _keuangan_harian(catatan: Array[String]) -> Dictionary:
	var hasil: Dictionary = {"bumdes": hasil_bumdes(), "dana_desa": 0, "nilai": ""}
	kas_operasional += int(hasil["bumdes"])
	if efek("percaya_harian") > 0.0:
		kepercayaan = clampf(kepercayaan + efek("percaya_harian"), 0.0, 100.0)
	if sisa_cicilan > 0:
		kas_operasional -= CICILAN
		sisa_cicilan -= 1
		catatan.append(tr("Cicilan bank %s dibayar (sisa %d hari).") % [_rp(CICILAN), sisa_cicilan])
	if hari_hasil_proposal >= 0 and hari >= hari_hasil_proposal:
		hari_hasil_proposal = -1
		if randf() < peluang_proposal():
			var dapat: int = int(snappedf(randf_range(PROPOSAL_MIN, PROPOSAL_MAKS), 10000.0))
			anggaran_pembangunan += dapat
			catatan.append(tr("Proposal DISETUJUI! Bantuan Kabupaten %s masuk ke Anggaran Pembangunan.") % _rp(dapat))
		else:
			catatan.append(tr("Proposal ditolak Kabupaten. Tingkatkan keamanan & kepercayaan, coba lagi bulan depan."))
	kecurian_bulan += int(_malam["kecurian"])
	if (hari - 1) % HARI_PER_BULAN == 0 and hari > 1:
		var nilai: Array = nilai_evaluasi()
		nilai_rapat_terakhir = str(nilai[0])
		catatan.append(tr("Evaluasi bulanan: nilai %s (Dana Desa ×%.2f).") % [nilai[0], float(nilai[1])])
		hasil["dana_desa"] = int(float(perkiraan_dana_desa()) * _bpd_periksa_korupsi(catatan))
		hasil["nilai"] = nilai[0]
		anggaran_pembangunan += int(hasil["dana_desa"])
		kecurian_bulan = 0
	return hasil


func indeks_keamanan() -> float:
	if _riwayat_keamanan.is_empty():
		return KEAMANAN_AWAL
	var total: float = 0.0
	for v in _riwayat_keamanan:
		total += v
	return total / float(_riwayat_keamanan.size())


## GDD §21: gabungan kepercayaan, jumlah KK, usaha, fasilitas (lampu, pos).
func indeks_kemakmuran() -> float:
	var nilai: float = 0.45 * kepercayaan + 0.25 * minf(float(jumlah_kk) / 10.0, 100.0)
	nilai += minf(5.0 * float(usaha.size()), 30.0) + minf(0.5 * float(jumlah_lampu()), 10.0) + 2.0 * float(jumlah_pos())
	nilai += float(JALAN_LEVEL[level_jalan]["makmur"])
	for u in usaha:
		if u["nama"] == "Laundry":
			nilai += 2.0
		elif u["nama"] == "Toko Kelontong":
			nilai += 4.0
	return clampf(nilai, 0.0, 100.0)


func punya_usaha(nama: String) -> bool:
	for u in usaha:
		if u["nama"] == nama:
			return true
	return false


func tingkat_usaha_maks() -> int:
	return TINGKAT_USAHA_BALAI[level_balai]


## Harga bangunan setelah diskon Toko Bangunan.
func biaya(n: int) -> int:
	return int(float(n) * (DISKON_TOKO_BANGUNAN if punya_usaha("Toko Bangunan") else 1.0))


func harga_gorengan() -> int:
	return int(float(HARGA_GORENGAN) * (DISKON_WARUNG_MAKAN if punya_usaha("Warung Makan") else 1.0))


func retribusi_harian() -> int:
	var total: int = 0
	for u in usaha:
		total += int(JENIS_USAHA[u["nama"]]["retribusi"])
	return total


func hansip_maks() -> int:
	return HANSIP_MAKS[level_balai]


func jumlah_pos() -> int:
	var n: int = 0
	for r in rt:
		if r.ada_pos:
			n += 1
	return n


func jumlah_lampu() -> int:
	return _semua_lampu.size()


func jumlah_lampu_listrik() -> int:
	var n: int = 0
	for r in rt:
		n += r.lampu.size()
	return n


func rt_di(p: Vector2) -> int:
	for i in rt.size():
		if rt[i].wilayah.has_point(p):
			return i
	return 0


func rt_terawan() -> RT:
	var terbaik: RT = rt[0]
	for r in rt:
		if r.bar > terbaik.bar:
			terbaik = r
	return terbaik


func bar_rata() -> float:
	var total: float = 0.0
	for r in rt:
		total += r.bar
	return total / float(rt.size())


func peluang_maling(r: RT) -> float:
	return (0.05 + 0.009 * r.bar) * pengali("maling")


## Pengali peluang per RT: total maling sedesa tidak berlipat saat RT dibagi, tapi naik dengan jumlah KK.
func bobot_maling_rt() -> float:
	return BOBOT_MALING_RT * 2.0 / float(rt.size()) * (0.8 + 0.4 * float(jumlah_kk) / KK_ACUAN_BAR)


## Kenaikan Bar Maling per jam di satu RT: dasar × kepadatan rumah × redaman lampu + penalti tanpa pos.
func laju_bar(r: RT) -> float:
	var rata: float = maxf(float(lokasi_rumah.size()) / float(rt.size()), 1.0)
	var padat: float = 0.5 + 0.5 * float(r.jumlah_rumah) / rata
	padat *= 1.0 - FAKTOR_KK_BAR * 0.5 + FAKTOR_KK_BAR * float(jumlah_kk) / KK_ACUAN_BAR
	var lampu_nyala: int = r.lampu_surya.size() + (r.lampu.size() if (not listrik_padam or r.berdaya) else 0)
	var redam: float = minf(REDAM_LAMPU_MAKS, REDAM_PER_LAMPU * float(lampu_nyala))
	var wibawa: float = AURA_WIBAWA_PER_POIN * float(stat_kepala("wibawa")) * aura_kekuatan() + (BONUS_GALAK if trait_kepala_aktif("Galak") else 0.0)
	var laju: float = BAR_MALING_NAIK_PER_JAM * padat * (1.0 - redam) * (1.0 - wibawa) + (0.0 if r.ada_pos else PENALTI_TANPA_POS)
	if hari_dendam > 0:
		laju *= FAKTOR_DENDAM
	var i: int = rt.find(r)
	for u in usaha:
		if u["rt"] == i:
			laju += BAR_PER_USAHA + (BAR_WARUNG_KOPI if u["nama"] == "Warung Kopi" else 0.0)
	return maxf(laju * pengali("bar"), 0.5)


func _rt_terkunci(r: RT) -> bool:
	return listrik_padam and not r.teplok and not r.berdaya


func kapasitas_pos(r: RT) -> int:
	return KAPASITAS_POS[r.level_pos] if r.ada_pos else 0


func jumlah_jaga_pos(r_index: int, kecuali: Hansip = null) -> int:
	var n: int = 0
	for h in hansip:
		if h != kecuali and h.rt == r_index and h.tugas == Hansip.Tugas.JAGA_POS:
			n += 1
	return n


func iuran_harian() -> int:
	return int(float(jumlah_kk * IURAN_PER_KK) * kepercayaan / 100.0 * pengali("iuran"))


func biaya_harian() -> Dictionary:
	var rawat: int = PERAWATAN_HARIAN + jumlah_pos() * PERAWATAN_PER_POS
	var faktor_bengkel: float = DISKON_BENGKEL if punya_usaha("Bengkel Motor") else 1.0
	for k in kendaraan:
		rawat += int(float(JENIS_KENDARAAN[k["jenis"]]["rawat"]) * faktor_bengkel)
	for c in cctv:
		rawat += int(KUALITAS_CCTV[c["kualitas"]]["rawat"])
	return {
		"gaji": int(float(hansip.size() * GAJI_HANSIP_PER_HARI) * pengali("gaji")),
		"listrik": jumlah_lampu_listrik() * LISTRIK_PER_LAMPU,
		"perawatan": rawat,
	}


func daftar_rumah(pos: Vector2, tempat: String) -> void:
	var i: int = rt_di(pos)
	lokasi_rumah.append({"pos": pos, "tempat": tempat, "rt": i})
	rt[i].jumlah_rumah += 1


func nama_tempat(rumah: Dictionary) -> String:
	return "%s, %s" % [rumah["tempat"], rt[int(rumah["rt"])].nama()]


func daftar_lampu(pos: Vector2, surya: bool = false) -> void:
	_semua_lampu.append({"pos": pos, "surya": surya})
	var r: RT = rt[rt_di(pos)]
	if surya:
		r.lampu_surya.append(pos)
	else:
		r.lampu.append(pos)


# ---------------------------------------------------------------- aksi pemain: hansip

func ganti_tugas(h: Hansip, t: Hansip.Tugas) -> bool:
	if t == Hansip.Tugas.JAGA_MONITOR and jumlah_dvr == 0 and not punya_nvr:
		kejadian.emit(tr("Belum ada perangkat pemantau (DVR/NVR, Balai Lv3+). Beli di menu Bangun."), true)
		hansip_berubah.emit()
		return false
	if t == Hansip.Tugas.JAGA_POS:
		var r: RT = rt[h.rt]
		if not r.ada_pos:
			kejadian.emit(tr("%s belum punya pos. Bangun pos dulu (menu Bangun).") % r.nama(), true)
			hansip_berubah.emit()
			return false
		if jumlah_jaga_pos(h.rt, h) >= kapasitas_pos(r):
			kejadian.emit(tr("Pos %s penuh (kapasitas %d). Upgrade pos untuk menambah.") % [r.nama(), kapasitas_pos(r)], true)
			hansip_berubah.emit()
			return false
	h.tugas = t
	hansip_berubah.emit()
	return true


func ganti_rt(h: Hansip, i: int) -> void:
	h.rt = clampi(i, 0, rt.size() - 1)
	if h.tugas == Hansip.Tugas.JAGA_POS and (not rt[h.rt].ada_pos or jumlah_jaga_pos(h.rt, h) >= kapasitas_pos(rt[h.rt])):
		h.tugas = Hansip.Tugas.KELILING
		kejadian.emit(tr("%s dipindah ke %s, tugasnya jadi Ronda Keliling.") % [h.nama, rt[h.rt].nama()], false)
	hansip_berubah.emit()


func beri_kopi(h: Hansip) -> bool:
	if stok_kopi <= 0 or h.sisa_mogok > 0:
		return false
	stok_kopi -= 1
	h.minum_kopi()
	hansip_berubah.emit()
	return true


func beri_gorengan(h: Hansip) -> bool:
	if stok_gorengan <= 0 or h.sisa_mogok > 0:
		return false
	stok_gorengan -= 1
	h.makan_gorengan()
	hansip_berubah.emit()
	return true


## GDD §9: Kas Operasional boleh disumbangkan ke Anggaran Pembangunan (tidak sebaliknya).
func pindah_dana(jumlah: int) -> bool:
	if kas_operasional < jumlah:
		kejadian.emit(tr("Kas Operasional tidak cukup untuk dipindah."), true)
		return false
	kas_operasional -= jumlah
	anggaran_pembangunan += jumlah
	kejadian.emit(tr("%s dipindah dari Kas Operasional ke Anggaran Pembangunan.") % _rp(jumlah), false)
	uang_berubah.emit()
	bangunan_berubah.emit()
	return true


func beli_supply(jenis: String, jumlah: int) -> bool:
	var harga_satuan: int = HARGA_KOPI
	if jenis == "gorengan":
		harga_satuan = harga_gorengan()
	elif jenis == "minyak":
		harga_satuan = HARGA_MINYAK
	var harga: int = int(float(harga_satuan * jumlah) * pengali("harga_supply"))
	if kas_operasional < harga:
		kejadian.emit(tr("Kas Operasional tidak cukup."), true)
		return false
	kas_operasional -= harga
	match jenis:
		"kopi":
			stok_kopi += jumlah
		"gorengan":
			stok_gorengan += jumlah
		_:
			stok_minyak += jumlah
	uang_berubah.emit()
	hansip_berubah.emit()
	return true


# ---------------------------------------------------------------- aksi pemain: rekrut

func _ganti_calon() -> void:
	calon.clear()
	var nama_terpakai: Array[String] = []
	for h in hansip:
		nama_terpakai.append(h.nama)
	var pool: Array[String] = []
	pool.assign(NAMA_CALON.filter(func(n: String) -> bool: return not nama_terpakai.has(n)))
	pool.shuffle()
	for i in mini(JUMLAH_CALON, pool.size()):
		var h: Hansip = Hansip.new()
		h.nama = pool[i]
		h.skill = randi_range(SKILL_CALON_MIN, SKILL_CALON_MAKS)
		h.sifat = Hansip.SIFAT.pick_random()
		h.hobi = Hansip.HOBI.pick_random()
		h.lembar_sprite = randi_range(1, LEMBAR_NPC)
		h.potret = POTRET_CALON.pick_random()
		h.acak_profil_kepala()
		h.kulit = randi_range(0, 2)
		h.tugas = Hansip.Tugas.KELILING
		calon.append(h)


func pasang_pengumuman() -> bool:
	if kas_operasional < BIAYA_PENGUMUMAN:
		kejadian.emit(tr("Kas Operasional tidak cukup untuk pengumuman."), true)
		return false
	kas_operasional -= BIAYA_PENGUMUMAN
	_ganti_calon()
	uang_berubah.emit()
	hansip_berubah.emit()
	return true


func rekrut(c: Hansip) -> bool:
	if hansip.size() >= hansip_maks():
		kejadian.emit(tr("Hansip sudah maksimal (%d). Upgrade Balai Desa.") % hansip_maks(), true)
		return false
	if kas_operasional < BIAYA_REKRUT:
		kejadian.emit(tr("Kas Operasional tidak cukup untuk rekrut."), true)
		return false
	kas_operasional -= BIAYA_REKRUT
	calon.erase(c)
	c.posisi = rt[0].pusat()
	hansip.append(c)
	kejadian.emit(tr("%s bergabung sebagai hansip!") % c.nama, false)
	uang_berubah.emit()
	hansip_berubah.emit()
	return true


# ---------------------------------------------------------------- aksi pemain: bangun

## Mengembalikan daftar syarat upgrade balai: [[teks, terpenuhi], ...]
func syarat_upgrade_balai() -> Array:
	if level_balai >= BALAI_LEVEL_MAKS:
		return []
	var target: int = level_balai + 1
	var status_perlu: String = BALAI_SYARAT_STATUS[target]
	return [
		[tr("Anggaran Pembangunan %s") % _rp(biaya(BALAI_BIAYA[target])), anggaran_pembangunan >= biaya(BALAI_BIAYA[target])],
		[tr("Status desa minimal %s (sekarang %s)") % [tr(status_perlu), tr(status_desa())], STATUS_URUT.find(status_desa()) >= STATUS_URUT.find(status_perlu)],
	]


func upgrade_balai() -> bool:
	var syarat: Array = syarat_upgrade_balai()
	if syarat.is_empty():
		return false
	for s: Array in syarat:
		if not s[1]:
			kejadian.emit(tr("Syarat upgrade balai belum terpenuhi."), true)
			return false
	anggaran_pembangunan -= biaya(BALAI_BIAYA[level_balai + 1])
	level_balai += 1
	kejadian.emit(tr("Balai Desa naik ke Lv%d! Hansip maks %d, pos maks %d.") % [level_balai, hansip_maks(), POS_MAKS[level_balai]], false)
	uang_berubah.emit()
	bangunan_berubah.emit()
	hansip_berubah.emit()
	if wilayah_terbuka(level_balai) != wilayah_terbuka(level_balai - 1):
		wilayah_meluas.emit()
	return true


func wilayah_terbuka(level: int = -1) -> Rect2:
	var lv: int = level_balai if level < 0 else level
	return WILAYAH_TERBUKA[clampi(lv, 0, WILAYAH_TERBUKA.size() - 1)]


func bangun_pos(i: int) -> bool:
	var r: RT = rt[i]
	if r.ada_pos or jumlah_pos() >= POS_MAKS[level_balai]:
		kejadian.emit(tr("Batas pos tercapai. Upgrade Balai Desa."), true)
		return false
	if anggaran_pembangunan < biaya(BIAYA_POS_BARU):
		kejadian.emit(tr("Anggaran Pembangunan tidak cukup."), true)
		return false
	if penempat_pos.is_valid() and not penempat_pos.call(i):
		kejadian.emit(tr("Tidak ada lahan untuk pos di %s.") % r.nama(), true)
		return false
	anggaran_pembangunan -= biaya(BIAYA_POS_BARU)
	r.ada_pos = true
	r.level_pos = 1
	kejadian.emit(tr("Pos Kamling %s berdiri!") % r.nama(), false)
	uang_berubah.emit()
	bangunan_berubah.emit()
	hansip_berubah.emit()
	return true


func upgrade_pos(i: int) -> bool:
	var r: RT = rt[i]
	if not r.ada_pos or r.level_pos >= POS_LEVEL_MAKS[level_balai]:
		kejadian.emit(tr("Level pos maksimal untuk Balai Lv%d.") % level_balai, true)
		return false
	var harga: int = biaya(BIAYA_UPGRADE_POS[r.level_pos + 1])
	if anggaran_pembangunan < harga:
		kejadian.emit(tr("Anggaran Pembangunan tidak cukup."), true)
		return false
	anggaran_pembangunan -= harga
	r.level_pos += 1
	kejadian.emit(tr("Pos %s naik ke Lv%d (kapasitas jaga %d).") % [r.nama(), r.level_pos, kapasitas_pos(r)], false)
	uang_berubah.emit()
	bangunan_berubah.emit()
	return true


## surya = lampu tenaga surya (Balai Lv4): tetap menyala saat mati listrik, tanpa biaya listrik.
func pasang_lampu(i: int, surya: bool = false) -> bool:
	if jumlah_lampu() >= LAMPU_MAKS[level_balai]:
		kejadian.emit(tr("Lampu jalan sudah maksimal (%d). Upgrade Balai Desa.") % LAMPU_MAKS[level_balai], true)
		return false
	if surya and level_balai < LEVEL_LAMPU_SURYA:
		return false
	var harga: int = biaya(BIAYA_LAMPU_SURYA if surya else BIAYA_LAMPU)
	if anggaran_pembangunan < harga:
		kejadian.emit(tr("Anggaran Pembangunan tidak cukup."), true)
		return false
	if penempat_lampu.is_valid() and not penempat_lampu.call(i, surya):
		kejadian.emit(tr("Tidak ada tempat untuk lampu baru di %s.") % rt[i].nama(), true)
		return false
	if penempat_lampu.is_valid() and not _semua_lampu.is_empty():
		_semua_lampu.back()["beli"] = true   # lampu yang baru dipasang peta; ditandai agar ikut tersimpan
	anggaran_pembangunan -= harga
	kejadian.emit((tr("Lampu surya baru menyala di %s.") if surya else tr("Lampu jalan baru menyala di %s.")) % rt[i].nama(), false)
	uang_berubah.emit()
	bangunan_berubah.emit()
	return true


# ---------------------------------------------------------------- simulasi per jam

func _tiap_setengah_jam(m: int) -> void:
	var j: int = m / 60
	var awal_jam: bool = m % 60 == 0
	_cek_misi(j)
	if kepercayaan <= 0.0:
		kalah(tr("Kepercayaan warga habis. Warga sepakat memberhentikan Pak Kades."))
		return
	if awal_jam:
		_jam_massa()
		_cek_kentongan(j)
		if j == JAM_TAWARAN:
			_cek_tawaran_perk()
	if awal_jam and j == JAM_CEK_PADAM:
		_jadwalkan_padam()
	if awal_jam and j == JAM_MALAM_MULAI:
		for r in rt:
			r.bar *= BAR_MALING_SISA_MALAM
		_reset_malam()
		kejadian.emit(tr("Ronda dimulai. Bar Maling tertinggi %s %d.") % [rt_terawan().nama(), int(rt_terawan().bar)], false)
	if awal_jam and j == _jam_padam and not listrik_padam:
		_mulai_padam()
	if awal_jam and j == JAM_MALAM_MULAI:
		return
	if awal_jam and (is_malam_jam(j) or j == JAM_MALAM_SELESAI):
		_jam_ronda()
	if awal_jam and j == JAM_MALAM_SELESAI:
		_tutup_hari()
		return
	if is_malam_jam(j):
		if randf() < PELUANG_ALARM_PALSU * pengali("alarm_palsu"):
			_buat_alarm_palsu()
		for i in rt.size():
			_cek_maling(i)


func _jam_ronda() -> void:
	for h in hansip:
		var sudah_tumbang: bool = h.tumbang
		var efek: float = h.jalani_jam_ronda()
		var r: RT = rt[h.rt]
		if h.tugas == Hansip.Tugas.KETUK_TIANG and efek < 0.0:
			kepercayaan = clampf(kepercayaan + KEPERCAYAAN_KETUK_PER_JAM, 0.0, 100.0)
		if h.tugas == Hansip.Tugas.JAGA_POS and r.ada_pos:
			efek *= 1.0 + BONUS_LEVEL_POS * float(r.level_pos - 1)
		if h != kepala:
			efek *= 1.0 + AURA_TAKTIK_PER_POIN * float(stat_kepala("taktik")) * aura_kekuatan()
		if not _rt_terkunci(r):
			r.bar = clampf(r.bar + efek, 0.0, 100.0)
		if h.bisa_ronda() or h.tumbang:
			_malam["ikut_ronda"][h] = true
		if h.tumbang and not sudah_tumbang:
			kejadian.emit(tr("%s tumbang kelelahan, pulang tidur.") % h.nama, true)
		elif h.ketiduran:
			kejadian.emit(tr("%s ketiduran saat %s.") % [h.nama, tr(Hansip.NAMA_TUGAS[h.tugas]).to_lower()], true)
	hansip_berubah.emit()


# ---------------------------------------------------------------- maling & laporan

## Maling datang ke satu rumah di RT ini. Ketahuan patroli RT itu (pasti), dilaporkan warga
## (lambat, perkiraan), atau tidak ketahuan (baru ketahuan pagi). GDD §4.3.
func _cek_maling(i: int) -> void:
	var r: RT = rt[i]
	if randf() >= peluang_maling(r) * bobot_maling_rt():
		return
	var rumah_rt: Array[Dictionary] = []
	rumah_rt.assign(lokasi_rumah.filter(func(d: Dictionary) -> bool: return d["rt"] == i))
	if rumah_rt.is_empty():
		return
	_malam["datang"] += 1
	var rumah: Dictionary = rumah_rt.pick_random()
	var jenis: String = Laporan.JENIS_MALING[1] if randf() < PELUANG_MALING_AYAM else Laporan.JENIS_MALING[0]
	var lama: float = randf_range(LAMA_MALING_MIN, LAMA_MALING_MAKS)
	var lolos: float = 1.0
	for h in hansip:
		if h.rt == i:
			lolos *= 1.0 - h.peluang_deteksi()
	if randf() < minf(1.0 - lolos, DETEKSI_MAKS):
		_buat_laporan(jenis, rumah, lama, Laporan.Sumber.PATROLI, false)
		return
	# CCTV (GDD §27): terekam kamera yang menjangkau rumah; terpantau operator → laporan setelah jeda perangkat.
	var terekam: int = _cek_cctv(rumah["pos"])
	if terekam == 2:
		_maling_diam.append({"jenis": jenis, "rumah": rumah, "sisa": lama, "lapor": jeda_pemantauan(), "cctv": true})
		return
	if terekam == 1:
		_malam["rekaman"] += 1
	var tunda: float = randf_range(LAPOR_WARGA_MIN, LAPOR_WARGA_MAKS) * pengali("lapor_cepat") * (FAKTOR_LAPOR_LOBI if _ada_sifat("Jago Lobi Warga") else 1.0)
	if punya_usaha("Konter Pulsa"):
		tunda *= FAKTOR_KONTER_PULSA
	if upgrade["telepon"] > 0:
		tunda *= FAKTOR_TELEPON
	var mau_lapor: bool = randf() < 0.3 + kepercayaan / 100.0 * 0.6 + (BONUS_LAPOR_TELEPON if upgrade["telepon"] > 0 else 0.0)
	_maling_diam.append({"jenis": jenis, "rumah": rumah, "sisa": lama, "lapor": tunda if mau_lapor else INF})


## 0 = tidak terekam, 1 = terekam saja (tanpa operator), 2 = terpantau langsung.
func _cek_cctv(p: Vector2) -> int:
	var terpantau: Array[int] = _kamera_terpantau()
	var hasil: int = 0
	for i in cctv.size():
		var c: Dictionary = cctv[i]
		var q: Dictionary = KUALITAS_CCTV[c["kualitas"]]
		if not _cctv_menyala(c) or p.distance_to(c["pos"]) > float(q["jangkauan"]) * UKURAN_TILE:
			continue
		var cahaya: float = 1.0 if _ada_lampu_dekat(c["pos"]) else float(q["gelap"])
		var akurasi: float = float(q["akurasi"]) * (BONUS_MELEK_TEKNOLOGI if trait_kepala_aktif("Melek Teknologi") else 1.0)
		if randf() >= akurasi * cahaya:
			continue
		if terpantau.has(i) and randf() < _faktor_operator_rata():
			return 2
		hasil = 1
	return hasil


func _cctv_menyala(c: Dictionary) -> bool:
	if not listrik_padam:
		return true
	var i: int = rt_di(c["pos"])
	return rt[i].berdaya


func _ada_lampu_dekat(p: Vector2) -> bool:
	for l in _semua_lampu:
		if p.distance_to(l["pos"]) <= JARAK_LAMPU_TERANG:
			return true
	return false


func operator_monitor() -> Array[Hansip]:
	var hasil: Array[Hansip] = []
	for h in hansip:
		if h.faktor_operator() > 0.0:
			hasil.append(h)
	return hasil


func _faktor_operator_rata() -> float:
	var ops: Array[Hansip] = operator_monitor()
	if ops.is_empty():
		return 0.0
	var total: float = 0.0
	for h in ops:
		total += h.faktor_operator()
	return total / float(ops.size())


## Kapasitas kamera yang bisa dipantau operator (GDD §27.3–27.4). Tanpa perangkat = 0 (hanya merekam).
func kapasitas_pantau() -> int:
	var ops: int = operator_monitor().size()
	if punya_nvr:
		return ops * KAMERA_PER_OPERATOR_NVR
	return mini(ops, jumlah_dvr) * KAMERA_PER_OPERATOR_DVR


func jeda_pemantauan() -> float:
	return JEDA_NVR if punya_nvr else JEDA_DVR


## Kamera yang terpantau: diprioritaskan di RT dengan Bar Maling tertinggi.
func _kamera_terpantau() -> Array[int]:
	var urut: Array[int] = []
	for i in cctv.size():
		urut.append(i)
	urut.sort_custom(func(a: int, b: int) -> bool: return rt[rt_di(cctv[a]["pos"])].bar > rt[rt_di(cctv[b]["pos"])].bar)
	return urut.slice(0, mini(kapasitas_pantau(), urut.size()))


func _ada_sifat(s: String) -> bool:
	for h in hansip:
		if h.sifat == s and h.bisa_ronda():
			return true
	return false


func _buat_laporan(jenis: String, rumah: Dictionary, sisa: float, sumber: Laporan.Sumber, palsu: bool) -> Laporan:
	var l: Laporan = Laporan.new()
	l.jenis = jenis
	l.lokasi = rumah["pos"]
	l.rt = rt_di(l.lokasi)
	l.rumah = rumah
	l.nama_tempat = "%s, %s" % [rumah["tempat"], rt[l.rt].nama()]
	l.sisa_menit = sisa
	l.waktu_awal = sisa
	l.sumber = sumber
	l.palsu = palsu
	if sumber == Laporan.Sumber.WARGA:
		l.radius_perkiraan = RADIUS_PERKIRAAN_LV[upgrade["peta"]] * pengali("radius")
		l.lokasi_tampil = l.lokasi + Vector2.from_angle(randf() * TAU) * randf_range(0.0, l.radius_perkiraan * 0.7)
	else:
		l.lokasi_tampil = l.lokasi
	laporan_aktif.append(l)
	kejadian.emit(tr("%s: %s di %s (%d mnt sebelum kabur)") % [l.teks_sumber(), tr(jenis), l.nama_tempat, int(sisa)], true)
	laporan_baru.emit(l)
	_auto_kirim(l)
	laporan_berubah.emit()
	return l


func _buat_alarm_palsu() -> void:
	if lokasi_rumah.is_empty():
		return
	_malam["palsu"] += 1
	_buat_laporan(Laporan.JENIS_MALING.pick_random(), lokasi_rumah.pick_random(), randf_range(LAMA_MALING_MIN, LAMA_MALING_MAKS), Laporan.Sumber.WARGA, true)


# ---------------------------------------------------------------- dispatch: aksi pemain

func eta(h: Hansip, l: Laporan) -> float:
	if h.laporan == l:
		return h.tunda_berangkat + _panjang_rute(h.posisi, h.rute) / kecepatan_hansip(h)
	return waktu_tanggap() + _panjang_rute(h.posisi, _rute_ke(h.posisi, l.lokasi_tampil)) / kecepatan_hansip(h)


## Menit bersiap sebelum hansip berangkat (komunikasi; dipercepat Radio HT).
func waktu_tanggap() -> float:
	return WAKTU_TANGGAP[upgrade["ht"]]


func bisa_auto_dispatch() -> bool:
	return upgrade["telepon"] > 0


func set_auto_dispatch(nyala: bool) -> void:
	auto_dispatch = nyala and bisa_auto_dispatch()
	kejadian.emit("Auto dispatch %s." % ("AKTIF: laporan langsung dikirim ke hansip terdekat" if auto_dispatch else "mati"), false)
	laporan_berubah.emit()


## Kirim satu hansip saran (tombol Dispatch di notifikasi). Mengembalikan hansip yang dikirim.
func kirim_cepat(l: Laporan) -> Hansip:
	var s: Hansip = saran(l)
	if s == null or l.status != Laporan.Status.MASUK:
		return null
	var d: Array[Hansip] = [s]
	kirim(l, d)
	return s


## Auto dispatch: kualitas pilihan tergantung Taktik Kepala Hansip (GDD §4.6) — taktik rendah kadang
## mengirim hansip yang bukan pilihan terbaik.
func _auto_kirim(l: Laporan) -> void:
	if not (auto_dispatch and bisa_auto_dispatch() and l.status == Laporan.Status.MASUK):
		return
	var taktik: float = float(stat_kepala("taktik")) * aura_kekuatan()
	if randf() < AUTO_SALAH_DASAR - AUTO_SALAH_PER_TAKTIK * taktik:
		var siap: Array[Hansip] = []
		for h in hansip:
			if h.bisa_dikirim():
				siap.append(h)
		if not siap.is_empty():
			var d: Array[Hansip] = [siap.pick_random()]
			kirim(l, d)
			kejadian.emit("Auto dispatch (kurang tepat): %s dikirim ke %s." % [d[0].nama, l.nama_tempat], false)
			return
	var s: Hansip = kirim_cepat(l)
	if s:
		kejadian.emit("Auto dispatch: %s dikirim ke %s." % [s.nama, l.nama_tempat], false)


func level_upgrade(id: String) -> int:
	return upgrade[id]


func beli_upgrade(id: String) -> bool:
	var d: Dictionary = UPGRADE_DISPATCH[id]
	var n: int = upgrade[id] + 1
	var harga_daftar: Array = d["harga"]
	if n >= harga_daftar.size():
		return false
	if level_balai < int(d["balai"][n]):
		kejadian.emit("%s Lv%d butuh Balai Lv%d." % [d["nama"], n, int(d["balai"][n])], true)
		return false
	var harga: int = biaya(int(harga_daftar[n]))
	if anggaran_pembangunan < harga:
		kejadian.emit("Anggaran Pembangunan tidak cukup.", true)
		return false
	anggaran_pembangunan -= harga
	upgrade[id] = n
	kejadian.emit("%s Lv%d: %s" % [d["nama"], n, d["efek"][n]], false)
	uang_berubah.emit()
	bangunan_berubah.emit()
	laporan_berubah.emit()
	return true


func _rute_ke(asal: Vector2, tujuan: Vector2) -> PackedVector2Array:
	if penentu_rute.is_valid():
		return penentu_rute.call(asal, tujuan)
	return PackedVector2Array([tujuan])


func _panjang_rute(asal: Vector2, rute: PackedVector2Array) -> float:
	var total: float = 0.0
	var p: Vector2 = asal
	for t in rute:
		total += p.distance_to(t)
		p = t
	return total


## Gerakkan hansip menyusuri rutenya sejauh `jarak`. true = sudah tiba.
func _maju(h: Hansip, jarak: float) -> bool:
	if h.tunda_berangkat > 0.0:
		# Masih bersiap (menerima kabar, ambil senter/kendaraan). Waktu tanggap dalam menit = jarak / kecepatan.
		var menit_ini: float = jarak / kecepatan_hansip(h)
		h.tunda_berangkat -= menit_ini
		if h.tunda_berangkat > 0.0:
			return false
		jarak = -h.tunda_berangkat * kecepatan_hansip(h)
		h.tunda_berangkat = 0.0
	while jarak > 0.0 and not h.rute.is_empty():
		var tujuan: Vector2 = h.rute[0]
		var d: float = h.posisi.distance_to(tujuan)
		if d <= jarak:
			h.posisi = tujuan
			h.rute.remove_at(0)
			jarak -= d
		else:
			h.posisi = h.posisi.move_toward(tujuan, jarak)
			jarak = 0.0
	return h.rute.is_empty()


## Kecepatan jalan/berkendara (GDD §11): kendaraan yang dipakai, atau kendaraan bebas terbaik.
func kecepatan_hansip(h: Hansip) -> float:
	var k: int = h.kendaraan if h.kendaraan >= 0 else kendaraan_untuk(h)
	if k < 0:
		return KEC_HANSIP * _pengali_jalan()
	return KEC_HANSIP * (1.0 + float(JENIS_KENDARAAN[kendaraan[k]["jenis"]]["bonus"])) * _pengali_jalan()


## Kendaraan yang akan dipakai hansip h saat dispatch: miliknya sendiri (kalau bebas), kalau tidak ada
## kendaraan Umum tercepat yang bebas. Kendaraan pribadi hansip lain tidak dipakai.
func kendaraan_untuk(h: Hansip) -> int:
	var terbaik: int = -1
	for i in kendaraan.size():
		var k: Dictionary = kendaraan[i]
		if k["dipakai"]:
			continue
		var pemegang: String = pemegang_kendaraan(i)
		if pemegang == h.nama:
			return i
		if pemegang != PEMEGANG_UMUM:
			continue
		if terbaik < 0 or JENIS_KENDARAAN[k["jenis"]]["bonus"] > JENIS_KENDARAAN[kendaraan[terbaik]["jenis"]]["bonus"]:
			terbaik = i
	return terbaik


## Nama pemegang kendaraan i; kosong (Umum) kalau belum diatur atau pemegangnya sudah keluar.
func pemegang_kendaraan(i: int) -> String:
	var nama: String = String(kendaraan[i].get("pemegang", PEMEGANG_UMUM))
	if nama == PEMEGANG_UMUM:
		return PEMEGANG_UMUM
	for h in hansip:
		if h.nama == nama:
			return nama
	return PEMEGANG_UMUM


## Kendaraan pribadi milik hansip h (-1 kalau tidak punya).
func kendaraan_milik(h: Hansip) -> int:
	for i in kendaraan.size():
		if pemegang_kendaraan(i) == h.nama:
			return i
	return -1


## Atur pemegang kendaraan i (nama hansip, atau kosong = Umum). Satu hansip maksimal satu kendaraan.
func atur_pemegang(i: int, nama: String) -> bool:
	if i < 0 or i >= kendaraan.size():
		return false
	if kendaraan[i]["dipakai"]:
		kejadian.emit(tr("Kendaraan sedang dipakai dispatch, atur setelah kembali."), true)
		return false
	if nama != PEMEGANG_UMUM:
		for j in kendaraan.size():
			if j != i and pemegang_kendaraan(j) == nama:
				kendaraan[j]["pemegang"] = PEMEGANG_UMUM   # lepas kendaraan lamanya
	kendaraan[i]["pemegang"] = nama
	bangunan_berubah.emit()
	hansip_berubah.emit()
	return true


func jumlah_kendaraan_jenis(jenis: String) -> int:
	var n: int = 0
	for k in kendaraan:
		if k["jenis"] == jenis:
			n += 1
	return n


## Jual kendaraan (tidak sedang dipakai): sebagian harga kembali ke Anggaran Pembangunan.
func jual_kendaraan(i: int) -> bool:
	if i < 0 or i >= kendaraan.size() or kendaraan[i]["dipakai"]:
		kejadian.emit(tr("Kendaraan sedang dipakai, tidak bisa dijual."), true)
		return false
	var jenis: String = kendaraan[i]["jenis"]
	var kembali: int = int(float(JENIS_KENDARAAN[jenis]["harga"]) * PENGEMBALIAN_JUAL)
	kendaraan.remove_at(i)
	for h in hansip:   # indeks unit yang sedang dipakai dispatch bergeser
		if h.kendaraan > i:
			h.kendaraan -= 1
	anggaran_pembangunan += kembali
	kejadian.emit(tr("%s dijual, %s kembali ke Anggaran Pembangunan.") % [jenis, _rp(kembali)], false)
	uang_berubah.emit()
	bangunan_berubah.emit()
	hansip_berubah.emit()
	return true


func nama_kendaraan(h: Hansip) -> String:
	return kendaraan[h.kendaraan]["jenis"] if h.kendaraan >= 0 else ""


func waktu_kerja(l: Laporan, jumlah_hansip: int = 0) -> float:
	if l.adalah_misi():
		var n: int = jumlah_hansip if jumlah_hansip > 0 else maxi(l.dikirim.size(), 1)
		return float(l.data_misi().get("kerja", 0.0)) / float(n) * pengali("misi_kerja")
	if l.tugas == "genset":
		return LAMA_NYALAKAN_GENSET
	if l.teplok():
		return LAMA_PASANG_TEPLOK
	return 0.0 if l.pasti() else LAMA_SISIR_LV[upgrade["peta"]] * pengali("sisir")


func peluang_berhasil(l: Laporan, daftar: Array[Hansip]) -> float:
	if daftar.is_empty():
		return 0.0
	if l.adalah_misi() and l.misi != "maling":
		return 1.0
	if l.tugas == "genset":
		return 1.0
	if l.teplok():
		return 1.0 if stok_minyak > 0 else 0.0
	var gagal: float = 1.0
	for h in daftar:
		gagal *= 1.0 - h.peluang_tangkap()
	var p: float = 1.0 - gagal
	if not l.pasti():
		p -= PENALTI_PERKIRAAN
	if upgrade["kentongan"] > 0:
		p += BONUS_KENTONGAN
	return clampf(p + efek("tangkap"), 0.02, 0.95)


func saran(l: Laporan) -> Hansip:
	var terbaik: Hansip = null
	var skor_terbaik: float = -INF
	for h in hansip:
		if not h.bisa_dikirim():
			continue
		var waktu: float = eta(h, l) + waktu_kerja(l)
		var skor: float = (0.0 if l.teplok() else h.peluang_tangkap() * 100.0) - waktu + (0.0 if waktu < l.sisa_menit else -1000.0)
		if h.rt == l.rt:
			skor += 10.0
		if skor > skor_terbaik:
			skor_terbaik = skor
			terbaik = h
	return terbaik


func kirim(l: Laporan, daftar: Array[Hansip]) -> void:
	if l.status != Laporan.Status.MASUK or daftar.is_empty():
		return
	for h in daftar:
		if h.bisa_dikirim():
			h.laporan = l
			l.dikirim.append(h)
			h.kendaraan = kendaraan_untuk(h)
			if h.kendaraan >= 0:
				kendaraan[h.kendaraan]["dipakai"] = true
			h.rute = _rute_ke(h.posisi, l.lokasi_tampil)
			h.tunda_berangkat = waktu_tanggap()
	if l.dikirim.is_empty():
		return
	l.status = Laporan.Status.MENUJU
	var nama: PackedStringArray = PackedStringArray()
	for h in l.dikirim:
		nama.append(h.nama + (" (%s)" % tr(nama_kendaraan(h)) if h.kendaraan >= 0 else ""))
	kejadian.emit(tr("%s berangkat ke %s.") % [", ".join(nama), l.nama_tempat], false)
	laporan_dikirim.emit(l)
	laporan_berubah.emit()
	hansip_berubah.emit()


func abaikan(l: Laporan) -> void:
	if l.status != Laporan.Status.MASUK:
		return
	if l.adalah_misi():
		misi_aktif.erase(l)
		kejadian.emit(tr("Misi %s (%s) diabaikan.") % [tr(l.jenis), l.nama_tempat], false)
		laporan_berubah.emit()
		return
	laporan_aktif.erase(l)
	if not l.palsu and not l.teplok():
		_maling_diam.append({"jenis": l.jenis, "rumah": l.rumah, "sisa": l.sisa_menit, "lapor": INF})
	laporan_berubah.emit()


# ---------------------------------------------------------------- dispatch: simulasi

func _proses_dispatch(m: float) -> void:
	for i in range(_maling_diam.size() - 1, -1, -1):
		var d: Dictionary = _maling_diam[i]
		d["sisa"] -= m
		d["lapor"] -= m
		if d["sisa"] <= 0.0:
			_maling_diam.remove_at(i)
			_malam["tanpa_laporan"] += 1
			_kecurian(int((d["rumah"] as Dictionary).get("rt", -1)))
		elif d["lapor"] <= 0.0:
			_maling_diam.remove_at(i)
			if d["sisa"] > SISA_MINIMAL_LAPOR:
				_buat_laporan(d["jenis"], d["rumah"], d["sisa"], Laporan.Sumber.CCTV if d.get("cctv", false) else Laporan.Sumber.WARGA, false)
	var berubah: bool = false
	for l in laporan_aktif.duplicate():
		if l.teplok():
			l.sisa_menit = sisa_padam
		else:
			l.sisa_menit -= m
		match l.status:
			Laporan.Status.MASUK:
				if l.sisa_menit <= 0.0:
					_tutup_laporan(l, false, tr("Tidak ada yang datang, maling kabur.") if not l.palsu else tr("Laporan kedaluwarsa."))
					berubah = true
			Laporan.Status.MENUJU:
				var tiba: bool = false
				for h in l.dikirim:
					tiba = _maju(h, kecepatan_hansip(h) * m) or tiba
				if tiba:
					if waktu_kerja(l) <= 0.0:
						_selesaikan(l)
					else:
						l.status = Laporan.Status.SISIR
						l.sisa_sisir = waktu_kerja(l)
					berubah = true
				elif l.sisa_menit <= 0.0 and not l.palsu:
					_tutup_laporan(l, false, tr("Terlambat, maling sudah kabur."))
					berubah = true
			Laporan.Status.SISIR:
				l.sisa_sisir -= m
				if not l.teplok():
					for h in l.dikirim:
						h.posisi = h.posisi.move_toward(l.lokasi, KEC_HANSIP * m * 0.5)
				if l.sisa_sisir <= 0.0:
					_selesaikan(l)
					berubah = true
				elif l.sisa_menit <= 0.0 and not l.palsu:
					_tutup_laporan(l, false, tr("Maling kabur saat area disisir."))
					berubah = true
	if berubah:
		laporan_berubah.emit()
		hansip_berubah.emit()


func _selesaikan(l: Laporan) -> void:
	if l.tugas == "genset":
		for g in genset:
			if JENIS_GENSET[g["jenis"]]["manual"]:
				g["nyala"] = true
		_hitung_daya()
		_tutup_laporan(l, true, tr("Genset menyala! RT berdaya: %s.") % _daftar_rt_berdaya())
		listrik_berubah.emit(true)
		return
	if l.teplok():
		if stok_minyak > 0:
			stok_minyak -= 1
			rt[l.rt].teplok = true
			rt[l.rt].bar = minf(rt[l.rt].bar_sebelum_padam + BAR_SETELAH_TEPLOK, 100.0)
			_tutup_laporan(l, true, tr("Teplok menyala, Bar Maling %s tidak terkunci lagi.") % rt[l.rt].nama())
			listrik_berubah.emit(true)
		else:
			_tutup_laporan(l, false, tr("Minyak tanah habis! Beli di menu Keuangan."))
		return
	if l.palsu:
		_tutup_laporan(l, true, Laporan.ALARM_PALSU.pick_random())
		return
	var berhasil: bool = randf() < peluang_berhasil(l, l.dikirim)
	_tutup_laporan(l, berhasil, tr("Maling tertangkap! Barang kembali.") if berhasil else tr("Maling lolos saat dikejar."))


func _tutup_laporan(l: Laporan, berhasil: bool, teks: String, diam: bool = false) -> void:
	l.hasil = teks
	l.status = Laporan.Status.SELESAI if berhasil else Laporan.Status.GAGAL
	laporan_aktif.erase(l)
	var nyata: bool = not l.palsu and not l.teplok()
	for h in l.dikirim:
		h.selesai_dispatch(nyata and berhasil, nyata and not berhasil)
		if h.kendaraan >= 0 and h.kendaraan < kendaraan.size():
			kendaraan[h.kendaraan]["dipakai"] = false
		h.kendaraan = -1
		h.rute.clear()
		if berhasil:
			h.tambah_xp(1 + int(efek("xp")))
	if nyata and berhasil:
		_malam["tertangkap"] += 1
		total_tertangkap += 1
		kepercayaan = clampf(kepercayaan + KEPERCAYAAN_TANGKAP, 0.0, 100.0)
		teks += _beri_bonus(l, int(HADIAH_MALING.get(l.jenis, HADIAH_TANGKAP)))
		uang_berubah.emit()
	elif nyata:
		beruntun = 0
		_kecurian(l.rt)
	if not diam:
		var judul: String = tr(l.jenis) if nyata or l.teplok() else tr("Laporan warga")
		kejadian.emit(tr("%s (%s): %s") % [judul, l.nama_tempat, teks], nyata and not berhasil)
		laporan_ditutup.emit(l, berhasil)


## Bonus uang dispatch/misi berhasil (REFERENSI-UI §1 toast): hadiah dasar + Tepat Waktu (selesai sebelum
## separuh waktu habis) × Beruntun (+10% per keberhasilan berturut-turut, maks +50%). Masuk Kas Operasional.
## Mengembalikan rincian untuk teks kejadian, mis. " (+Rp 9.900: tepat waktu, beruntun ×1,1)".
func _beri_bonus(l: Laporan, dasar: int) -> String:
	var cepat: bool = l.waktu_awal > 0.0 and l.sisa_menit >= l.waktu_awal * BATAS_TEPAT_WAKTU
	var kali: float = 1.0 + BONUS_PER_BERUNTUN * float(mini(beruntun, BERUNTUN_MAKS))
	var total: int = int(float(dasar + (BONUS_TEPAT_WAKTU if cepat else 0)) * kali)
	beruntun += 1
	if total <= 0:
		return ""
	kas_operasional += total
	_malam["bonus"] = int(_malam.get("bonus", 0)) + total
	bonus_uang.emit(l.lokasi, total)
	var rincian: PackedStringArray = PackedStringArray()
	if cepat:
		rincian.append(tr("tepat waktu"))
	if kali > 1.0:
		rincian.append(tr("beruntun ×%s") % String.num(kali, 1).replace(".", ","))
	return " (+%s%s)" % [_rp(total), (": " + ", ".join(rincian)) if not rincian.is_empty() else ""]


func _kecurian(rt_index: int) -> void:
	total_kecurian += 1
	_malam["kecurian"] += 1
	kepercayaan = clampf(kepercayaan + KEPERCAYAAN_KECURIAN, 0.0, 100.0)
	for h in hansip:
		if h.bisa_ronda() and (rt_index < 0 or h.rt == rt_index):
			h.tambah_stres(STRES_KECURIAN)
	for u in usaha:
		if u["rt"] == rt_index:
			u["kepuasan"] = maxf(float(u["kepuasan"]) - KEPUASAN_KECURIAN, 0.0)
	uang_berubah.emit()


func _akhiri_dispatch_malam() -> void:
	for l in laporan_aktif.duplicate():
		_tutup_laporan(l, false, tr("Subuh tiba, laporan ditutup."), l.teplok())
	for d in _maling_diam:
		_malam["tanpa_laporan"] += 1
		_kecurian(int((d["rumah"] as Dictionary).get("rt", -1)))
	_maling_diam.clear()
	laporan_berubah.emit()


# ---------------------------------------------------------------- misi Balai Desa

## Tiap 30 menit: peluang muncul 1 misi, jenis diundi menurut bobot (Laporan.MISI) dan jam.
func _cek_misi(j: int) -> void:
	if misi_aktif.size() >= MISI_MAKS or lokasi_rumah.is_empty() or randf() >= PELUANG_MISI:
		return
	var pilihan: Array[String] = []
	var total: float = 0.0
	for k: String in Laporan.MISI:
		if _jam_cocok(j, Laporan.MISI[k]["jam"]):
			pilihan.append(k)
			total += float(Laporan.MISI[k]["bobot"])
	var undi: float = randf() * total
	for k in pilihan:
		undi -= float(Laporan.MISI[k]["bobot"])
		if undi <= 0.0:
			buat_misi(k)
			return


func _jam_cocok(j: int, rentang: Array) -> bool:
	var a: int = rentang[0]
	var b: int = rentang[1]
	return (j >= a and j < b) if a < b else (j >= a or j < b)


## Buat misi di rumah acak (yang belum punya misi). Publik agar bisa dipanggil uji / event.
func buat_misi(kunci: String) -> Laporan:
	if not Laporan.MISI.has(kunci) or lokasi_rumah.is_empty():
		return null
	var rumah: Dictionary = lokasi_rumah.pick_random()
	for _i in 10:
		var dipakai: bool = false
		for m in misi_aktif:
			if m.rumah == rumah:
				dipakai = true
		if not dipakai:
			break
		rumah = lokasi_rumah.pick_random()
	var data: Dictionary = Laporan.MISI[kunci]
	var l: Laporan = Laporan.new()
	l.tugas = "misi"
	l.misi = kunci
	l.jenis = data["nama"]
	l.lokasi = rumah["pos"]
	l.lokasi_tampil = l.lokasi
	l.rt = rt_di(l.lokasi)
	l.rumah = rumah
	l.nama_tempat = "%s, %s" % [rumah["tempat"], rt[l.rt].nama()]
	l.sisa_menit = data["batas"]
	l.waktu_awal = l.sisa_menit
	l.sumber = Laporan.Sumber.WARGA
	misi_aktif.append(l)
	kejadian.emit(tr("Misi dari Balai Desa: %s di %s.") % [tr(l.jenis), l.nama_tempat], false)
	misi_baru.emit(l)
	laporan_berubah.emit()
	return l


func _proses_misi(m: float) -> void:
	var berubah: bool = false
	for l in misi_aktif.duplicate():
		l.sisa_menit -= m
		match l.status:
			Laporan.Status.MASUK:
				if l.sisa_menit <= 0.0:
					_tutup_misi(l, false, tr("Tidak ada hansip yang datang, warga kecewa."))
					berubah = true
			Laporan.Status.MENUJU:
				var tiba: bool = false
				for h in l.dikirim:
					tiba = _maju(h, kecepatan_hansip(h) * m) or tiba
				if tiba:
					l.status = Laporan.Status.SISIR
					l.sisa_sisir = waktu_kerja(l)
					berubah = true
				elif l.sisa_menit <= 0.0:
					_tutup_misi(l, false, tr("Hansip terlambat datang."))
					berubah = true
			Laporan.Status.SISIR:
				# Sudah dikerjakan: batas waktu tidak berlaku lagi, tinggal selesai.
				l.sisa_sisir -= m
				if l.sisa_sisir <= 0.0:
					_selesaikan_misi(l)
					berubah = true
	if berubah:
		laporan_berubah.emit()
		hansip_berubah.emit()


func _selesaikan_misi(l: Laporan) -> void:
	match l.misi:
		"maling":
			var ok: bool = randf() < peluang_berhasil(l, l.dikirim)
			_tutup_misi(l, ok, tr("Maling tertangkap basah!") if ok else tr("Maling keburu kabur lewat kebun."))
		"selokan":
			_tutup_misi(l, true, tr("Selokan lancar lagi, jalan kering."))
		"gaduh":
			_tutup_misi(l, true, tr("Speaker dikecilkan. Tetangga minta maaf, kampung tenang lagi."))
		"atap":
			_tutup_misi(l, true, tr("Genteng dibetulkan, rumah warga nggak bocor lagi."))
		"makan":
			_tutup_misi(l, true, tr("Hansip pulang kenyang dan senang. Warga makin akrab."))
		"kebakaran":
			_tutup_misi(l, true, tr("Api padam! Rumah warga selamat."))
		_:
			_tutup_misi(l, true, tr("Selesai."))


func _tutup_misi(l: Laporan, berhasil: bool, teks: String) -> void:
	var data: Dictionary = l.data_misi()
	if not berhasil and l.misi == "kebakaran":
		teks = tr("Api tak terkendali, rumah warga ludes terbakar!")
	l.hasil = teks
	l.status = Laporan.Status.SELESAI if berhasil else Laporan.Status.GAGAL
	misi_aktif.erase(l)
	for h in l.dikirim:
		h.selesai_dispatch(l.misi == "maling", not berhasil)
		if berhasil:
			h.kelelahan = clampf(h.kelelahan + float(data.get("lelah", 0.0)), 0.0, Hansip.BATAS_TUMBANG)
			h.tambah_stres(float(data.get("stres", 0.0)))
			h.tambah_xp(1 + int(efek("xp")))
		if h.kendaraan >= 0 and h.kendaraan < kendaraan.size():
			kendaraan[h.kendaraan]["dipakai"] = false
		h.kendaraan = -1
		h.rute.clear()
	var hadiah: String = ""
	if berhasil:
		kepercayaan = clampf(kepercayaan + float(data.get("percaya", 0.0)), 0.0, 100.0)
		hadiah = _beri_bonus(l, int(float(data.get("kas", 0)) * pengali("misi_hadiah")))
	else:
		beruntun = 0
		kepercayaan = clampf(kepercayaan + float(data.get("gagal", KEPERCAYAAN_MISI_GAGAL)), 0.0, 100.0)
	uang_berubah.emit()
	kejadian.emit(tr("Misi %s (%s): %s%s") % [tr(l.jenis), l.nama_tempat, teks, hadiah], not berhasil)
	laporan_ditutup.emit(l, berhasil)
	var lama: int = jumlah_massa()
	_ubah_massa(-MASSA_BUBAR_SUKSES if berhasil else float(data.get("massa", 1)))
	if jumlah_massa() > lama:
		kejadian.emit(tr("%d warga kesal berkumpul di depan Balai Desa. Kepercayaan turun tiap jam selama mereka di sana.") % jumlah_massa(), true)


# ---------------------------------------------------------------- massa protes

func jumlah_massa() -> int:
	return floori(massa_protes)


func _ubah_massa(n: float) -> void:
	var lama: int = jumlah_massa()
	massa_protes = clampf(massa_protes + n, 0.0, float(MASSA_MAKS))
	if jumlah_massa() != lama:
		massa_berubah.emit()


## Kentongan tiang listrik (tradisi ronda): jam 00:00 dipukul 12×, jam 01–04 sebanyak jamnya.
## Hanya kalau ada hansip bertugas Ketuk Tiang yang sedang bangun.
func _cek_kentongan(j: int) -> void:
	if j > JAM_KENTONGAN_TERAKHIR:
		return
	for h in hansip:
		if h.tugas == Hansip.Tugas.KETUK_TIANG and h.bisa_ronda() and not h.ketiduran and not h.sedang_dispatch():
			ketuk_tiang.emit(KETUKAN_TENGAH_MALAM if j == 0 else j)
			return


## Tiap jam: kepercayaan turun sesuai jumlah massa, lalu massa reda pelan-pelan.
func _jam_massa() -> void:
	var n: int = jumlah_massa()
	if massa_protes <= 0.0:
		return
	if n > 0:
		kepercayaan = clampf(kepercayaan + KEPERCAYAAN_PER_MASSA_JAM * float(n), 0.0, 100.0)
		uang_berubah.emit()
	_ubah_massa(-MASSA_REDA_PER_JAM * pengali("massa_reda"))
	if n > 0 and jumlah_massa() == 0:
		kejadian.emit(tr("Warga yang protes di depan Balai Desa sudah bubar."), false)


# ---------------------------------------------------------------- mati listrik

func _jadwalkan_padam() -> void:
	_jam_padam = -1
	if hari - _hari_padam_terakhir < JEDA_PADAM_HARI or randf() >= PELUANG_PADAM * pengali("padam"):
		return
	_jam_padam = JAM_PADAM_PILIHAN.pick_random()
	_durasi_padam = randf_range(PADAM_MIN, PADAM_MAKS)
	_hari_padam_terakhir = hari
	if randf() < PELUANG_PENGUMUMAN:
		kejadian.emit(tr("Pengumuman PLN: pemadaman bergilir malam ini sekitar pukul %02d:00. Siapkan minyak tanah!") % _jam_padam, true)


func _mulai_padam() -> void:
	listrik_padam = true
	sisa_padam = _durasi_padam
	_jam_padam = -1
	for r in rt:
		r.teplok = false
		r.berdaya = false
		r.bar_sebelum_padam = r.bar
		r.bar = 100.0
	_malam["padam"] = true
	kejadian.emit(tr("MATI LISTRIK! Semua Bar Maling penuh & terkunci. Pasang teplok tiap RT (menu Dispatch)."), true)
	# Panel surya menyala otomatis; genset manual harus dinyalakan hansip (GDD §28.1).
	var ada_manual: bool = false
	for g in genset:
		g["nyala"] = not JENIS_GENSET[g["jenis"]]["manual"]
		ada_manual = ada_manual or JENIS_GENSET[g["jenis"]]["manual"]
	_hitung_daya()
	if ada_manual:
		_buat_tugas_padam("genset", "Nyalakan Genset", -1)
	for i in rt.size():
		if not rt[i].berdaya:
			_buat_tugas_padam("teplok", "Pasang Teplok", i)
	laporan_berubah.emit()
	listrik_berubah.emit(true)


func _buat_tugas_padam(tugas: String, jenis: String, rt_index: int) -> void:
	var l: Laporan = Laporan.new()
	l.jenis = jenis
	l.tugas = tugas
	l.rt = maxi(rt_index, 0)
	l.lokasi = rt[rt_index].pusat() if rt_index >= 0 else rt[0].posisi_pos
	l.lokasi_tampil = l.lokasi
	l.nama_tempat = rt[rt_index].nama() if rt_index >= 0 else tr("Posko Induk")
	l.sisa_menit = sisa_padam
	laporan_aktif.append(l)
	laporan_baru.emit(l)
	_auto_kirim(l)


## Bagi daya genset/surya ke RT (urut RT 01, 02, ...). RT berdaya kalau pos + setengah lampu + CCTV-nya
## kebagian daya (GDD §28.2) → tidak terkunci, lampu & CCTV menyala.
func _hitung_daya() -> void:
	var daya: int = 0
	for g in genset:
		if g["nyala"]:
			daya += int(JENIS_GENSET[g["jenis"]]["titik"])
	for i in rt.size():
		var r: RT = rt[i]
		var perlu: int = (TITIK_POS if r.ada_pos else 0) + ceili(r.lampu.size() / 2.0)
		for c in cctv:
			if rt_di(c["pos"]) == i:
				perlu += TITIK_CCTV
		r.berdaya = daya > 0 and daya >= perlu
		if r.berdaya:
			daya -= perlu
			r.bar = minf(r.bar_sebelum_padam + BAR_SETELAH_TEPLOK, 100.0)
			for l in laporan_aktif.duplicate():
				if l.tugas == "teplok" and l.rt == i and l.status == Laporan.Status.MASUK:
					_tutup_laporan(l, true, "", true)


func _daftar_rt_berdaya() -> String:
	var nama: PackedStringArray = PackedStringArray()
	for r in rt:
		if r.berdaya:
			nama.append(r.nama())
	return ", ".join(nama) if not nama.is_empty() else tr("belum ada (daya kurang)")


func _listrik_pulih() -> void:
	listrik_padam = false
	sisa_padam = 0.0
	for l in laporan_aktif.duplicate():
		if l.teplok():
			_tutup_laporan(l, false, "", true)
	for r in rt:
		r.teplok = false
		r.berdaya = false
		r.bar = minf(r.bar, r.bar_sebelum_padam + BAR_SETELAH_PADAM)
	for g in genset:
		g["nyala"] = false
	kejadian.emit(tr("Listrik PLN menyala kembali."), false)
	laporan_berubah.emit()
	listrik_berubah.emit(false)
	hansip_berubah.emit()


# ---------------------------------------------------------------- pagi

func _reset_malam() -> void:
	_malam = {"datang": 0, "tertangkap": 0, "kecurian": 0, "tanpa_laporan": 0, "palsu": 0, "padam": false,
		"rekaman": 0, "bonus": 0, "ikut_ronda": {}}
	sudah_sidak_malam_ini = false


func _tutup_hari() -> void:
	if listrik_padam:
		_listrik_pulih()
	_akhiri_dispatch_malam()
	var iuran: int = iuran_harian()
	var retribusi: int = retribusi_harian()
	var biaya: Dictionary = biaya_harian()
	var total_biaya: int = int(biaya["gaji"]) + int(biaya["listrik"]) + int(biaya["perawatan"])
	var kas_awal: int = kas_operasional
	kas_operasional += iuran + retribusi - total_biaya
	var catatan: Array[String] = []
	if _malam["kecurian"] == 0:
		kepercayaan = clampf(kepercayaan + KEPERCAYAAN_MALAM_AMAN, 0.0, 100.0)
		catatan.append(tr("Malam tanpa kecurian: kepercayaan +%d.") % int(KEPERCAYAAN_MALAM_AMAN))
	if kepercayaan < KEPERCAYAAN_TENGAH:
		kepercayaan = minf(kepercayaan + KEPERCAYAAN_SIMPATI, KEPERCAYAAN_TENGAH)
	_catat_keamanan()
	_proses_usaha(catatan)
	_proses_pengajuan(catatan)
	if punya_usaha("Toko Pakaian"):
		kepercayaan = clampf(kepercayaan + KEPERCAYAAN_TOKO_PAKAIAN, 0.0, 100.0)
	if _malam["rekaman"] > 0:
		catatan.append(tr("Rekaman CCTV: %d maling terekam tanpa ada yang memantau. Tugaskan hansip Jaga Monitor.") % _malam["rekaman"])
	if kas_awal + iuran < int(biaya["gaji"]):
		for h in hansip:
			h.tambah_stres(STRES_GAJI_TELAT)
		catatan.append(tr("Gaji hansip telat dibayar! Stres semua +%d.") % int(STRES_GAJI_TELAT))
	if kas_operasional < 0:
		hari_kas_minus += 1
		if hari_kas_minus >= HARI_KAS_MINUS_PROTES:
			kepercayaan = clampf(kepercayaan + KEPERCAYAAN_KAS_MINUS, 0.0, 100.0)
			catatan.append(tr("Kas minus %d hari, warga protes. Kepercayaan %d.") % [hari_kas_minus, int(KEPERCAYAAN_KAS_MINUS)])
	else:
		hari_kas_minus = 0
	var keu: Dictionary = _keuangan_harian(catatan)
	var dana_desa: int = int(keu["dana_desa"])
	_proses_kepala(catatan)
	if hari % HARI_GANTI_CALON == 0:
		_ganti_calon()
		catatan.append(tr("Ada calon hansip baru yang melamar (menu Hansip)."))
	for h in hansip:
		if h.tutup_hari(_malam["ikut_ronda"].has(h)):
			catatan.append(tr("%s MOGOK %d malam karena stres!") % [h.nama, h.sisa_mogok])
			for lain in hansip:
				if lain != h:
					lain.tambah_stres(5.0)
		if h.tumbang and punya_usaha("Apotek"):
			h.kelelahan = maxf(h.kelelahan - PULIH_APOTEK, 0.0)
			h.tutup_hari_cek_pulih()
		h.posisi = rt[h.rt].pusat()
	_cek_status(catatan)
	var bar_rt: Array[String] = []
	for r in rt:
		bar_rt.append("%s %d" % [r.nama(), int(r.bar)])
	var ringkasan: Dictionary = {
		"datang": _malam["datang"], "tertangkap": _malam["tertangkap"], "kecurian": _malam["kecurian"],
		"tanpa_laporan": _malam["tanpa_laporan"], "palsu": _malam["palsu"], "padam": _malam["padam"], "bonus": _malam.get("bonus", 0),
		"iuran": iuran, "retribusi": retribusi, "gaji": biaya["gaji"], "listrik": biaya["listrik"], "perawatan": biaya["perawatan"],
		"dana_desa": dana_desa, "nilai_evaluasi": keu["nilai"], "bumdes": keu["bumdes"],
		"kas": kas_operasional, "kepercayaan": kepercayaan, "catatan": catatan,
		"bar_rt": ", ".join(bar_rt),
	}
	uang_berubah.emit()
	hansip_berubah.emit()
	if JEDA_SAAT_LAPORAN_PAGI:
		set_kecepatan(0)
	if penentu_rute.is_valid() and autosave_aktif:   # hanya saat peta aktif (bukan skrip uji)
		simpan_ke_slot(SLOT_OTOMATIS)
	laporan_pagi.emit(ringkasan)


## Indeks Keamanan harian (GDD §21): kebalikan Bar Maling rata-rata dan jumlah kecurian, rata-rata 7 hari.
func _catat_keamanan() -> void:
	var nilai: float = clampf(100.0 - BOBOT_BAR_KEAMANAN * bar_rata() - PENALTI_KEAMANAN_KECURIAN * float(_malam["kecurian"]), 0.0, 100.0)
	_riwayat_keamanan.append(nilai)
	while _riwayat_keamanan.size() > HARI_RIWAYAT_KEAMANAN:
		_riwayat_keamanan.pop_front()


## Kepuasan usaha naik kalau indeks memenuhi syarat tingkatnya, turun kalau tidak; 0 = tutup (GDD §21).
func _proses_usaha(catatan: Array[String]) -> void:
	var aman: float = indeks_keamanan()
	var makmur: float = indeks_kemakmuran()
	for u in usaha.duplicate():
		var syarat: Vector2 = SYARAT_USAHA[int(u["tingkat"])]
		if makmur >= syarat.x and aman >= syarat.y:
			u["kepuasan"] = minf(float(u["kepuasan"]) + KEPUASAN_NAIK, 100.0)
		else:
			u["kepuasan"] = float(u["kepuasan"]) - KEPUASAN_TURUN
			if float(u["kepuasan"]) <= 0.0:
				usaha.erase(u)
				catatan.append(tr("%s tutup/pindah karena desa kurang aman atau sepi.") % tr(u["nama"]))
			elif float(u["kepuasan"]) < 30.0:
				catatan.append(tr("%s gelisah (kepuasan %d). Naikkan keamanan & kemakmuran.") % [tr(u["nama"]), int(u["kepuasan"])])
	warga_berubah.emit()


## Pengajuan warga pindahan & izin usaha muncul tiap pagi kalau indeks memenuhi syarat (GDD §18.1, §21).
func _proses_pengajuan(catatan: Array[String]) -> void:
	pengajuan_pindah.assign(pengajuan_pindah.filter(func(p: Dictionary) -> bool: return int(p["sampai"]) >= hari))
	pengajuan_usaha.assign(pengajuan_usaha.filter(func(p: Dictionary) -> bool: return int(p["sampai"]) >= hari))
	var aman: float = indeks_keamanan()
	var makmur: float = indeks_kemakmuran()
	if makmur >= KEMAKMURAN_MIN_PINDAH and aman >= KEAMANAN_MIN_PINDAH and pengajuan_pindah.size() < PENGAJUAN_MAKS \
			and randf() < PELUANG_PENGAJUAN_PINDAH:
		var kk: int = int(float(randi_range(KK_PINDAH_MIN, KK_PINDAH_MAKS)) * (1.0 + makmur / 100.0))
		pengajuan_pindah.append({"kk": kk, "sampai": hari + HARI_PENGAJUAN_BERLAKU})
		catatan.append(tr("%d KK mengajukan pindah ke desa (menu Warga).") % kk)
	var maks_tingkat: int = tingkat_usaha_maks()
	if maks_tingkat >= 0 and pengajuan_usaha.size() < PENGAJUAN_MAKS and randf() < PELUANG_PENGAJUAN_USAHA:
		var pilihan: Array[String] = []
		for nama: String in JENIS_USAHA:
			var t: int = int(JENIS_USAHA[nama]["tingkat"])
			if t <= maks_tingkat and makmur >= SYARAT_USAHA[t].x and aman >= SYARAT_USAHA[t].y:
				pilihan.append(nama)
		if not pilihan.is_empty():
			var nama_usaha: String = pilihan.pick_random()
			pengajuan_usaha.append({"nama": nama_usaha, "tingkat": JENIS_USAHA[nama_usaha]["tingkat"], "sampai": hari + HARI_PENGAJUAN_BERLAKU})
			catatan.append(tr("Warga mengajukan izin %s (menu Warga).") % tr(nama_usaha))
	warga_berubah.emit()


func terima_pindah(p: Dictionary) -> void:
	if not pengajuan_pindah.has(p):
		return
	pengajuan_pindah.erase(p)
	jumlah_kk += int(p["kk"])
	kejadian.emit(tr("%d KK pindah ke desa. Total %d KK.") % [int(p["kk"]), jumlah_kk], false)
	warga_berubah.emit()
	uang_berubah.emit()


func tolak_pengajuan(daftar: String, p: Dictionary) -> void:
	if daftar == "pindah":
		pengajuan_pindah.erase(p)
	else:
		pengajuan_usaha.erase(p)
	warga_berubah.emit()


func setujui_usaha(p: Dictionary) -> void:
	if not pengajuan_usaha.has(p) or lokasi_rumah.is_empty():
		return
	pengajuan_usaha.erase(p)
	var rumah: Dictionary = lokasi_rumah.pick_random()
	_id_usaha += 1
	usaha.append({"id": _id_usaha, "nama": p["nama"], "tingkat": p["tingkat"], "rt": rt_di(rumah["pos"]), "pos": rumah["pos"], "kepuasan": KEPUASAN_AWAL})
	kejadian.emit(tr("%s buka di %s! Retribusi %s/hari.") % [tr(p["nama"]), nama_tempat(rumah), _rp(int(JENIS_USAHA[p["nama"]]["retribusi"]))], false)
	warga_berubah.emit()
	bangunan_berubah.emit()


## Status desa naik → RT dibagi ulang jadi lebih banyak (GDD §18.2: Tertinggal 2, Berkembang 4, Maju 6).
func _cek_status(catatan: Array[String]) -> void:
	var jumlah: int = JUMLAH_RT_STATUS[indeks_status()]
	if jumlah > rt.size():
		_bagi_rt(jumlah)
		catatan.append(tr("Desa naik status jadi %s! Wilayah dibagi menjadi %d RT.") % [tr(status_desa()), jumlah])
		kejadian.emit(tr("Desa naik status: %s!") % tr(status_desa()), false)


func _bagi_rt(jumlah: int) -> void:
	var lama: Array[RT] = rt.duplicate()
	var pusat_lama: Array[Vector2] = []
	for h in hansip:
		pusat_lama.append(lama[h.rt].pusat())
	rt.clear()
	for i in jumlah:
		var r: RT = RT.new()
		r.nomor = i + 1
		r.wilayah = RT_PARTISI[jumlah][i]
		rt.append(r)
	for r_lama in lama:
		if r_lama.ada_pos:
			var r: RT = rt[rt_di(r_lama.posisi_pos)]
			r.ada_pos = true
			r.level_pos = r_lama.level_pos
			r.posisi_pos = r_lama.posisi_pos
	for r in rt:
		r.bar = lama[0].bar
		for r_lama in lama:
			if r_lama.wilayah.has_point(r.wilayah.get_center()):
				r.bar = r_lama.bar
	for d in lokasi_rumah:
		d["rt"] = rt_di(d["pos"])
		rt[int(d["rt"])].jumlah_rumah += 1
	for l in _semua_lampu:
		var r: RT = rt[rt_di(l["pos"])]
		if l["surya"]:
			r.lampu_surya.append(l["pos"])
		else:
			r.lampu.append(l["pos"])
	for u in usaha:
		u["rt"] = rt_di(u["pos"])
	for i in hansip.size():
		var h: Hansip = hansip[i]
		h.rt = rt_di(pusat_lama[i])
		if h.tugas == Hansip.Tugas.JAGA_POS and (not rt[h.rt].ada_pos or jumlah_jaga_pos(h.rt, h) >= kapasitas_pos(rt[h.rt])):
			h.tugas = Hansip.Tugas.KELILING
	rt_berubah.emit()
	bangunan_berubah.emit()
	hansip_berubah.emit()


# ---------------------------------------------------------------- aksi pemain: Lv3–4

func beli_cctv(kualitas: String, rt_index: int) -> bool:
	var q: Dictionary = KUALITAS_CCTV[kualitas]
	if level_balai < int(q["level"]) or cctv.size() >= CCTV_MAKS[level_balai]:
		kejadian.emit(tr("CCTV maks %d / kualitas belum terbuka di Balai Lv%d.") % [CCTV_MAKS[level_balai], level_balai], true)
		return false
	var harga: int = biaya(int(q["harga"]))
	if anggaran_pembangunan < harga:
		kejadian.emit(tr("Anggaran Pembangunan tidak cukup."), true)
		return false
	var pos: Vector2 = _titik_buta(rt_index)
	anggaran_pembangunan -= harga
	cctv.append({"kualitas": kualitas, "pos": pos})
	if penempat_cctv.is_valid():
		penempat_cctv.call(pos, kualitas)
	kejadian.emit(tr("CCTV %s dipasang di titik buta %s.") % [tr(kualitas), rt[rt_index].nama()], false)
	uang_berubah.emit()
	bangunan_berubah.emit()
	return true


## Rumah di RT ini yang paling jauh dari pos, lampu, dan CCTV lain (GDD §27.1 "pasang di titik buta").
func _titik_buta(rt_index: int) -> Vector2:
	var terbaik: Vector2 = rt[rt_index].pusat()
	var skor_terbaik: float = -1.0
	for d in lokasi_rumah:
		if int(d["rt"]) != rt_index:
			continue
		var p: Vector2 = d["pos"]
		var dekat: float = INF
		if rt[rt_index].ada_pos:
			dekat = p.distance_to(rt[rt_index].posisi_pos)
		for l in _semua_lampu:
			dekat = minf(dekat, p.distance_to(l["pos"]))
		for c in cctv:
			dekat = minf(dekat, p.distance_to(c["pos"]))
		if dekat > skor_terbaik:
			skor_terbaik = dekat
			terbaik = p
	return terbaik


func beli_perangkat(jenis: String) -> bool:
	var harga: int = biaya(BIAYA_NVR if jenis == "NVR" else BIAYA_DVR)
	var level: int = LEVEL_NVR if jenis == "NVR" else LEVEL_DVR
	if level_balai < level or (jenis == "NVR" and punya_nvr) or (jenis == "DVR" and jumlah_dvr >= jumlah_pos()):
		kejadian.emit(tr("Perangkat tidak bisa dibeli (level balai / sudah ada / DVR maks 1 per pos)."), true)
		return false
	if anggaran_pembangunan < harga:
		kejadian.emit(tr("Anggaran Pembangunan tidak cukup."), true)
		return false
	anggaran_pembangunan -= harga
	if jenis == "NVR":
		punya_nvr = true
	else:
		jumlah_dvr += 1
	kejadian.emit(tr("%s terpasang. Tugaskan hansip Jaga Monitor.") % jenis, false)
	uang_berubah.emit()
	bangunan_berubah.emit()
	return true


func beli_kendaraan(jenis: String) -> bool:
	var k: Dictionary = JENIS_KENDARAAN[jenis]
	if level_balai < int(k["level"]) or kendaraan.size() >= KENDARAAN_MAKS[level_balai]:
		kejadian.emit(tr("Kendaraan maks %d / jenis belum terbuka.") % KENDARAAN_MAKS[level_balai], true)
		return false
	if jumlah_kendaraan_jenis(jenis) >= KENDARAAN_MAKS_JENIS.get(jenis, 99):
		kejadian.emit(tr("%s sudah maksimal (%d unit).") % [jenis, KENDARAAN_MAKS_JENIS[jenis]], true)
		return false
	if anggaran_pembangunan < int(k["harga"]):
		kejadian.emit(tr("Anggaran Pembangunan tidak cukup."), true)
		return false
	anggaran_pembangunan -= int(k["harga"])
	kendaraan.append({"jenis": jenis, "dipakai": false, "pemegang": PEMEGANG_UMUM})
	kejadian.emit(tr("%s baru siap dipakai dispatch.") % tr(jenis), false)
	uang_berubah.emit()
	bangunan_berubah.emit()
	return true


func beli_genset(jenis: String) -> bool:
	var g: Dictionary = JENIS_GENSET[jenis]
	if level_balai < int(g["level"]) or genset.size() >= GENSET_MAKS[level_balai]:
		kejadian.emit(tr("Genset maks %d / jenis belum terbuka.") % GENSET_MAKS[level_balai], true)
		return false
	var harga: int = biaya(int(g["harga"]))
	if anggaran_pembangunan < harga:
		kejadian.emit(tr("Anggaran Pembangunan tidak cukup."), true)
		return false
	anggaran_pembangunan -= harga
	genset.append({"jenis": jenis, "nyala": false})
	kejadian.emit(tr("%s terpasang (%d titik daya).") % [tr(jenis), int(g["titik"])], false)
	uang_berubah.emit()
	bangunan_berubah.emit()
	return true


## Alasan hansip h tidak bisa healing jenis ini (kosong = bisa). GDD §6.2: healing siang atau saat libur;
## catur juga bisa saat Jaga Pos malam (pos sepi).
func alasan_tak_bisa_healing(h: Hansip, jenis: String) -> String:
	var d: Dictionary = Hansip.HEALING[jenis]
	if level_balai < int(d["level"]):
		return tr("%s butuh Balai Lv%d.") % [tr(String(d["nama"])), int(d["level"])]
	if h.tumbang:
		return tr("%s sedang tumbang, harus tidur dulu.") % h.nama
	if h.sisa_mogok > 0:
		return tr("%s sedang mogok.") % h.nama
	if h.sedang_dispatch():
		return tr("%s sedang dikirim menangani laporan.") % h.nama
	if h.sudah_healing:
		return tr("%s sudah healing hari ini.") % h.nama
	if is_malam() and h.tugas != Hansip.Tugas.LIBUR and not (jenis == "catur" and h.tugas == Hansip.Tugas.JAGA_POS):
		return tr("Malam hari: healing hanya untuk hansip Libur (atau main catur sambil Jaga Pos).")
	if kas_operasional < int(d["biaya"]):
		return tr("Kas Operasional tidak cukup.")
	return ""


func healing(h: Hansip, jenis: String) -> bool:
	var d: Dictionary = Hansip.HEALING[jenis]
	var alasan: String = alasan_tak_bisa_healing(h, jenis)
	if not alasan.is_empty():
		kejadian.emit(alasan, true)
		return false
	kas_operasional -= int(d["biaya"])
	var stres_lama: float = h.stres
	h.healing(jenis)
	if jenis == "mancing" and punya_usaha("Pemancingan"):
		h.stres = maxf(h.stres - (stres_lama - h.stres) * (BONUS_PEMANCINGAN - 1.0), 0.0)
	kejadian.emit(tr("%s: %s, stres %d → %d.") % [h.nama, tr(d["nama"]), int(stres_lama), int(h.stres)], false)
	uang_berubah.emit()
	hansip_berubah.emit()
	return true


func healing_tersedia() -> Array[String]:
	var hasil: Array[String] = []
	for k: String in Hansip.HEALING:
		if level_balai >= int(Hansip.HEALING[k]["level"]):
			hasil.append(k)
	return hasil


func naik_pangkat(h: Hansip) -> bool:
	if level_balai < LEVEL_SENIOR or h.pangkat >= 1 or h.xp < Hansip.XP_SENIOR:
		return false
	var harga: int = BIAYA_NAIK_PANGKAT
	if anggaran_pembangunan < harga:
		kejadian.emit(tr("Anggaran Pembangunan tidak cukup."), true)
		return false
	anggaran_pembangunan -= harga
	h.pangkat = 1
	kejadian.emit(tr("%s naik pangkat jadi Senior!") % h.nama, false)
	uang_berubah.emit()
	hansip_berubah.emit()
	return true


# ---------------------------------------------------------------- Kepala Hansip: aura

func stat_kepala(s: String) -> int:
	return int(kepala.stat.get(s, 0)) if kepala else 0


## 1 = aura penuh, 0.5 kalau kepala stres berat, 0 kalau tidak ada / mogok / tumbang (GDD §14.5).
func aura_kekuatan() -> float:
	if kepala == null or kepala.sisa_mogok > 0 or kepala.tumbang:
		return 0.0
	return 0.5 if kepala.stres >= STRES_AURA_SETENGAH else 1.0


func trait_kepala_aktif(t: String) -> bool:
	return kepala != null and aura_kekuatan() > 0.0 and kepala.punya_trait(t)


## Pengali kenaikan stres untuk hansip h (junior mendapat aura Kepemimpinan & efek trait).
func faktor_stres(h: Hansip) -> float:
	if kepala == null or h == kepala:
		return 1.0
	var f: float = 1.0 - AURA_STRES_PER_POIN * float(stat_kepala("kepemimpinan")) * aura_kekuatan()
	for t: String in TRAIT_STRES:
		if trait_kepala_aktif(t):
			f += TRAIT_STRES[t]
	return maxf(f, 0.3)


func faktor_lelah(h: Hansip) -> float:
	if kepala == null or h == kepala:
		return 1.0
	return maxf(1.0 - AURA_LELAH_PER_POIN * float(stat_kepala("ketahanan")) * aura_kekuatan(), 0.5)


func faktor_kopi() -> float:
	return Hansip.BONUS_TUKANG_NGOPI if trait_kepala_aktif("Tukang Ngopi") else 1.0


func faktor_deteksi() -> float:
	var f: float = 1.0 + DETEKSI_PER_TAKTIK * float(stat_kepala("taktik")) * aura_kekuatan()
	if trait_kepala_aktif("Mantan Maling Insaf"):
		f *= BONUS_MANTAN_MALING
	return f


# ---------------------------------------------------------------- Kepala Hansip: aksi pemain

func bisa_ganti_kepala() -> bool:
	return kepala == null or hari - hari_ganti_kepala_terakhir >= JEDA_GANTI_KEPALA


## Angkat hansip jadi Kepala Hansip. Mengganti kepala lama = darurat: biaya + semua stres +10 (GDD §14.5).
func angkat_kepala(h: Hansip) -> bool:
	if h == kepala or not hansip.has(h):
		return false
	if kepala != null:
		if not bisa_ganti_kepala():
			kejadian.emit("Kepala Hansip baru bisa diganti %d hari lagi." % (JEDA_GANTI_KEPALA - (hari - hari_ganti_kepala_terakhir)), true)
			return false
		if kas_operasional < BIAYA_GANTI_KEPALA:
			kejadian.emit("Kas Operasional tidak cukup untuk pergantian (%s)." % _rp(BIAYA_GANTI_KEPALA), true)
			return false
		kas_operasional -= BIAYA_GANTI_KEPALA
		for x in hansip:
			x.tambah_stres(STRES_GANTI_KEPALA)
		if kepala.sifat_rahasia.has("Pendendam"):
			hari_dendam = HARI_DENDAM
	kepala = h
	hari_ganti_kepala_terakhir = hari
	korupsi_total = 0
	korupsi_terbukti = false
	korupsi_tercatat.clear()
	if h.punya_trait("Mantan Maling Insaf"):
		kepercayaan = clampf(kepercayaan + KEPERCAYAAN_MANTAN_MALING, 0.0, 100.0)
	kejadian.emit("%s diangkat jadi Kepala Hansip." % h.nama, false)
	uang_berubah.emit()
	hansip_berubah.emit()
	return true


## Audit kas: pasti tahu benar/tidaknya. Kalau ternyata bersih, Kepala tersinggung (GDD §14.6).
func audit_kas() -> String:
	if kepala == null:
		return ""
	if hari - hari_audit_terakhir < JEDA_AUDIT:
		return "Audit baru bisa lagi %d hari lagi." % (JEDA_AUDIT - (hari - hari_audit_terakhir))
	if kas_operasional < BIAYA_AUDIT:
		return "Kas Operasional tidak cukup untuk audit (%s)." % _rp(BIAYA_AUDIT)
	kas_operasional -= BIAYA_AUDIT
	hari_audit_terakhir = hari
	var hasil: String
	if korupsi_total > 0:
		korupsi_terbukti = true
		hasil = "AUDIT: ditemukan penyelewengan %s oleh %s (%s). Pecat atau maafkan?" % [_rp(korupsi_total), kepala.nama, ", ".join(korupsi_tercatat)]
	else:
		kepala.tambah_stres(STRES_TERSINGGUNG)
		kepala.kejujuran = maxi(kepala.kejujuran - JUJUR_TURUN_TERSINGGUNG, 0)
		hasil = "AUDIT: kas bersih. %s merasa tersinggung dicurigai." % kepala.nama
	kejadian.emit(hasil, korupsi_terbukti)
	uang_berubah.emit()
	hansip_berubah.emit()
	return hasil


## Tanya junior: gratis, sekali sehari. Jawaban bisa tepat, bisa salah sangka.
func tanya_junior() -> String:
	if kepala == null or sudah_tanya_hari_ini:
		return "Sudah bertanya hari ini." if kepala else ""
	sudah_tanya_hari_ini = true
	var junior: Array[Hansip] = []
	for h in hansip:
		if h != kepala:
			junior.append(h)
	if junior.is_empty():
		return "Tidak ada junior untuk ditanya."
	var j: Hansip = junior.pick_random()
	var hasil: String
	if korupsi_total > 0 and randf() < PELUANG_JUNIOR_JUJUR:
		hasil = "%s berbisik: \"Pak, honor kami kok sering kurang… stok kopi juga cepat habis.\"" % j.nama
	elif korupsi_total == 0 and randf() < PELUANG_JUNIOR_ASAL:
		hasil = "%s: \"Kayaknya Pak %s agak aneh belakangan, tapi saya nggak yakin…\"" % [j.nama, kepala.nama]
	else:
		hasil = "%s: \"Aman-aman saja, Pak Kades.\"" % j.nama
	kejadian.emit(hasil, false)
	hansip_berubah.emit()
	return hasil


## Sidak malam ke pos: lihat Kepala Hansip langsung; kadang membongkar penyelewengan.
func sidak() -> String:
	if kepala == null or not is_malam() or sudah_sidak_malam_ini:
		return "Sidak hanya malam hari, sekali semalam."
	sudah_sidak_malam_ini = true
	var hasil: String = "SIDAK: %s sedang %s." % [kepala.nama, Hansip.NAMA_TUGAS[kepala.tugas].to_lower()]
	if kepala.ketiduran or (kepala.punya_trait("Pelor") and randf() < 0.5):
		hasil = "SIDAK: %s kedapatan ketiduran! Junior jadi malas." % kepala.nama
		for h in hansip:
			if h != kepala:
				h.tambah_stres(3.0)
	if korupsi_total > 0 and randf() < PELUANG_SIDAK_BONGKAR:
		korupsi_terbukti = true
		hasil += " Ditemukan catatan pengeluaran janggal (%s)!" % _rp(korupsi_total)
	kejadian.emit(hasil, korupsi_terbukti)
	hansip_berubah.emit()
	return hasil


## Pecat Kepala Hansip (keluar dari tim). Akibat tergantung benar/tidaknya dia korup (GDD §14.6).
func pecat_kepala() -> String:
	if kepala == null or kepala.sedang_dispatch():
		return ""
	var k: Hansip = kepala
	var hasil: String
	if korupsi_total > 0:
		var kembali: int = korupsi_total / 2
		kas_operasional += kembali
		kepercayaan = clampf(kepercayaan + KEPERCAYAAN_PECAT_KORUP, 0.0, 100.0)
		for h in hansip:
			h.stres = maxf(h.stres - 10.0, 0.0)
		hasil = "%s dipecat karena korupsi. %s kembali ke kas, warga & hansip lega." % [k.nama, _rp(kembali)]
	else:
		kepercayaan = clampf(kepercayaan + KEPERCAYAAN_PECAT_SALAH, 0.0, 100.0)
		for h in hansip:
			h.tambah_stres(STRES_PECAT_SALAH)
		hasil = "%s dipecat padahal jujur! Semangat hansip anjlok." % k.nama
		if randf() < PELUANG_JUNIOR_KELUAR and hansip.size() > 2:
			var ikut: Hansip = null
			for h in hansip:
				if h != k and not h.sedang_dispatch():
					ikut = h
					break
			if ikut:
				hansip.erase(ikut)
				hasil += " %s ikut keluar sebagai solidaritas." % ikut.nama
	if k.sifat_rahasia.has("Pendendam"):
		hari_dendam = HARI_DENDAM
		hasil += " (Kabarnya dia sakit hati…)"
	hansip.erase(k)
	kepala = null
	korupsi_total = 0
	korupsi_terbukti = false
	korupsi_tercatat.clear()
	kejadian.emit(hasil, true)
	uang_berubah.emit()
	hansip_berubah.emit()
	return hasil


# ---------------------------------------------------------------- Kepala Hansip: harian

func _proses_kepala(catatan: Array[String]) -> void:
	sudah_tanya_hari_ini = false
	if hari_dendam > 0:
		hari_dendam -= 1
		if hari_dendam == 0:
			catatan.append("Gangguan dari mantan Kepala Hansip mereda.")
	if kepala == null:
		catatan.append("Desa belum punya Kepala Hansip! Angkat satu di menu Hansip.")
		return
	# Aura Pelatihan: skill junior naik pelan.
	var latih: float = AURA_LATIH_PER_POIN * float(stat_kepala("pelatihan")) * aura_kekuatan()
	for h in hansip:
		if h != kepala:
			h.sisa_latihan += latih
			while h.sisa_latihan >= 1.0:
				h.sisa_latihan -= 1.0
				h.skill = mini(h.skill + 1, SKILL_MAKS)
	_cek_korupsi(catatan)
	if trait_kepala_aktif("Tukang Ngomel"):
		catatan.append("%s mengomel: \"Pak, yang ronda kurang, kopi kurang, semuanya kurang!\"" % kepala.nama)


## Kepala yang kejujurannya rendah kadang menyelewengkan dana; muncul tanda-tanda tersirat (GDD §14.6).
func _cek_korupsi(catatan: Array[String]) -> void:
	if kepala.kejujuran >= BATAS_JUJUR or korupsi_terbukti:
		return
	var peluang: float = float(BATAS_JUJUR - kepala.kejujuran) / 100.0
	if kepala.sifat_rahasia.has("Serakah"):
		peluang *= FAKTOR_SERAKAH
	if kepala.sifat_rahasia.has("Loyal"):
		peluang *= FAKTOR_LOYAL
	if randf() >= peluang:
		return
	var jenis: Array[String] = ["supply", "rawat", "honor"]
	if not usaha.is_empty():
		jenis.append("pungli")
	var j: String = jenis.pick_random()
	var jumlah: int = 0
	match j:
		"supply":
			var ambil_kopi: int = mini(2, stok_kopi)
			var ambil_goreng: int = mini(2, stok_gorengan)
			stok_kopi -= ambil_kopi
			stok_gorengan -= ambil_goreng
			jumlah = ambil_kopi * HARGA_KOPI + ambil_goreng * HARGA_GORENGAN
		"rawat":
			jumlah = randi_range(3000, 8000)
			kas_operasional -= jumlah
		"honor":
			for h in hansip:
				if h != kepala:
					h.stres = minf(h.stres + 4.0, Hansip.BATAS_MOGOK)
					jumlah += GAJI_HANSIP_PER_HARI / 4
		"pungli":
			var u: Dictionary = usaha.pick_random()
			u["kepuasan"] = maxf(float(u["kepuasan"]) - 15.0, 0.0)
			jumlah = 5000
	if jumlah <= 0:
		return
	korupsi_total += jumlah
	if not korupsi_tercatat.has(j):
		korupsi_tercatat.append(j)
	if randf() < PELUANG_TANDA:
		catatan.append(TANDA_KORUPSI[j])
	if korupsi_total > 40000 and randf() < 0.3:
		catatan.append("Gosip di warung: \"Kok Pak %s baru beli motor ya…\"" % kepala.nama)


## Saat evaluasi bulanan, BPD bisa membongkar korupsi Kepala Hansip yang dibiarkan (GDD §14.2).
## Mengembalikan pengali Dana Desa: 1.0 normal, 0.5 kalau skandal terbongkar.
func _bpd_periksa_korupsi(catatan: Array[String]) -> float:
	if kepala == null or korupsi_total <= 0 or korupsi_terbukti or randf() >= PELUANG_BPD_BONGKAR:
		return 1.0
	kepercayaan = clampf(kepercayaan + PENALTI_BPD, 0.0, 100.0)
	catatan.append("SKANDAL! BPD membongkar penyelewengan %s oleh Kepala Hansip %s. Kepercayaan %d, Dana Desa dipotong." % [
		_rp(korupsi_total), kepala.nama, int(PENALTI_BPD)])
	korupsi_terbukti = true
	return POTONG_DANA_SKANDAL


func _rp(n: int) -> String:
	var s: String = str(absi(n))
	var hasil: String = ""
	while s.length() > 3:
		hasil = "." + s.substr(s.length() - 3) + hasil
		s = s.substr(0, s.length() - 3)
	return "Rp %s%s" % [s, hasil]
