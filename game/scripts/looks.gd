class_name Looks
extends RefCounted
## Which look (a game's LOOKS entry: its colours and still decorations) a stage gets.
##
## Every stage the kids can reach has its own look, in order: stage 1 → look 0, stage 2 → look 1, and so on.
## The top stage (the one that repeats, harder each time, after the last level) gets its own new look the first
## time. Each repeat after that picks one of the game's looks at random, never the one just shown, so the world
## keeps feeling fresh without anything new to learn.
##
## `stage` counts from 1 (as stage_no() does), `count` is LOOKS.size(), `repeat` is true from the second time the
## top stage starts, and `last` is the look shown just before (or -1).
static func pick(stage: int, count: int, repeat := false, last := -1) -> int:
	if count <= 1:
		return 0
	if not repeat:
		return clampi(stage - 1, 0, count - 1)
	if last < 0 or last >= count:
		return randi() % count
	var i := randi() % (count - 1)
	if i >= last:
		i += 1   # skip the look just shown
	return i
