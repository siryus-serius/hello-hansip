class_name Laporan
extends RefCounted
## Satu laporan di papan dispatch (GDD §4.4–4.7).

enum Status { MASUK, MENUJU, SISIR, SELESAI, GAGAL }
enum Sumber { PATROLI, WARGA, CCTV }

const JENIS_MALING: Array[String] = ["Maling Jemuran", "Maling Ayam"]
const ALARM_PALSU: Array[String] = [
	"Ternyata kucing di genteng.",
	"Ternyata Pak RT pulang larut dari kondangan.",
	"Ternyata kambing lepas nyenggol jemuran.",
	"Ternyata angin, jemurannya cuma jatuh.",
	"Ternyata anak kos lupa kunci, manjat pagar sendiri.",
]

## Misi dari Balai Desa (tab Misi). bobot = kelangkaan relatif; kerja = menit dikerjakan 1 hansip
## (dibagi jumlah hansip yang dikirim); batas = menit sebelum misi kedaluwarsa; jam = [mulai, selesai) boleh muncul;
## stres/lelah = perubahan untuk hansip yang dikirim (negatif = pulih); massa = warga yang datang protes ke balai kalau gagal.
## gagal = perubahan kepercayaan kalau gagal (default GameState.KEPERCAYAAN_MISI_GAGAL).
const MISI: Dictionary = {
	"selokan": {"nama": "Selokan Mampet", "bobot": 30.0, "kerja": 30.0, "batas": 240.0, "jam": [6, 22],
		"kas": 3000, "percaya": 1.0, "stres": 2.0, "lelah": 6.0, "massa": 2,
		"teks": "Air selokan meluap ke jalan, warga minta dibersihkan."},
	"maling": {"nama": "Maling di Rumah", "bobot": 25.0, "kerja": 0.0, "batas": 60.0, "jam": [20, 4],
		"kas": 5000, "percaya": 2.0, "stres": 0.0, "lelah": 0.0, "massa": 3,
		"teks": "Pemilik rumah melihat orang mencurigakan masuk pekarangan."},
	"gaduh": {"nama": "Kegaduhan", "bobot": 30.0, "kerja": 15.0, "batas": 90.0, "jam": [9, 2],
		"kas": 0, "percaya": 1.5, "stres": 5.0, "lelah": 2.0, "massa": 2,
		"teks": "Tetangga nyetel dangdut kencang banget, warga sekitar nggak bisa istirahat."},
	"atap": {"nama": "Atap Bocor", "bobot": 7.0, "kerja": 60.0, "batas": 180.0, "jam": [6, 20],
		"kas": 4000, "percaya": 2.5, "stres": 3.0, "lelah": 10.0, "massa": 3,
		"teks": "Genteng melorot, air masuk rumah. Butuh tenaga (lebih cepat kalau dikirim berdua)."},
	"makan": {"nama": "Undangan Makan-makan", "bobot": 1.0, "kerja": 45.0, "batas": 120.0, "jam": [11, 21],
		"kas": 0, "percaya": 1.0, "stres": -30.0, "lelah": -15.0, "massa": 1,
		"teks": "Warga syukuran dan mengundang hansip mampir makan. Rezeki nggak boleh ditolak!"},
	"kebakaran": {"nama": "Kebakaran", "bobot": 2.0, "kerja": 40.0, "batas": 120.0, "jam": [7, 23],
		"kas": 6000, "percaya": 3.0, "stres": 6.0, "lelah": 14.0, "massa": 6, "gagal": -3.0,
		"teks": "Api dari dapur warga mulai merembet! Cepat kirim hansip bawa ember. Makin banyak yang dikirim, makin cepat padam."},
}

var jenis: String = "Maling Jemuran"
var tugas: String = "maling"        # "maling", "teplok"/"genset" (mati listrik), atau "misi" (dari Balai Desa)
var misi: String = ""               # kunci MISI kalau tugas == "misi"
var rt: int = 0
var rumah: Dictionary = {}          # data rumah asli dari GameState.lokasi_rumah
var lokasi: Vector2                 # posisi sebenarnya
var lokasi_tampil: Vector2          # titik pasti atau pusat area perkiraan
var radius_perkiraan: float = 0.0   # 0 = lokasi pasti
var nama_tempat: String = ""
var sumber: Sumber = Sumber.WARGA
var palsu: bool = false
var sisa_menit: float = 60.0        # sebelum maling kabur
var waktu_awal: float = 0.0         # sisa_menit saat laporan masuk (untuk bonus Tepat Waktu)
var sisa_sisir: float = 0.0
var status: Status = Status.MASUK
var dikirim: Array[Hansip] = []
var hasil: String = ""


func pasti() -> bool:
	return radius_perkiraan <= 0.0


func aktif() -> bool:
	return status != Status.SELESAI and status != Status.GAGAL


## Tugas non-maling saat mati listrik: "teplok" atau "genset" (tidak ada maling yang ditangkap).
func teplok() -> bool:
	return tugas == "teplok" or tugas == "genset"


func adalah_misi() -> bool:
	return tugas == "misi"


func data_misi() -> Dictionary:
	return MISI.get(misi, {})


func teks_sumber() -> String:
	if adalah_misi():
		return tr("Balai Desa")
	if tugas != "maling":
		return tr("Mati listrik")
	match sumber:
		Sumber.PATROLI:
			return tr("Patroli hansip")
		Sumber.CCTV:
			return tr("CCTV")
	return tr("Laporan warga")


func teks_status() -> String:
	match status:
		Status.MASUK:
			return tr("Menunggu dikirim")
		Status.MENUJU:
			return tr("Hansip menuju lokasi")
		Status.SISIR:
			if tugas == "genset":
				return tr("Menyalakan genset")
			if adalah_misi():
				return tr("Sedang dikerjakan")
			return tr("Memasang teplok") if teplok() else tr("Menyisir area")
		Status.SELESAI:
			return tr("Selesai")
	return tr("Gagal")
