class_name Hansip
extends RefCounted
## Data satu hansip (GDD §5, §6). Semua angka gameplay ada di const.

enum Tugas { JAGA_POS, KELILING, KETUK_TIANG, JAGA_MONITOR, LIBUR }

const NAMA_TUGAS: Array[String] = ["Jaga Pos", "Ronda Keliling", "Ketuk Tiang", "Jaga Monitor", "Libur"]

# Efek tugas per jam malam (GDD §4.1)
const BAR_PER_JAM: Array[float] = [-1.0, -4.0, -5.0, 0.0, 0.0]        # GDD: ketuk -8 → disetel -5 (terlalu kuat)
const LELAH_PER_JAM: Array[float] = [6.0, 12.0, 6.0, 5.0, 0.0]        # GDD: ketuk +3 → disetel +6
const DETEKSI_PER_TUGAS: Array[float] = [0.10, 0.40, 0.20, 0.0, 0.0]  # peluang patroli memergoki maling yang datang

# Dispatch (GDD §4)
const PELUANG_TANGKAP_DASAR: float = 0.5   # × efektivitas
const LELAH_DISPATCH: float = 5.0
const LELAH_KEJAR: float = 10.0
const STRES_GAGAL: float = 5.0

# Kelelahan (GDD §6.1)
const BATAS_CAPEK: float = 60.0
const BATAS_NGANTUK: float = 80.0
const BATAS_TUMBANG: float = 100.0
const PULIH_TUMBANG: float = 30.0
const PELUANG_KETIDURAN_PER_JAM: float = 0.2
const KOPI_EFEK: float = 15.0
const KOPI_BATAS_TIDUR: int = 3
const GORENGAN_EFEK: float = 10.0
const GORENGAN_BATAS_BEGAH: int = 4
const BONUS_NGOPI_DI_POS: float = 5.0
const TIDUR_PER_HARI: float = 40.0          # rumah Lv1 (GDD §6.1)
const TIDUR_SETELAH_RONDA: float = 0.6      # yang ronda hanya tidur siang (60% pemulihan)
const PENALTI_SUSAH_TIDUR: float = 0.8

# Stres (GDD §6.2)
const BATAS_TERTEKAN: float = 40.0
const BATAS_NGEDUMEL: float = 70.0
const BATAS_PROTES: float = 90.0
const BATAS_MOGOK: float = 100.0
const STRES_LELAH_PER_JAM: float = 5.0      # saat kelelahan >= 70
const BATAS_LELAH_STRES: float = 70.0
const STRES_KERJA_BERUNTUN: float = 5.0     # per hari kalau kerja >= 4 hari tanpa libur
const HARI_KERJA_MAKS: int = 4
const BONUS_HOBI: float = 1.5
# Healing (GDD §6.2, dibuka per level balai §26): stres, lelah (+ = capek), biaya Kas, level balai minimal
const HEALING: Dictionary[String, Dictionary] = {
	"catur": {"nama": "Main catur", "stres": 15.0, "lelah": 0.0, "biaya": 0, "level": 1},
	"pijat": {"nama": "Pijat Mbok Sum", "stres": 20.0, "lelah": -10.0, "biaya": 5000, "level": 2},
	"mancing": {"nama": "Mancing di empang", "stres": 30.0, "lelah": 0.0, "biaya": 0, "level": 3},
	"voli": {"nama": "Voli sore", "stres": 20.0, "lelah": 10.0, "biaya": 0, "level": 3},
	"nonton bola": {"nama": "Nonton bola bareng", "stres": 20.0, "lelah": 0.0, "biaya": 2000, "level": 4},
}
# Pangkat (GDD §5): Senior dibuka Balai Lv3
const PANGKAT: Array[String] = ["Anggota", "Senior", "Kepala Regu"]
const BONUS_PANGKAT: float = 0.1
const XP_SENIOR: int = 5
const MOGOK_MALAM_MIN: int = 1
const MOGOK_MALAM_MAKS: int = 3
const STRES_SETELAH_MOGOK: float = 80.0

const HOBI: Array[String] = ["catur", "mancing", "voli", "nonton bola"]
const SIFAT: Array[String] = ["Cekatan", "Penakut", "Tukang Tidur", "Jago Lobi Warga"]
const BONUS_CEKATAN: float = 0.1
const FAKTOR_TUKANG_TIDUR: float = 1.2

# Kepala Hansip (GDD §14.5–14.6): stat 1–10, trait (terlihat), sifat tersembunyi & kejujuran (tidak terlihat).
const STAT_KEPALA: Array[String] = ["kepemimpinan", "taktik", "pelatihan", "ketahanan", "wibawa"]
const TRAIT_KEPALA: Dictionary[String, String] = {
	"Mantan Tentara": "Taktik +2, tapi stres junior +10% (disiplin keras)",
	"Bapak Kos": "Stres junior −15%, tapi kadang ada yang ketiduran",
	"Tukang Ngopi": "Efek kopi untuk semua +30%",
	"Jago Silat": "Peluang tangkap +20% kalau dia ikut dikirim",
	"Galak": "Bar Maling naik 10% lebih lambat, stres junior +15%",
	"Melek Teknologi": "Akurasi CCTV +15%",
	"Mantan Maling Insaf": "Deteksi patroli +10%, warga agak curiga",
	"Pelor": "Kadang ketiduran di pos 😴",
	"Tukang Ngomel": "Laporan pagi lebih detail, stres junior +5%",
}
const SIFAT_TERSEMBUNYI: Array[String] = ["Serakah", "Loyal", "Pendendam", "Ambisius", "Tulus"]
const FAKTOR_PELOR: float = 2.0
const BONUS_JAGO_SILAT: float = 0.2
const BONUS_TUKANG_NGOPI: float = 1.3

var nama: String
var skill: int = 30
var sifat: String = ""
var hobi: String = ""
var kelelahan: float = 0.0
var stres: float = 10.0
var tugas: Tugas = Tugas.JAGA_POS
var tumbang: bool = false
var sisa_mogok: int = 0
var ketiduran: bool = false
var hari_kerja_beruntun: int = 0
var kopi_malam_ini: int = 0
var gorengan_malam_ini: int = 0
var sudah_healing: bool = false
var lembar_sprite: int = 1   # npc_XX
var kulit: int = 0
var potret: int = 1          # potret_XX
var posisi: Vector2 = Vector2.ZERO   # posisi di peta (diisi peta / dispatch)
var rt: int = 0                      # indeks RT tempat bertugas (regu pos RT itu)
var laporan: Laporan = null          # laporan yang sedang ditangani
var pangkat: int = 0
var xp: int = 0
var kendaraan: int = -1              # indeks unit di _gs().kendaraan saat dispatch
var rute: PackedVector2Array = []    # titik-titik jalan menuju lokasi laporan
var tunda_berangkat: float = 0.0     # menit bersiap sebelum berangkat (dipercepat Radio HT)
var stat: Dictionary[String, int] = {}       # stat kepala (terlihat)
var trait_kepala: Array[String] = []         # trait kepala (terlihat)
var kejujuran: int = 70                      # TERSEMBUNYI 0–100
var sifat_rahasia: Array[String] = []        # TERSEMBUNYI
var sisa_latihan: float = 0.0                # akumulasi aura Pelatihan → skill


## Isi stat & trait calon kepala (dipanggil saat hansip dibuat). Skill tinggi → stat cenderung tinggi.
func acak_profil_kepala() -> void:
	var dasar: int = 2 + skill / 15
	for s in STAT_KEPALA:
		stat[s] = clampi(dasar + randi_range(-2, 3), 1, 10)
	trait_kepala.clear()
	var pool: Array[String] = []
	pool.assign(TRAIT_KEPALA.keys())
	pool.shuffle()
	trait_kepala.assign(pool.slice(0, randi_range(1, 2)))
	if trait_kepala.has("Mantan Tentara"):
		stat["taktik"] = mini(stat["taktik"] + 2, 10)
	sifat_rahasia.clear()
	var rahasia: Array[String] = []
	rahasia.assign(SIFAT_TERSEMBUNYI)
	rahasia.shuffle()
	sifat_rahasia.assign(rahasia.slice(0, randi_range(1, 2)))
	if sifat_rahasia.has("Tulus") and sifat_rahasia.has("Serakah"):
		sifat_rahasia.erase("Tulus")
	kejujuran = randi_range(35, 100)
	if sifat_rahasia.has("Serakah"):
		kejujuran -= 35
	if sifat_rahasia.has("Tulus"):
		kejujuran += 20
	kejujuran = clampi(kejujuran, 0, 100)


func punya_trait(t: String) -> bool:
	return trait_kepala.has(t)


func bisa_ronda() -> bool:
	return not tumbang and sisa_mogok <= 0 and tugas != Tugas.LIBUR


func sedang_dispatch() -> bool:
	return laporan != null


func bisa_dikirim() -> bool:
	return bisa_ronda() and laporan == null


func peluang_tangkap() -> float:
	var p: float = PELUANG_TANGKAP_DASAR * efektivitas()
	if _gs().kepala == self and punya_trait("Jago Silat"):
		p += BONUS_JAGO_SILAT
	return clampf(p, 0.05, 0.9)


func selesai_dispatch(kejar: bool, gagal: bool) -> void:
	kelelahan = minf(kelelahan + (LELAH_KEJAR if kejar else LELAH_DISPATCH), BATAS_TUMBANG)
	if gagal:
		tambah_stres(STRES_GAGAL)
	if kelelahan >= BATAS_TUMBANG:
		tumbang = true
	laporan = null


func status_lelah() -> String:
	if tumbang:
		return tr("Tumbang")
	if kelelahan >= BATAS_NGANTUK:
		return tr("Ngantuk berat")
	if kelelahan >= BATAS_CAPEK:
		return tr("Capek")
	return tr("Segar")


func status_stres() -> String:
	if sisa_mogok > 0:
		return tr("Mogok")
	if stres >= BATAS_PROTES:
		return tr("Protes")
	if stres >= BATAS_NGEDUMEL:
		return tr("Ngedumel")
	if stres >= BATAS_TERTEKAN:
		return tr("Tertekan")
	return tr("Semangat")


## Pengali efek tugas & deteksi: skill, capek, stres, sifat.
func efektivitas() -> float:
	var e: float = 0.75 + float(skill) / 200.0
	if kelelahan >= BATAS_NGANTUK:
		e -= 0.25
	elif kelelahan >= BATAS_CAPEK:
		e -= 0.1
	if stres >= BATAS_NGEDUMEL:
		e -= 0.2
	elif stres >= BATAS_TERTEKAN:
		e -= 0.1
	if sifat == "Cekatan":
		e += BONUS_CEKATAN
	e += BONUS_PANGKAT * float(pangkat)
	return maxf(e, 0.1)


func nama_pangkat() -> String:
	return tr(PANGKAT[pangkat])


## Pengali akurasi CCTV kalau hansip ini operator Jaga Monitor (GDD §27.4).
func faktor_operator() -> float:
	if tugas != Tugas.JAGA_MONITOR or not bisa_ronda() or ketiduran or sedang_dispatch():
		return 0.0
	return 0.5 if kelelahan >= BATAS_NGANTUK else 1.0


## Dipanggil tiap jam malam saat bertugas. Mengembalikan perubahan Bar Maling.
func jalani_jam_ronda() -> float:
	if not bisa_ronda() or sedang_dispatch():
		return 0.0
	var peluang_tidur: float = PELUANG_KETIDURAN_PER_JAM * (FAKTOR_PELOR if _gs().kepala == self and punya_trait("Pelor") else 1.0)
	ketiduran = kelelahan >= BATAS_NGANTUK and randf() < peluang_tidur
	if ketiduran:
		return 0.0
	var faktor: float = (FAKTOR_TUKANG_TIDUR if sifat == "Tukang Tidur" else 1.0) * _gs().faktor_lelah(self) * _gs().pengali("lelah")
	kelelahan = minf(kelelahan + LELAH_PER_JAM[tugas] * faktor, BATAS_TUMBANG)
	if kelelahan >= BATAS_LELAH_STRES:
		tambah_stres(STRES_LELAH_PER_JAM)   # pengali perk & aura kepala diterapkan di tambah_stres
	if kelelahan >= BATAS_TUMBANG:
		tumbang = true
	return BAR_PER_JAM[tugas] * efektivitas()


func peluang_deteksi() -> float:
	if not bisa_ronda() or ketiduran or sedang_dispatch():
		return 0.0
	return DETEKSI_PER_TUGAS[tugas] * efektivitas() * _gs().faktor_deteksi()


func minum_kopi() -> void:
	kopi_malam_ini += 1
	var efek: float = KOPI_EFEK / pow(2.0, float(kopi_malam_ini - 1)) * _gs().faktor_kopi() * _gs().pengali("kopi")
	if tugas == Tugas.JAGA_POS and gorengan_malam_ini > 0 and kopi_malam_ini == 1:
		efek += BONUS_NGOPI_DI_POS
	kelelahan = maxf(kelelahan - efek, 0.0)
	_cek_pulih()


func makan_gorengan() -> void:
	gorengan_malam_ini += 1
	var efek: float = GORENGAN_EFEK * _gs().pengali("gorengan")
	if tugas == Tugas.JAGA_POS and kopi_malam_ini > 0 and gorengan_malam_ini == 1:
		efek += BONUS_NGOPI_DI_POS
	kelelahan = maxf(kelelahan - efek, 0.0)
	_cek_pulih()


## Healing (GDD §6.2): jenis = kunci HEALING. Hobi yang cocok ×1,5.
func healing(jenis: String) -> void:
	var d: Dictionary = HEALING[jenis]
	var efek: float = float(d["stres"]) * (BONUS_HOBI if hobi == jenis else 1.0) * _gs().pengali("healing")
	stres = maxf(stres - efek, 0.0)
	kelelahan = clampf(kelelahan + float(d["lelah"]), 0.0, BATAS_TUMBANG)
	sudah_healing = true
	_cek_pulih()


func tambah_xp(n: int) -> void:
	xp += n


func tambah_stres(n: float) -> void:
	if n > 0.0:
		n *= _gs().faktor_stres(self) * _gs().pengali("stres")
	stres = clampf(stres + n, 0.0, BATAS_MOGOK)


## Dipanggil pukul 05:00. Mengembalikan true kalau hansip mulai mogok.
func tutup_hari(ikut_ronda: bool) -> bool:
	var pulih: float = TIDUR_PER_HARI
	if ikut_ronda and not tumbang:
		pulih *= TIDUR_SETELAH_RONDA
		hari_kerja_beruntun += 1
	else:
		hari_kerja_beruntun = 0
	if kopi_malam_ini > KOPI_BATAS_TIDUR:
		pulih *= PENALTI_SUSAH_TIDUR
	kelelahan = maxf(kelelahan - pulih, 0.0)
	_cek_pulih()
	if hari_kerja_beruntun >= HARI_KERJA_MAKS:
		tambah_stres(STRES_KERJA_BERUNTUN)
	kopi_malam_ini = 0
	gorengan_malam_ini = 0
	sudah_healing = false
	ketiduran = false
	var mulai_mogok: bool = false
	if sisa_mogok > 0:
		sisa_mogok -= 1
		if sisa_mogok == 0:
			stres = STRES_SETELAH_MOGOK
	elif stres >= BATAS_MOGOK:
		sisa_mogok = randi_range(MOGOK_MALAM_MIN, MOGOK_MALAM_MAKS)
		mulai_mogok = true
	return mulai_mogok


func tutup_hari_cek_pulih() -> void:
	_cek_pulih()


func _cek_pulih() -> void:
	if tumbang and kelelahan < PULIH_TUMBANG:
		tumbang = false


## Akses autoload GameState lewat scene tree (agar kelas ini tetap terkompilasi di alat uji `-s`).
static func _gs() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("GameState")
