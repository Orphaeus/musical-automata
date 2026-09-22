class_name Constants
## Autoload containing non-config global constants and related utlities.

## Number of ticks (16th notes) per rhythmic value.
enum Duration {
	SIXTEENTH = 1,
	EIGHTH = 2,
	DOTTED_EIGHTH = 3,
	QUARTER = 4,
	DOTTED_QUARTER = 6,
	HALF = 8,
	DOTTED_HALF = 12,
	WHOLE = 16,
}
enum ChordSize {
	TRIAD,
	SEVENTH,
	NINTH,
	ELEVENTH,
	THIRTEENTH,
}






# Compare chord masks?
# Decouple Layers (and Graphs?) further from pitch selection logic?







enum ChordType {
	MAJ,
	MIN,
	AUG,
	DIM,
	MAJ_7,
	MIN_7,
	MAJ_MIN_7,
	MIN_MAJ_7,
	DIM_7,
	MAJ_9,
	MIN_9,
	MAJ_MIN_MAJ_9,
	MAJ_MIN_MIN_9,
	MIN_MAJ_MAJ_9,
	MIN_MIN_MAJ_9,
	MIN_MIN_MIN_9,
}
enum Register {
	BASS,
	TENOR,
	ALTO,
	SOPRANO,
}
enum SeriesType {
	IONIAN,
	DORIAN,
	PHRYGIAN,
	LYDIAN,
	MIXOLYDIAN,
	AEOLIAN,
	LOCRIAN,
	HARMONIC_MINOR,
	PENTATONIC,
	BLUES,
	BLUES_M3_M7,
	WHOLE_TONE,
	OCTATONIC_WH,
	OCTATONIC_HW,
	OVERTONES,
	NONE,
}
## The 88 piano pitches mapped to integers.
enum SPNPitch {
	A0,
	Bb0,
	B0,
	C1,
	Db1,
	D1,
	Eb1,
	E1,
	F1,
	Gb1,
	G1,
	Ab1,
	A1,
	Bb1,
	B1,
	C2,
	Db2,
	D2,
	Eb2,
	E2,
	F2,
	Gb2,
	G2,
	Ab2,
	A2,
	Bb2,
	B2,
	C3,
	Db3,
	D3,
	Eb3,
	E3,
	F3,
	Gb3,
	G3,
	Ab3,
	A3,
	Bb3,
	B3,
	C4,
	Db4,
	D4,
	Eb4,
	E4,
	F4,
	Gb4,
	G4,
	Ab4,
	A4,
	Bb4,
	B4,
	C5,
	Db5,
	D5,
	Eb5,
	E5,
	F5,
	Gb5,
	G5,
	Ab5,
	A5,
	Bb5,
	B5,
	C6,
	Db6,
	D6,
	Eb6,
	E6,
	F6,
	Gb6,
	G6,
	Ab6,
	A6,
	Bb6,
	B6,
	C7,
	Db7,
	D7,
	Eb7,
	E7,
	F7,
	Gb7,
	G7,
	Ab7,
	A7,
	Bb7,
	B7,
	C8,
}
enum Tonic {
	A,
	Bb,
	B,
	C,
	Db,
	D,
	Eb,
	E,
	F,
	Gb,
	G,
	Ab,
	NONE,
}

## Lookup table for harmonic pitch patterns, condensed to a single octave. Numbers refer to indices of
## pitches in a series relative to the preceding harmonic pitch.
## NOTE: Can't count SPNPitch half steps like _SERIES_DICT because these chords should consider the
## series/key context (i.e. a seventh chord based on G in the key of C should be G7, not Gmaj7)
## NOTE: "Harmonic pitch" == "harmonic tone"; name adjusted to match "pitch" naming convention here.
const _HARMONIC_PITCH_PATTERNS: Dictionary[ChordSize, Array] = {
	ChordSize.TRIAD: [2, 2, 3], # Two steps above root, two more steps, three more steps (root again)
	ChordSize.SEVENTH: [2, 2, 2, 1],
	ChordSize.NINTH: [1, 1, 2, 2, 1],
	ChordSize.ELEVENTH: [1, 1, 1, 1, 2, 1],
	ChordSize.THIRTEENTH: [1, 1, 1, 1, 1, 1, 1] # Maybe unnecessary? Since this is just "all"
}

## Returns a set of all SPNPitches belonging to the specified chord based on the given root,
## built from the given series pitches.
static func get_harmonic_pitches(chord_size: ChordSize, root: SPNPitch, series: Array[SPNPitch]) -> Array[SPNPitch]:
	var harmonic_pitches: Array[SPNPitch]
	var pitch_idx: int = series.find(root)
	var i := 0
	while pitch_idx < series.size():
		harmonic_pitches.append(series[pitch_idx] as SPNPitch)
		var chord_pattern: Array = _HARMONIC_PITCH_PATTERNS[chord_size]
		pitch_idx += chord_pattern[i]
		i = wrapi(i + 1, 0, chord_pattern.size())
	return harmonic_pitches


## Lookup table for series pitch patterns (one octave's worth). Numbers refer to SPNPitch values
## relative to the preceding pitch in the series.
const _SERIES_PATTERNS: Dictionary[SeriesType, Array] = {
	SeriesType.IONIAN: [2, 2, 1, 2, 2, 2, 1],
	SeriesType.DORIAN: [2, 1, 2, 2, 2, 1, 2],
	SeriesType.PHRYGIAN: [1, 2, 2, 2, 1, 2, 2],
	SeriesType.LYDIAN: [2, 2, 2, 1, 2, 2, 1],
	SeriesType.MIXOLYDIAN: [2, 2, 1, 2, 2, 1, 2],
	SeriesType.AEOLIAN: [2, 1, 2, 2, 1, 2, 2],
	SeriesType.LOCRIAN: [1, 2, 2, 1, 2, 2, 2],
	SeriesType.HARMONIC_MINOR: [2, 1, 2, 2, 1, 3, 1],
	SeriesType.PENTATONIC: [2, 2, 3, 2, 3],
	SeriesType.BLUES: [3, 2, 1, 1, 3, 2],
	SeriesType.BLUES_M3_M7: [3, 1, 1, 1, 1, 3, 1, 1],
	SeriesType.WHOLE_TONE: [2, 2, 2, 2, 2, 2],
	SeriesType.OCTATONIC_WH: [2, 1, 2, 1, 2, 1, 2, 1],
	SeriesType.OCTATONIC_HW: [1, 2, 1, 2, 1, 2, 1, 2],
	SeriesType.NONE: [], # TODO: Replace with "chromatic"?
}

## Returns a set of all SPNPitches belonging to a series of the given type based on the given tonic.
static func get_series(series_type: SeriesType, tonic: Tonic) -> Array[SPNPitch]:
	var series: Array[SPNPitch] = []
	if tonic != Tonic.NONE and series_type != SeriesType.NONE: # Startup guard
		var pitch := tonic as int
		var i := 0
		while pitch < 88:
			series.append(pitch as SPNPitch)
			var series_pattern: Array = _SERIES_PATTERNS[series_type]
			pitch += series_pattern[i]
			i = wrapi(i + 1, 0, series_pattern.size())
	return series


const NOTES_FLATS: Array[String] = [
	"A",
	"Bb",
	"B",
	"C",
	"Db",
	"D",
	"Eb",
	"E",
	"F",
	"Gb",
	"G",
	"Ab",
]
const NOTES_SHARPS: Array[String] = [
	"A",
	"A#",
	"B",
	"C",
	"C#",
	"D",
	"D#",
	"E",
	"F",
	"F#",
	"G",
	"G#",
]
const OCTAVE_COLORS: Array[Color] = [
	Color(0.2, 0.2, 0.2),
	Color(0.45, 0.25, 0.65),
	Color(0.25, 0.25, 0.6),
	Color(0.2, 0.5, 0.8),
	Color(0.5, 0.8, 0.4),
	Color(0.8, 0.8, 0.4),
	Color(0.8, 0.4, 0.3),
	Color(0.5, 0.0, 0.0),
]
## Overtone series (up to 11 overtones) for first 46 pitches. A0-Ab1 have octaves inserted at
## the beginning and end of the series. A1-Db4 have an octave appended to the series.
# The pitches inserted at the beginning don't do anything if we're only checking the lowest
# layer and each layer is higher than the last...
const OVERTONES: Array[Array] = [
	[12, 24, 31, 36, 40, 43, 46, 48, 50, 52, 54, 55, 60],
	[13, 25, 32, 37, 41, 44, 47, 49, 51, 53, 55, 56, 61],
	[14, 26, 33, 38, 42, 45, 48, 50, 52, 54, 56, 57, 62],
	[15, 27, 34, 39, 43, 46, 49, 51, 53, 55, 57, 58, 63],
	[16, 28, 35, 40, 44, 47, 50, 52, 54, 56, 58, 59, 64],
	[17, 29, 36, 41, 45, 48, 51, 53, 55, 57, 59, 60, 65],
	[18, 30, 37, 42, 46, 49, 52, 54, 56, 58, 60, 61, 66],
	[19, 31, 38, 43, 47, 50, 53, 55, 57, 59, 61, 62, 67],
	[20, 32, 39, 44, 48, 51, 54, 56, 58, 60, 62, 63, 68],
	[21, 33, 40, 45, 49, 52, 55, 57, 59, 61, 63, 64, 69],
	[22, 34, 41, 46, 50, 53, 56, 58, 60, 62, 64, 65, 70],
	[23, 35, 42, 47, 51, 54, 57, 59, 61, 63, 65, 66, 71],
	[24, 31, 36, 40, 43, 46, 48, 50, 52, 54, 55, 60],
	[25, 32, 37, 41, 44, 47, 49, 51, 53, 55, 56, 61],
	[26, 33, 38, 42, 45, 48, 50, 52, 54, 56, 57, 62],
	[27, 34, 39, 43, 46, 49, 51, 53, 55, 57, 58, 63],
	[28, 35, 40, 44, 47, 50, 52, 54, 56, 58, 59, 64],
	[29, 36, 41, 45, 48, 51, 53, 55, 57, 59, 60, 65],
	[30, 37, 42, 46, 49, 52, 54, 56, 58, 60, 61, 66],
	[31, 38, 43, 47, 50, 53, 55, 57, 59, 61, 62, 67],
	[32, 39, 44, 48, 51, 54, 56, 58, 60, 62, 63, 68],
	[33, 40, 45, 49, 52, 55, 57, 59, 61, 63, 64, 69],
	[34, 41, 46, 50, 53, 56, 58, 60, 62, 64, 65, 70],
	[35, 42, 47, 51, 54, 57, 59, 61, 63, 65, 66, 71],
	[36, 43, 48, 52, 55, 58, 60, 62, 64, 66, 67, 72],
	[37, 44, 49, 53, 56, 59, 61, 63, 65, 67, 68, 73],
	[38, 45, 50, 54, 57, 60, 62, 64, 66, 68, 69, 74],
	[39, 46, 51, 55, 58, 61, 63, 65, 67, 69, 70, 75],
	[40, 47, 52, 56, 59, 62, 64, 66, 68, 70, 71, 76],
	[41, 48, 53, 57, 60, 63, 65, 67, 69, 71, 72, 77],
	[42, 49, 54, 58, 61, 64, 66, 68, 70, 72, 73, 78],
	[43, 50, 55, 59, 62, 65, 67, 69, 71, 73, 74, 79],
	[44, 51, 56, 60, 63, 66, 68, 70, 72, 74, 75, 80],
	[45, 52, 57, 61, 64, 67, 69, 71, 73, 75, 76, 81],
	[46, 53, 58, 62, 65, 68, 70, 72, 74, 76, 77, 82],
	[47, 54, 59, 63, 66, 69, 71, 73, 75, 77, 78, 83],
	[48, 55, 60, 64, 67, 70, 72, 74, 76, 78, 79, 84],
	[49, 56, 61, 65, 68, 71, 73, 75, 77, 79, 80, 85],
	[50, 57, 62, 66, 69, 72, 74, 76, 78, 80, 81, 86],
	[51, 58, 63, 67, 70, 73, 75, 77, 79, 81, 82, 87],
	[52, 59, 64, 68, 71, 74, 76, 78, 80, 82, 83, 88],
	[53, 60, 65, 69, 72, 75, 77, 79, 81, 83, 84],
	[54, 61, 66, 70, 73, 76, 78, 80, 82, 84, 85],
	[55, 62, 67, 71, 74, 77, 79, 81, 83, 85, 86],
	[56, 63, 68, 72, 75, 78, 80, 82, 84, 86, 87],
	[57, 64, 69, 73, 76, 79, 81, 83, 85, 87, 88],
]
# TODO: Recalculate these using A440
# TODO: Move to CellAudioPlayer?
## The 88 piano pitches' frequencies.
const PITCH_FREQS: Array[float] = [
	27.5, # A0
	29.1352351062041,
	30.8677063525014,
	32.7031957007054,
	34.6478289259729,
	36.7080960610095,
	38.8908730559504,
	41.2034447262056,
	43.653529064854,
	46.2493030007286,
	48.9994296881563,
	51.913087419431,
	55.0000002565109,
	58.270470484172,
	61.7354129929265,
	65.4063917064553,
	69.2956581751293,
	73.4161924644199,
	77.7817464746619,
	82.4068898367432,
	87.3070585368937,
	92.4986064328553,
	97.9988598333631,
	103.82617532309,
	110.000001026043,
	116.540941511872,
	123.4708265617,
	130.812784023,
	138.591316996625,
	146.832385613642,
	155.563493674846,
	164.813780442151,
	174.614117888159,
	184.997213728507,
	195.997720580827,
	207.652351614636,
	220.00000307813,
	233.081884110798,
	246.941654275096,
	261.625569266178,
	277.182635285985,
	293.664772596887,
	311.126988800737,
	329.627562421629,
	349.22823740506,
	369.994429182607,
	391.995442989856,
	415.304705166185,
	440.000008208348,
	466.163770395708,
	493.883310853581,
	523.251140972712,
	554.365273157437,
	587.329547932982,
	622.253980503563,
	659.255127917915,
	698.456478067605,
	739.988861816398,
	783.990889636115,
	830.609414206194,
	880.00002052087,
	932.327545139636,
	987.766626313943,
	1046.50228682614,
	1108.73055148581,
	1174.65910134438,
	1244.50796681131,
	1318.51026198514,
	1396.91296265018,
	1479.97773053517,
	1567.98178658504,
	1661.21883616004,
	1760.00004925009,
	1864.65509897571,
	1975.53326184144,
	2093.0045834137,
	2217.46111331349,
	2349.31821364559,
	2489.01594523097,
	2637.02053626891,
	2793.8259383303,
	2959.95547487508,
	3135.96358779569,
	3322.43768781537,
	3520.00011491687,
	3729.31021534431,
	3951.06654211001,
	4186.00918635025,
]

# Probably moving to an EditMenu singleton or something
const LAYER_NAME_PLACEHOLDER_TEXT := "new layer"
