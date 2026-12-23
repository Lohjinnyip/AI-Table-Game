extends RefCounted
## The robot's memory for "What comes next?" (game 6, prediction). It counts what came after what: after the last
## two things, and after the last one thing. To guess what comes next, it uses the longest one it has seen before
## and picks what came next most often (if two are tied, the one it saw most recently). With nothing seen, it
## doesn't know ("").

var counts := {}   # context -> {kind: [count, last seen]}
var _clock := 0


func clear() -> void:
	counts.clear()
	_clock = 0


static func contexts(history: Array) -> Array[String]:
	var out: Array[String] = []
	if history.size() >= 2:
		out.append("%s|%s" % [history[-2], history[-1]])
	if history.size() >= 1:
		out.append(str(history[-1]))
	return out


## `kind` came after `history`.
func add(history: Array, kind: String) -> void:
	_clock += 1
	for ctx in contexts(history):
		if not counts.has(ctx):
			counts[ctx] = {}
		var seen: Dictionary = counts[ctx]
		var c: Array = seen.get(kind, [0, 0])
		seen[kind] = [c[0] + 1, _clock]


## Its guess for what comes after `history`, or "" if it has never seen anything like it.
func predict(history: Array) -> String:
	for ctx in contexts(history):
		if counts.has(ctx):
			var best := ""
			var best_c := [-1, -1]
			for k in counts[ctx]:
				var c: Array = counts[ctx][k]
				if c[0] > best_c[0] or (c[0] == best_c[0] and c[1] > best_c[1]):
					best = k
					best_c = c
			return best
	return ""


## Its guesses for the next n things, each guess added to the history as if it had happened.
func continue_from(history: Array, n: int) -> Array[String]:
	var h := history.duplicate()
	var out: Array[String] = []
	for i in n:
		var k := predict(h)
		out.append(k)
		if k == "":
			break
		h.append(k)
	return out
