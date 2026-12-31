class_name Lang
## The table's languages, and the one place a line is picked from its {en, ms, zh} words.
##
## Jawi (30 Dec 2026, for Terengganu) is the fourth: the same Malay, written in Jawi script. The lines aren't written
## into each script: each Malay (Rumi) line or name is looked up in lang/jawi.tsv (one line per row: the Rumi, a tab,
## the Jawi), so a checker can read and fix every Jawi line in one file. Spelling follows DBP (PRPM, Pedoman Umum
## Ejaan Jawi). A line not in the file yet shows in Rumi (and is listed in `missing`, for the checks).
## Jawi is drawn with Noto Naskh Arabic (fonts/), added behind the game's font, so Latin text looks as before.

const ALL := ["en", "ms", "zh", "jawi"]
const JAWI_FILE := "res://lang/jawi.tsv"
const JAWI_FONT := "res://fonts/NotoNaskhArabic.ttf"

static var _jawi := {}
static var _jawi_loaded := false
static var _font_done := false
static var missing := {}   # Rumi lines asked for in Jawi that the file doesn't have yet


## `words` in `lang`: {en, ms, zh} (and "jawi" if a line gives its own); English if that language has none.
static func pick(words: Dictionary, lang: String) -> String:
	if lang == "jawi":
		if words.has("jawi"):
			return words["jawi"]
		if words.has("ms"):
			return jawi(words["ms"])
	return words.get(lang, words.get("en", ""))


## The Jawi for a Malay (Rumi) line; the Rumi itself if the file doesn't have it yet.
static func jawi(rumi: String) -> String:
	if not _jawi_loaded:
		_load_jawi()
	if _jawi.has(rumi):
		return _jawi[rumi]
	missing[rumi] = true
	return rumi


## Whether a language is written right to left.
static func rtl(lang: String) -> bool:
	return lang == "jawi"


## Puts the Jawi font behind the game's font (once, before anything is drawn): Latin and Chinese look as before.
static func setup_font() -> void:
	if _font_done:
		return
	_font_done = true
	var jawi_font: Font = load(JAWI_FONT)
	var f := ThemeDB.fallback_font
	if jawi_font != null and f != null and not f.fallbacks.has(jawi_font):
		var list := f.fallbacks.duplicate()
		list.insert(0, jawi_font)   # (before the system fonts, so Jawi always uses this one)
		f.fallbacks = list


static func _load_jawi() -> void:
	_jawi_loaded = true
	var file := FileAccess.open(JAWI_FILE, FileAccess.READ)
	if file == null:
		push_warning("Lang: no %s" % JAWI_FILE)
		return
	while not file.eof_reached():
		var row := file.get_line()
		if row.strip_edges() == "" or row.begins_with("#"):
			continue
		var cells := row.split("\t")
		if cells.size() >= 2 and cells[1].strip_edges() != "":
			_jawi[cells[0]] = _rtl_start(cells[1].strip_edges())


## A Jawi line that starts with Latin letters ("AI boleh silap.") was laid out left to right: "AI" at the left, at the
## end of the sentence, and its full stop at the start (31 Dec 2026, from the Jawi proofreading). An invisible
## right-to-left mark in front makes the whole line read from the right. Lines all in Latin ("AI") stay as they are.
static func _rtl_start(text: String) -> String:
	var first_latin := text.unicode_at(0) < 0x0250
	var has_jawi := false
	for ch in text:
		if ch.unicode_at(0) >= 0x0600 and ch.unicode_at(0) <= 0x08FF:
			has_jawi = true
			break
	return "\u200f" + text if first_latin and has_jawi else text
