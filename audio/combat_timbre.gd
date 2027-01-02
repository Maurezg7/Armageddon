class_name CombatTimbre
extends RefCounted
## Síntesis de efectos breves. Cada actor y ataque tiene una huella determinista.

const RATE := 22050
const WEAPONS := {
	"david": &"blade", "adan_david": &"blade", "ragnar": &"heavy", "merlin": &"energy",
	"leonidas": &"thrust", "ramses": &"energy", "musashi": &"blade", "arjuna": &"energy",
	"gilgamesh": &"heavy", "rostam": &"heavy", "sun_wukong": &"staff", "cuauhtemoc": &"staff",
	"san_martin": &"blade", "cuchulainn": &"thrust", "juana_de_arco": &"blade",
	"el_cid": &"blade", "escipion": &"thrust", "ilya_muromets": &"heavy",
	"yi_sun_sin": &"energy", "lapu_lapu": &"blade", "pachacutec": &"heavy",
	"sundiata": &"thrust", "nzinga": &"thrust", "taytu": &"energy", "zumbi": &"blade",
}
const SOVEREIGNS := {
	"neo_babylon_goliat": &"thrust", "mesopotamia_pazuzu": &"wind",
	"egipto_apofis_apep": &"hiss", "grecia_tifon": &"organic", "norte_surtr": &"forge",
	"japon_shuten_doji": &"staff", "india_vritra": &"water",
	"americas_cipactli": &"organic", "basan_og": &"heavy",
}
# Peso de grave, resonancia, aire y duración.
const COLORS := {
	&"blade": Vector4(0.16, .56, .56, .24), &"heavy": Vector4(.78, .24, .25, .38),
	&"thrust": Vector4(.31, .42, .63, .24), &"staff": Vector4(.42, .40, .23, .28),
	&"energy": Vector4(.30, .66, .19, .36), &"organic": Vector4(.60, .17, .49, .39),
	&"wind": Vector4(.27, .20, .83, .40), &"hiss": Vector4(.12, .29, .76, .33),
	&"forge": Vector4(.62, .30, .64, .41), &"water": Vector4(.46, .43, .53, .40),
}


static func render(identity: String, action: String, kind: StringName, heavy: bool) -> AudioStreamWAV:
	var profile: Vector4 = COLORS[kind]
	var random := RandomNumberGenerator.new()
	random.seed = (identity + "/" + action).hash()
	var root := random.randf_range(55.0, 115.0)
	var ring := random.randf_range(380.0, 930.0)
	var bend := random.randf_range(.5, 1.1)
	var length := profile.w + (.055 if heavy else 0.0)
	var samples := ceili(RATE * length)
	var pcm := PackedByteArray()
	pcm.resize(samples * 2)
	var bass_phase := 0.0
	var ring_phase := 0.0
	var filtered := 0.0
	for i in samples:
		var t := float(i) / RATE
		var p := t / length
		var noise := random.randf_range(-1.0, 1.0)
		filtered = lerpf(filtered, noise, .10 if kind == &"wind" or kind == &"water" else .34)
		bass_phase += TAU * root * (1.75 - p) / RATE
		ring_phase += TAU * ring * (1.0 + bend * (.5 - p)) / RATE
		var bass := sin(bass_phase) * profile.x * exp(-15.0*t)
		var metal := (sin(ring_phase) + .26*sin(ring_phase*1.73)) * profile.y * exp(-13.0*t)
		var air := (filtered + .25*noise) * profile.z * sin(PI*p) * exp(-4.0*t)
		var edge := minf(t*220.0,1.0) * minf((1.0-p)*9.0,1.0)
		pcm.encode_s16(i*2, roundi(clampf((bass+metal+air)*edge*.55,-.95,.95)*32767.0))
	var audio := AudioStreamWAV.new()
	audio.format = AudioStreamWAV.FORMAT_16_BITS
	audio.mix_rate = RATE
	audio.data = pcm
	return audio
