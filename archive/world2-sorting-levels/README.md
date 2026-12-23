# World 2, levels 1–3, the sorting version (archived 23 Dec 2026)

These were world 2's first three levels before the user asked for less sorting: kids sorted fruit cards into an
apple basket and a not-apple basket (`level_teach.gd`), two robots raced at sorting (`level_more.gd`), and kids
picked a rule for the baskets (`level_rule.gd`). They were replaced by the fruit shop (`game/scripts/level_shop.gd`,
`level_shop_more.gd`, `level_shop_rule.gd`), where kids serve animal customers instead.

They live outside `game/` so Godot doesn't load them. To bring one back, move it (and its `.uid`) into
`game/scripts/` and its check into `game/tests/`, and put it back in `LEVELS` in `game/scripts/world.gd`.
