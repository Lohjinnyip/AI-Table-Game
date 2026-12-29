class_name SeatMarks
extends Node2D
## Each kid's colour at their own edge of the table (2 to 4 players; Players.COLOURS), so they can match it with the
## dots on what they taught the robot (Robot.paint_seat_dot). The user, 29 Dec 2026: seat colours, "but the seat color
## the bar doesnt look good", and "not each game have a doormat so it have to be like universal": so it sits on the
## table's rim (BeltLevel.RIM_IN to the edge), which every world has and where nothing is picked up, centred on each
## seat (the house buttons are on the diagonals, clear of every seat), upright for that kid.
## A level adds one (add_child(SeatMarks.new())); it draws once, as stamps (no cost per frame), over the level's rim.
## The look: a dot, the same as the dots on the memories, bigger (the user picked it: "keep it simple, memory dots plus
## edge dot"; a handprint and a flag were the other choices).

const RIM_MID := 519.0          # half way across the rim (498 to 540)


func _ready() -> void:
	z_index = 45   # over the level and its rim decoration, under the robot's words (57)


func _draw() -> void:
	if Players.count < 2:
		return
	for i in Players.count:
		var key := "seat mark %s" % Players.colour(i).to_html()
		Stamp.draw(self, key, Vector2.ONE * 23.0, paint.bind(i),
			Players.CENTRE + Vector2.from_angle(Players.seats[i]) * RIM_MID, Players.facing(i))
		Stamp.keep(key, self)   # drawn once: kept while this is here


## Seat i's mark, centred on (0, 0): the memory dot (Robot.paint_seat_dot), bigger.
static func paint(ci: CanvasItem, i: int) -> void:
	ci.draw_circle(Vector2.ZERO, 20.0, Color("fffaf2"))
	ci.draw_circle(Vector2.ZERO, 16.0, Players.colour(i))
