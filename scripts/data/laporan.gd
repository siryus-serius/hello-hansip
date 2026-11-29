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

var jenis: String = "Maling Jemuran"
var tugas: String = "maling"        # "maling" atau "teplok" (pasang lampu teplok saat mati listrik)
var rt: int = 0
var rumah: Dictionary = {}          # data rumah asli dari GameState.lokasi_rumah
var lokasi: Vector2                 # posisi sebenarnya
var lokasi_tampil: Vector2          # titik pasti atau pusat area perkiraan
var radius_perkiraan: float = 0.0   # 0 = lokasi pasti
var nama_tempat: String = ""
var sumber: Sumber = Sumber.WARGA
var palsu: bool = false
var sisa_menit: float = 60.0        # sebelum maling kabur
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


func teks_sumber() -> String:
	if tugas != "maling":
		return "Mati listrik"
	match sumber:
		Sumber.PATROLI:
			return "Patroli hansip"
		Sumber.CCTV:
			return "CCTV"
	return "Laporan warga"


func teks_status() -> String:
	match status:
		Status.MASUK:
			return "Menunggu dikirim"
		Status.MENUJU:
			return "Hansip menuju lokasi"
		Status.SISIR:
			if tugas == "genset":
				return "Menyalakan genset"
			return "Memasang teplok" if teplok() else "Menyisir area"
		Status.SELESAI:
			return "Selesai"
	return "Gagal"
