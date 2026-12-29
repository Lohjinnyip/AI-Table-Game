class_name Things
extends RefCounted
## More picture cards than fruit: one set of things per game, so the 15 games don't all look the same
## (the user, 23 Dec 2026: "the game need more assets for all 15 games", then "new things per game").
## Works like Items: make(kind), features(item), draw(ci, item, at, r). Items forwards any kind it doesn't know
## to here, so Card and the levels can use these kinds without changes.
## Each piece fits in a circle of radius r round `at`, like the fruit. Soft crayon palette; the crayon layer adds
## the texture. Faces are two dots at most (no cameras, nothing realistic).

## Which set each game uses (the plan; a game may still pick another set).
const GAME_SET := {3: "bugs", 5: "toys", 1: "sweets", 4: "veg", 6: "shapes", 7: "pets", 8: "sea", 9: "vehicles", 10: "farm", 11: "plants",
	12: "doodles", 13: "critters", 14: "food"}

const SETS := {
	"bugs":   ["ladybird", "bee", "butterfly", "caterpillar", "snail", "beetle", "ant", "dragonfly", "grasshopper", "firefly", "spider", "pillbug"],
	"toys":   ["teddy", "duck", "car", "top", "blocks", "rocket", "yoyo", "drum", "jigsaw", "rockinghorse", "balloon", "trumpet"],
	"shapes": ["star", "heart", "moon", "circle", "square", "triangle", "diamond", "oval", "hexagon", "plus", "arrow", "drop"],
	"pets":   ["dog", "cat", "bunny", "goldfish", "bird", "turtle", "hamster", "parrot", "mouse", "lizard", "frog", "hedgehog"],
	"sea":    ["fish", "crab", "octopus", "jellyfish", "starfish", "whale", "seahorse", "shell", "dolphin", "shrimp", "pufferfish", "stingray"],
	"farm":   ["cow", "sheep", "pig", "hen", "chick", "horse", "goat", "goose", "donkey", "turkey", "rooster", "llama"],
	"sweets": ["cupcake", "donut", "lollipop", "icecream", "cookie", "candy", "cakeslice", "jelly", "macaron", "chocbar", "candycane", "pancakes"],
	"veg":    ["carrot", "corn", "peapod", "pumpkin", "mushroom", "broccoli", "potato", "eggplant", "onion", "pepper", "cabbage", "radish"],
	"vehicles": ["bus", "boat", "plane", "bike", "tractor", "train", "helicopter", "scooter", "firetruck", "submarine", "hotair", "van"],
	"plants": ["daisy", "tulip", "sunflower", "mapleleaf", "roundleaf", "longleaf", "rose", "cactus", "clover", "fern", "bluebell", "oakleaf"],
	"doodles": ["house", "tree", "umbrella", "kite", "cup", "key", "sun", "rainbow", "hat", "sock", "book", "clock"],
	"critters": ["blob", "fluff", "spiky", "longneck", "wiggle", "trio", "flutter", "cyclops", "springy", "shelly", "tufty", "stripy"],
	"food":   ["noodles", "sandwich", "juice", "riceball", "watermelon", "popsicle", "pizza", "dumpling", "satay", "friedegg", "milk", "bun"],
}

## The clues the robot can see in each set, besides colour and size, each 0 to 1.
const CLUES := {
	"bugs":   ["spots", "stripes", "wings", "legs", "shell"],
	"toys":   ["round", "soft", "wheels", "tall", "stripes"],
	"shapes": ["corners", "curvy", "points"],
	"pets":   ["fur", "feathers", "fins", "shell", "long_ears"],
	"sea":    ["fins", "legs", "claws", "stripes", "points"],
	"farm":   ["fur", "feathers", "horns", "spots", "big"],
	"sweets": ["round", "hole", "stick", "sprinkles", "cold"],
	"veg":    ["long", "leaves", "round", "bumpy", "underground"],
	"vehicles": ["wheels", "wings", "sail", "water", "big"],
	"plants": ["petals", "flower", "pointy", "long", "round"],
	"doodles": ["corners", "round", "handle", "string", "green"],
	"critters": ["eyes", "horns", "fluffy", "spikes", "long"],
	"food":   ["bowl", "bread", "drink", "cold", "fruit"],
}

const KINDS := {
	# bugs
	"ladybird":    {"set": "bugs", "colour": Color("df5454"), "size": 0.95, "clues": [1.0, 0.0, 0.0, 1.0, 0.0]},
	"bee":         {"set": "bugs", "colour": Color("f5c242"), "size": 0.95, "clues": [0.0, 1.0, 1.0, 1.0, 0.0]},
	"butterfly":   {"set": "bugs", "colour": Color("9cc9e8"), "size": 1.05, "clues": [0.5, 0.0, 1.0, 0.0, 0.0]},
	"caterpillar": {"set": "bugs", "colour": Color("9ccb69"), "size": 1.0,  "clues": [0.0, 0.5, 0.0, 1.0, 0.0]},
	"snail":       {"set": "bugs", "colour": Color("e0a27a"), "size": 1.0,  "clues": [0.0, 0.0, 0.0, 0.0, 1.0]},
	"beetle":      {"set": "bugs", "colour": Color("6f8fc4"), "size": 0.95, "clues": [0.0, 0.0, 0.0, 1.0, 0.5]},
	# toys
	"teddy":       {"set": "toys", "colour": Color("c99566"), "size": 1.0,  "clues": [0.6, 1.0, 0.0, 0.5, 0.0]},
	"duck":        {"set": "toys", "colour": Color("f7d46b"), "size": 0.95, "clues": [0.8, 0.5, 0.0, 0.3, 0.0]},
	"car":         {"set": "toys", "colour": Color("e27d8c"), "size": 1.0,  "clues": [0.2, 0.0, 1.0, 0.2, 0.0]},
	"top":         {"set": "toys", "colour": Color("8fbfe0"), "size": 0.95, "clues": [0.7, 0.0, 0.0, 0.5, 1.0]},
	"blocks":      {"set": "toys", "colour": Color("8cc084"), "size": 1.0,  "clues": [0.0, 0.0, 0.0, 0.8, 0.0]},
	"rocket":      {"set": "toys", "colour": Color("f6b48f"), "size": 1.0,  "clues": [0.3, 0.0, 0.0, 1.0, 0.5]},
	# shapes
	"star":        {"set": "shapes", "colour": Color("f5c242"), "size": 1.0, "clues": [1.0, 0.0, 1.0]},
	"heart":       {"set": "shapes", "colour": Color("e27d8c"), "size": 0.95, "clues": [0.2, 1.0, 0.5]},
	"moon":        {"set": "shapes", "colour": Color("b6a6d8"), "size": 1.0, "clues": [0.4, 1.0, 1.0]},
	"circle":      {"set": "shapes", "colour": Color("8fbfe0"), "size": 0.9, "clues": [0.0, 1.0, 0.0]},
	"square":      {"set": "shapes", "colour": Color("8cc084"), "size": 0.9, "clues": [0.8, 0.0, 0.0]},
	"triangle":    {"set": "shapes", "colour": Color("f2a649"), "size": 0.95, "clues": [0.6, 0.0, 0.6]},
	# pets
	"dog":         {"set": "pets", "colour": Color("e3bb8c"), "size": 1.0,  "clues": [1.0, 0.0, 0.0, 0.0, 0.5]},
	"cat":         {"set": "pets", "colour": Color("b9b1c9"), "size": 0.95, "clues": [1.0, 0.0, 0.0, 0.0, 0.0]},
	"bunny":       {"set": "pets", "colour": Color("dcc8b0"), "size": 0.95, "clues": [1.0, 0.0, 0.0, 0.0, 1.0]},
	"goldfish":    {"set": "pets", "colour": Color("f2a649"), "size": 0.9,  "clues": [0.0, 0.0, 1.0, 0.0, 0.0]},
	"bird":        {"set": "pets", "colour": Color("8fc7a0"), "size": 0.9,  "clues": [0.0, 1.0, 0.0, 0.0, 0.0]},
	"turtle":      {"set": "pets", "colour": Color("7fae76"), "size": 0.95, "clues": [0.0, 0.0, 0.0, 1.0, 0.0]},
	# sea animals
	"fish":        {"set": "sea", "colour": Color("f08a4b"), "size": 0.95, "clues": [1.0, 0.0, 0.0, 1.0, 0.0]},
	"crab":        {"set": "sea", "colour": Color("e9684b"), "size": 0.95, "clues": [0.0, 1.0, 1.0, 0.0, 0.0]},
	"octopus":     {"set": "sea", "colour": Color("c497d6"), "size": 1.0,  "clues": [0.0, 1.0, 0.0, 0.0, 0.0]},
	"jellyfish":   {"set": "sea", "colour": Color("e8a0c0"), "size": 0.95, "clues": [0.0, 0.5, 0.0, 0.0, 0.0]},
	"starfish":    {"set": "sea", "colour": Color("f5c242"), "size": 1.0,  "clues": [0.0, 0.0, 0.0, 0.0, 1.0]},
	"whale":       {"set": "sea", "colour": Color("6f8fc4"), "size": 1.05, "clues": [1.0, 0.0, 0.0, 0.0, 0.0]},
	# farm animals
	"cow":         {"set": "farm", "colour": Color("e6dccc"), "size": 1.0,  "clues": [1.0, 0.0, 1.0, 1.0, 1.0]},
	"sheep":       {"set": "farm", "colour": Color("e8e0d2"), "size": 1.0,  "clues": [1.0, 0.0, 0.0, 0.0, 0.6]},
	"pig":         {"set": "farm", "colour": Color("f2b7a8"), "size": 0.95, "clues": [0.3, 0.0, 0.0, 0.0, 0.6]},
	"hen":         {"set": "farm", "colour": Color("d99a6c"), "size": 1.0,  "clues": [0.0, 1.0, 0.0, 0.0, 0.3]},
	"chick":       {"set": "farm", "colour": Color("f7d46b"), "size": 0.85, "clues": [0.0, 1.0, 0.0, 0.0, 0.0]},
	"horse":       {"set": "farm", "colour": Color("b07d55"), "size": 1.0,  "clues": [1.0, 0.0, 0.0, 0.0, 1.0]},
	# sweets
	"cupcake":     {"set": "sweets", "colour": Color("f2b7c6"), "size": 1.0,  "clues": [0.5, 0.0, 0.0, 1.0, 0.0]},
	"donut":       {"set": "sweets", "colour": Color("e27d8c"), "size": 0.95, "clues": [1.0, 1.0, 0.0, 1.0, 0.0]},
	"lollipop":    {"set": "sweets", "colour": Color("b6a6d8"), "size": 1.0,  "clues": [1.0, 0.0, 1.0, 0.0, 0.0]},
	"icecream":    {"set": "sweets", "colour": Color("a8dcc0"), "size": 1.0,  "clues": [0.5, 0.0, 0.0, 0.0, 1.0]},
	"cookie":      {"set": "sweets", "colour": Color("d9a066"), "size": 0.95, "clues": [1.0, 0.0, 0.0, 0.5, 0.0]},
	"candy":       {"set": "sweets", "colour": Color("8fbfe0"), "size": 0.95, "clues": [0.5, 0.0, 0.0, 0.0, 0.0]},
	# vegetables
	"carrot":      {"set": "veg", "colour": Color("f2a649"), "size": 1.0,  "clues": [1.0, 1.0, 0.0, 0.0, 1.0]},
	"corn":        {"set": "veg", "colour": Color("f5c242"), "size": 1.0,  "clues": [1.0, 1.0, 0.0, 1.0, 0.0]},
	"peapod":      {"set": "veg", "colour": Color("9ccb69"), "size": 1.0,  "clues": [1.0, 0.0, 0.0, 1.0, 0.0]},
	"pumpkin":     {"set": "veg", "colour": Color("f08a4b"), "size": 1.0,  "clues": [0.0, 1.0, 1.0, 0.0, 0.0]},
	"mushroom":    {"set": "veg", "colour": Color("df5454"), "size": 0.95, "clues": [0.0, 0.0, 0.5, 0.0, 0.0]},
	"broccoli":    {"set": "veg", "colour": Color("6fa866"), "size": 1.0,  "clues": [0.0, 0.0, 0.5, 1.0, 0.0]},
	# vehicles
	"bus":         {"set": "vehicles", "colour": Color("f5c242"), "size": 1.0, "clues": [1.0, 0.0, 0.0, 0.0, 1.0]},
	"boat":        {"set": "vehicles", "colour": Color("df5454"), "size": 1.0, "clues": [0.0, 0.0, 1.0, 1.0, 0.5]},
	"plane":       {"set": "vehicles", "colour": Color("8fbfe0"), "size": 1.0, "clues": [0.3, 1.0, 0.0, 0.0, 1.0]},
	"bike":        {"set": "vehicles", "colour": Color("e27d8c"), "size": 1.0, "clues": [1.0, 0.0, 0.0, 0.0, 0.0]},
	"tractor":     {"set": "vehicles", "colour": Color("8cc084"), "size": 1.0, "clues": [1.0, 0.0, 0.0, 0.0, 0.8]},
	"train":       {"set": "vehicles", "colour": Color("e9684b"), "size": 1.0, "clues": [1.0, 0.0, 0.0, 0.0, 1.0]},
	# leaves and flowers
	"daisy":       {"set": "plants", "colour": Color("f2b7c6"), "size": 1.0, "clues": [1.0, 1.0, 0.0, 0.0, 0.5]},
	"tulip":       {"set": "plants", "colour": Color("e27d8c"), "size": 1.0, "clues": [0.5, 1.0, 0.5, 0.5, 0.0]},
	"sunflower":   {"set": "plants", "colour": Color("f5c242"), "size": 1.0, "clues": [1.0, 1.0, 0.0, 0.0, 1.0]},
	"mapleleaf":   {"set": "plants", "colour": Color("f08a4b"), "size": 1.0, "clues": [0.0, 0.0, 1.0, 0.0, 0.0]},
	"roundleaf":   {"set": "plants", "colour": Color("8cc084"), "size": 0.95, "clues": [0.0, 0.0, 0.0, 0.0, 1.0]},
	"longleaf":    {"set": "plants", "colour": Color("6fa866"), "size": 1.0, "clues": [0.0, 0.0, 0.5, 1.0, 0.0]},
	# doodle things
	"house":       {"set": "doodles", "colour": Color("e27d8c"), "size": 1.0, "clues": [1.0, 0.0, 0.0, 0.0, 0.0]},
	"tree":        {"set": "doodles", "colour": Color("8cc084"), "size": 1.0, "clues": [0.0, 1.0, 0.0, 0.0, 1.0]},
	"umbrella":    {"set": "doodles", "colour": Color("8fbfe0"), "size": 1.0, "clues": [0.0, 0.5, 1.0, 0.0, 0.0]},
	"kite":        {"set": "doodles", "colour": Color("f2a649"), "size": 1.0, "clues": [1.0, 0.0, 0.0, 1.0, 0.0]},
	"cup":         {"set": "doodles", "colour": Color("b6a6d8"), "size": 0.95, "clues": [0.3, 0.5, 1.0, 0.0, 0.0]},
	"key":         {"set": "doodles", "colour": Color("f5c242"), "size": 0.95, "clues": [0.3, 0.5, 0.0, 0.0, 0.0]},
	# made-up critters
	"blob":        {"set": "critters", "colour": Color("a8dcc0"), "size": 1.0, "clues": [0.5, 0.0, 0.0, 0.0, 0.0]},
	"fluff":       {"set": "critters", "colour": Color("f2b7c6"), "size": 1.0, "clues": [0.5, 0.0, 1.0, 0.0, 0.0]},
	"spiky":       {"set": "critters", "colour": Color("f5c242"), "size": 1.0, "clues": [0.2, 0.0, 0.0, 1.0, 0.0]},
	"longneck":    {"set": "critters", "colour": Color("8fbfe0"), "size": 1.0, "clues": [0.2, 0.5, 0.0, 0.0, 1.0]},
	"wiggle":      {"set": "critters", "colour": Color("c497d6"), "size": 1.0, "clues": [0.5, 0.0, 0.0, 0.0, 1.0]},
	"trio":       {"set": "critters", "colour": Color("f08a4b"), "size": 0.95, "clues": [1.0, 1.0, 0.0, 0.0, 0.0]},
	# picnic food
	"noodles":     {"set": "food", "colour": Color("8fbfe0"), "size": 1.0, "clues": [1.0, 0.0, 0.0, 0.0, 0.0]},
	"sandwich":    {"set": "food", "colour": Color("f0d3a0"), "size": 1.0, "clues": [0.0, 1.0, 0.0, 0.0, 0.0]},
	"juice":       {"set": "food", "colour": Color("f2a649"), "size": 0.95, "clues": [0.0, 0.0, 1.0, 0.5, 0.5]},
	"riceball":    {"set": "food", "colour": Color("e6dccb"), "size": 1.0, "clues": [0.0, 0.0, 0.0, 0.0, 0.0]},
	"watermelon":  {"set": "food", "colour": Color("e8656b"), "size": 1.0, "clues": [0.0, 0.0, 0.0, 0.5, 1.0]},
	"popsicle":    {"set": "food", "colour": Color("e27d8c"), "size": 1.0, "clues": [0.0, 0.0, 0.0, 1.0, 0.3]},
	# more kinds, drawn in things_more_a.gd (ThingsMoreA)
	# bugs: spots, stripes, wings, legs, shell
	"ant":          {"set": "bugs", "colour": Color("c7765a"), "size": 0.95, "clues": [0.0, 0.0, 0.0, 1.0, 0.0]},
	"dragonfly":    {"set": "bugs", "colour": Color("6cc0b8"), "size": 1.05, "clues": [0.0, 0.3, 1.0, 0.5, 0.0]},
	"grasshopper":  {"set": "bugs", "colour": Color("b5c95a"), "size": 1.0,  "clues": [0.0, 0.3, 0.5, 1.0, 0.0]},
	"firefly":      {"set": "bugs", "colour": Color("a99bd1"), "size": 0.95, "clues": [0.0, 0.5, 1.0, 1.0, 0.0]},
	"spider":       {"set": "bugs", "colour": Color("eb9db0"), "size": 1.0,  "clues": [0.0, 0.0, 0.0, 1.0, 0.0]},
	"pillbug":      {"set": "bugs", "colour": Color("9aa3b5"), "size": 0.95, "clues": [0.0, 1.0, 0.0, 0.5, 1.0]},
	# toys: round, soft, wheels, tall, stripes
	"yoyo":         {"set": "toys", "colour": Color("df5454"), "size": 0.95, "clues": [1.0, 0.0, 0.0, 0.0, 0.3]},
	"drum":         {"set": "toys", "colour": Color("6f8fc4"), "size": 1.0,  "clues": [0.6, 0.0, 0.0, 0.4, 1.0]},
	"jigsaw":       {"set": "toys", "colour": Color("b6a6d8"), "size": 0.95, "clues": [0.0, 0.0, 0.0, 0.2, 0.0]},
	"rockinghorse": {"set": "toys", "colour": Color("a8dcc0"), "size": 1.0,  "clues": [0.2, 0.0, 0.0, 0.7, 0.0]},
	"balloon":      {"set": "toys", "colour": Color("e8a0c0"), "size": 1.0,  "clues": [1.0, 0.3, 0.0, 0.6, 0.0]},
	"trumpet":      {"set": "toys", "colour": Color("f2c14e"), "size": 1.0,  "clues": [0.3, 0.0, 0.0, 0.3, 0.0]},
	# shapes: corners, curvy, points
	"diamond":      {"set": "shapes", "colour": Color("c497d6"), "size": 1.0,  "clues": [0.7, 0.0, 0.4]},
	"oval":         {"set": "shapes", "colour": Color("a8dcc0"), "size": 0.95, "clues": [0.0, 1.0, 0.0]},
	"hexagon":      {"set": "shapes", "colour": Color("e0a27a"), "size": 0.95, "clues": [1.0, 0.0, 0.2]},
	"plus":         {"set": "shapes", "colour": Color("6cc0b8"), "size": 0.95, "clues": [1.0, 0.0, 0.0]},
	"arrow":        {"set": "shapes", "colour": Color("6f8fc4"), "size": 1.0,  "clues": [0.6, 0.0, 0.5]},
	"drop":         {"set": "shapes", "colour": Color("5aa9d6"), "size": 1.0,  "clues": [0.1, 1.0, 0.5]},
	# more kinds, drawn in things_more_b.gd (ThingsMoreB)
	# pets: fur, feathers, fins, shell, long_ears
	"hamster":    {"set": "pets", "colour": Color("e9ae86"), "size": 0.9,  "clues": [1.0, 0.0, 0.0, 0.0, 0.2]},
	"parrot":     {"set": "pets", "colour": Color("df5454"), "size": 1.0,  "clues": [0.0, 1.0, 0.0, 0.0, 0.0]},
	"mouse":      {"set": "pets", "colour": Color("9fb0c4"), "size": 0.9,  "clues": [1.0, 0.0, 0.0, 0.0, 0.4]},
	"lizard":     {"set": "pets", "colour": Color("5fb3a8"), "size": 1.0,  "clues": [0.0, 0.0, 0.0, 0.4, 0.0]},
	"frog":       {"set": "pets", "colour": Color("9ccb69"), "size": 0.95, "clues": [0.0, 0.0, 0.0, 0.0, 0.0]},
	"hedgehog":   {"set": "pets", "colour": Color("a8836a"), "size": 0.95, "clues": [0.6, 0.0, 0.0, 0.3, 0.0]},
	# sea animals: fins, legs, claws, stripes, points
	"seahorse":   {"set": "sea", "colour": Color("8fd0c0"), "size": 1.0,  "clues": [1.0, 0.0, 0.0, 0.2, 0.2]},
	"shell":      {"set": "sea", "colour": Color("f2b7a8"), "size": 0.95, "clues": [0.0, 0.0, 0.0, 1.0, 0.2]},
	"dolphin":    {"set": "sea", "colour": Color("9cc9e8"), "size": 1.05, "clues": [1.0, 0.0, 0.0, 0.0, 0.0]},
	"shrimp":     {"set": "sea", "colour": Color("f6a38f"), "size": 0.95, "clues": [0.3, 1.0, 0.0, 1.0, 0.0]},
	"pufferfish": {"set": "sea", "colour": Color("c9d97a"), "size": 0.95, "clues": [1.0, 0.0, 0.0, 0.0, 1.0]},
	"stingray":   {"set": "sea", "colour": Color("c9b49a"), "size": 1.0,  "clues": [1.0, 0.0, 0.0, 0.0, 0.2]},
	# farm animals: fur, feathers, horns, spots, big
	"goat":       {"set": "farm", "colour": Color("b9a58a"), "size": 1.0, "clues": [1.0, 0.0, 1.0, 0.0, 0.5]},
	"goose":      {"set": "farm", "colour": Color("e8e1d4"), "size": 1.0, "clues": [0.0, 1.0, 0.0, 0.0, 0.4]},
	"donkey":     {"set": "farm", "colour": Color("9c98a0"), "size": 1.0, "clues": [1.0, 0.0, 0.0, 0.0, 0.8]},
	"turkey":     {"set": "farm", "colour": Color("a0705a"), "size": 1.0, "clues": [0.0, 1.0, 0.0, 0.0, 0.5]},
	"rooster":    {"set": "farm", "colour": Color("c9573f"), "size": 1.0, "clues": [0.0, 1.0, 0.0, 0.0, 0.4]},
	"llama":      {"set": "farm", "colour": Color("e6c69a"), "size": 1.0, "clues": [1.0, 0.0, 0.0, 0.0, 1.0]},
	# more kinds, drawn in things_more_c.gd (ThingsMoreC)
	# sweets
	"cakeslice":  {"set": "sweets", "colour": Color("f5d36b"), "size": 1.0,  "clues": [0.0, 0.0, 0.0, 0.3, 0.0]},
	"jelly":      {"set": "sweets", "colour": Color("7cc070"), "size": 0.95, "clues": [0.6, 0.0, 0.0, 0.0, 0.6]},
	"macaron":    {"set": "sweets", "colour": Color("e88fb4"), "size": 0.95, "clues": [1.0, 0.0, 0.0, 0.0, 0.0]},
	"chocbar":    {"set": "sweets", "colour": Color("8a5a44"), "size": 1.0,  "clues": [0.0, 0.0, 0.0, 0.0, 0.0]},
	"candycane":  {"set": "sweets", "colour": Color("df5454"), "size": 1.0,  "clues": [0.0, 0.0, 1.0, 0.0, 0.0]},
	"pancakes":   {"set": "sweets", "colour": Color("e8b86a"), "size": 1.0,  "clues": [0.8, 0.0, 0.0, 0.0, 0.0]},
	# vegetables
	"potato":     {"set": "veg", "colour": Color("b98a5e"), "size": 0.95, "clues": [0.2, 0.0, 0.6, 0.6, 1.0]},
	"eggplant":   {"set": "veg", "colour": Color("8c6bb8"), "size": 1.0,  "clues": [1.0, 0.5, 0.0, 0.0, 0.0]},
	"onion":      {"set": "veg", "colour": Color("eec27a"), "size": 0.95, "clues": [0.0, 0.3, 1.0, 0.0, 1.0]},
	"pepper":     {"set": "veg", "colour": Color("d9534f"), "size": 0.95, "clues": [0.3, 0.0, 0.6, 0.6, 0.0]},
	"cabbage":    {"set": "veg", "colour": Color("bcd98f"), "size": 1.0,  "clues": [0.0, 1.0, 1.0, 0.5, 0.0]},
	"radish":     {"set": "veg", "colour": Color("e0607e"), "size": 0.95, "clues": [0.3, 1.0, 0.8, 0.0, 1.0]},
	# picnic food
	"pizza":      {"set": "food", "colour": Color("f7d46b"), "size": 1.0,  "clues": [0.0, 0.8, 0.0, 0.0, 0.0]},
	"dumpling":   {"set": "food", "colour": Color("eed3a8"), "size": 1.0,  "clues": [0.3, 0.4, 0.0, 0.0, 0.0]},
	"satay":      {"set": "food", "colour": Color("b8743f"), "size": 1.0,  "clues": [0.3, 0.0, 0.0, 0.0, 0.0]},
	"friedegg":   {"set": "food", "colour": Color("f5b83d"), "size": 1.0,  "clues": [0.2, 0.0, 0.0, 0.0, 0.0]},
	"milk":       {"set": "food", "colour": Color("8fb6e0"), "size": 0.95, "clues": [0.0, 0.0, 1.0, 0.6, 0.0]},
	"bun":        {"set": "food", "colour": Color("f3e6d0"), "size": 1.0,  "clues": [0.3, 0.8, 0.0, 0.0, 0.0]},
	# more kinds, drawn in things_more_d.gd (ThingsMoreD)
	# vehicles: clues wheels, wings, sail, water, big
	"helicopter":  {"set": "vehicles", "colour": Color("b6a6d8"), "size": 1.0, "clues": [0.2, 0.6, 0.0, 0.0, 0.6]},
	"scooter":     {"set": "vehicles", "colour": Color("a8dcc0"), "size": 1.0, "clues": [1.0, 0.0, 0.0, 0.0, 0.1]},
	"firetruck":   {"set": "vehicles", "colour": Color("e46a63"), "size": 1.0, "clues": [1.0, 0.0, 0.0, 0.0, 1.0]},
	"submarine":   {"set": "vehicles", "colour": Color("f2a649"), "size": 1.0, "clues": [0.0, 0.0, 0.0, 1.0, 0.6]},
	"hotair":      {"set": "vehicles", "colour": Color("f2b7c6"), "size": 1.0, "clues": [0.0, 0.6, 0.0, 0.0, 0.8]},
	"van":         {"set": "vehicles", "colour": Color("6f8fc4"), "size": 1.0, "clues": [1.0, 0.0, 0.0, 0.0, 0.6]},
	# leaves and flowers: clues petals, flower, pointy, long, round
	"rose":        {"set": "plants", "colour": Color("df5454"), "size": 1.0, "clues": [1.0, 1.0, 0.0, 0.0, 0.6]},
	"cactus":      {"set": "plants", "colour": Color("7fae76"), "size": 1.0, "clues": [0.0, 0.3, 1.0, 1.0, 0.0]},
	"clover":      {"set": "plants", "colour": Color("9ccb69"), "size": 1.0, "clues": [0.0, 0.0, 0.0, 0.0, 1.0]},
	"fern":        {"set": "plants", "colour": Color("5e9a6a"), "size": 1.0, "clues": [0.0, 0.0, 0.6, 1.0, 0.0]},
	"bluebell":    {"set": "plants", "colour": Color("8fa8e0"), "size": 1.0, "clues": [1.0, 1.0, 0.0, 0.5, 0.3]},
	"oakleaf":     {"set": "plants", "colour": Color("d6b45a"), "size": 1.0, "clues": [0.0, 0.0, 0.0, 0.6, 0.5]},
	# doodle things: clues corners, round, handle, string, green
	"sun":         {"set": "doodles", "colour": Color("f7c948"), "size": 1.0, "clues": [0.0, 1.0, 0.0, 0.0, 0.0]},
	"rainbow":     {"set": "doodles", "colour": Color("e8656b"), "size": 1.0, "clues": [0.0, 0.6, 0.0, 0.0, 0.3]},
	"hat":         {"set": "doodles", "colour": Color("e3bb8c"), "size": 1.0, "clues": [0.3, 0.5, 0.0, 0.0, 0.0]},
	"sock":        {"set": "doodles", "colour": Color("a8dcc0"), "size": 1.0, "clues": [0.2, 0.4, 0.0, 0.0, 0.2]},
	"book":        {"set": "doodles", "colour": Color("df5454"), "size": 1.0, "clues": [1.0, 0.0, 0.0, 0.0, 0.0]},
	"clock":       {"set": "doodles", "colour": Color("f2b7c6"), "size": 1.0, "clues": [0.1, 1.0, 0.3, 0.0, 0.0]},
	# made-up critters: clues eyes (0.2 one, 0.5 two, 1 three), horns, fluffy, spikes, long
	"flutter":     {"set": "critters", "colour": Color("b9e0a5"), "size": 1.0, "clues": [0.5, 0.0, 0.5, 0.0, 0.0]},
	"cyclops":     {"set": "critters", "colour": Color("6fb5b0"), "size": 1.0, "clues": [0.2, 0.5, 0.0, 0.0, 0.3]},
	"springy":     {"set": "critters", "colour": Color("e8656b"), "size": 1.0, "clues": [0.5, 0.0, 0.3, 0.0, 0.7]},
	"shelly":      {"set": "critters", "colour": Color("d9a066"), "size": 1.0, "clues": [0.5, 0.0, 0.0, 0.3, 0.3]},
	"tufty":       {"set": "critters", "colour": Color("6f8fc4"), "size": 1.0, "clues": [0.5, 1.0, 0.4, 0.0, 0.0]},
	"stripy":      {"set": "critters", "colour": Color("9ccb69"), "size": 1.0, "clues": [0.5, 0.3, 0.0, 0.0, 0.8]},
}

const INK := Color("4a3b33")
const CREAM := Color("fffaf2")
const STEM := Color("7a5236")


static func has(kind: String) -> bool:
	return KINDS.has(kind)


static func kinds(set_name: String) -> Array[String]:
	var out: Array[String] = []
	for k in SETS[set_name]:
		out.append(k)
	return out


## One card: a kind with a small random change in colour and size, so no two cards are identical.
## `colour` overrides the kind's colour (for example a red star and a blue star in a pattern).
static func make(kind: String, colour := Color(0, 0, 0, 0)) -> Dictionary:
	var k: Dictionary = KINDS[kind]
	var c: Color = k["colour"] if colour.a == 0.0 else colour
	var base := c
	c = c.lightened(randf_range(0.0, 0.08)) if randf() < 0.5 else c.darkened(randf_range(0.0, 0.08))
	# plain_*: the card's picture (see Card._pic): the change is for the robot, too small to see.
	return {"kind": kind, "apple": false, "colour": c, "size": k["size"] * randf_range(0.94, 1.06),
		"plain_colour": base, "plain_size": k["size"]}


## A picture with no random change: the kind's own colour and size. Use this for anything drawn every frame
## (decor, customers, icons); make() there gives a new random tint and size each frame, so the picture jitters.
static func plain(kind: String, colour := Color(0, 0, 0, 0)) -> Dictionary:
	var k: Dictionary = KINDS[kind]
	return {"kind": kind, "apple": false, "colour": k["colour"] if colour.a == 0.0 else colour, "size": k["size"]}


## The clues the robot sees: colour (r, g, b), size, then the set's own clues (CLUES).
static func features(item: Dictionary) -> PackedFloat32Array:
	var k: Dictionary = KINDS[item["kind"]]
	var c: Color = item["colour"]
	var out := PackedFloat32Array([c.r, c.g, c.b, item["size"]])
	for v in k["clues"]:
		out.append(v)
	return out


static func draw(ci: CanvasItem, item: Dictionary, at: Vector2, r: float) -> void:
	var col: Color = item["colour"]
	r *= item["size"]
	match item["kind"]:
		"ladybird": _ladybird(ci, at, r, col)
		"bee": _bee(ci, at, r, col)
		"butterfly": _butterfly(ci, at, r, col)
		"caterpillar": _caterpillar(ci, at, r, col)
		"snail": _snail(ci, at, r, col)
		"beetle": _beetle(ci, at, r, col)
		"teddy": _teddy(ci, at, r, col)
		"duck": _duck(ci, at, r, col)
		"car": _car(ci, at, r, col)
		"top": _top(ci, at, r, col)
		"blocks": _blocks(ci, at, r, col)
		"rocket": _rocket(ci, at, r, col)
		"star": _star(ci, at, r, col)
		"heart": _heart(ci, at, r, col)
		"moon": _moon(ci, at, r, col)
		"circle": _circle(ci, at, r, col)
		"square": _square(ci, at, r, col)
		"triangle": _triangle(ci, at, r, col)
		"dog": _dog(ci, at, r, col)
		"cat": _cat(ci, at, r, col)
		"bunny": _bunny(ci, at, r, col)
		"goldfish": _goldfish(ci, at, r, col)
		"bird": _bird(ci, at, r, col)
		"turtle": _turtle(ci, at, r, col)
		"fish": _fish(ci, at, r, col)
		"crab": _crab(ci, at, r, col)
		"octopus": _octopus(ci, at, r, col)
		"jellyfish": _jellyfish(ci, at, r, col)
		"starfish": _starfish(ci, at, r, col)
		"whale": _whale(ci, at, r, col)
		"cow": _cow(ci, at, r, col)
		"sheep": _sheep(ci, at, r, col)
		"pig": _pig(ci, at, r, col)
		"hen": _hen(ci, at, r, col)
		"chick": _chick(ci, at, r, col)
		"horse": _horse(ci, at, r, col)
		"cupcake": _cupcake(ci, at, r, col)
		"donut": _donut(ci, at, r, col)
		"lollipop": _lollipop(ci, at, r, col)
		"icecream": _icecream(ci, at, r, col)
		"cookie": _cookie(ci, at, r, col)
		"candy": _candy(ci, at, r, col)
		"carrot": _carrot(ci, at, r, col)
		"corn": _corn(ci, at, r, col)
		"peapod": _peapod(ci, at, r, col)
		"pumpkin": _pumpkin(ci, at, r, col)
		"mushroom": _mushroom(ci, at, r, col)
		"broccoli": _broccoli(ci, at, r, col)
		"bus": _bus(ci, at, r, col)
		"boat": _boat(ci, at, r, col)
		"plane": _plane(ci, at, r, col)
		"bike": _bike(ci, at, r, col)
		"tractor": _tractor(ci, at, r, col)
		"train": _train(ci, at, r, col)
		"daisy": _daisy(ci, at, r, col)
		"tulip": _tulip(ci, at, r, col)
		"sunflower": _sunflower(ci, at, r, col)
		"mapleleaf": _mapleleaf(ci, at, r, col)
		"roundleaf": _roundleaf(ci, at, r, col)
		"longleaf": _longleaf(ci, at, r, col)
		"house": _house(ci, at, r, col)
		"tree": _tree(ci, at, r, col)
		"umbrella": _umbrella(ci, at, r, col)
		"kite": _kite(ci, at, r, col)
		"cup": _cup(ci, at, r, col)
		"key": _key(ci, at, r, col)
		"blob": _blob(ci, at, r, col)
		"fluff": _fluff(ci, at, r, col)
		"spiky": _spiky(ci, at, r, col)
		"longneck": _longneck(ci, at, r, col)
		"wiggle": _wiggle(ci, at, r, col)
		"trio": _trio(ci, at, r, col)
		"noodles": _noodles(ci, at, r, col)
		"sandwich": _sandwich(ci, at, r, col)
		"juice": _juice(ci, at, r, col)
		"riceball": _riceball(ci, at, r, col)
		"watermelon": _watermelon(ci, at, r, col)
		"popsicle": _popsicle(ci, at, r, col)
		_:   # the six more kinds per set (23 Dec 2026) are drawn in things_more_a..d.gd
			var _drawn: bool = ThingsMoreA.draw_kind(ci, item["kind"], at, r, col) or ThingsMoreB.draw_kind(ci, item["kind"], at, r, col) \
					or ThingsMoreC.draw_kind(ci, item["kind"], at, r, col) or ThingsMoreD.draw_kind(ci, item["kind"], at, r, col)


# ---------------------------------------------------------------- bugs

static func _ladybird(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := INK.lerp(col, 0.15)
	for s in [-1.0, 1.0]:   # legs, under the shell
		for i in 3:
			var y := (-0.25 + i * 0.38) * r
			ci.draw_line(at + Vector2(0.5 * s * r, y), at + Vector2(0.92 * s * r, y + 0.12 * r), dark, maxf(2.0, 0.08 * r))
	ci.draw_line(at + Vector2(-0.12 * r, -0.8 * r), at + Vector2(-0.32 * r, -1.02 * r), dark, maxf(2.0, 0.06 * r))
	ci.draw_line(at + Vector2(0.12 * r, -0.8 * r), at + Vector2(0.32 * r, -1.02 * r), dark, maxf(2.0, 0.06 * r))
	ci.draw_circle(at + Vector2(0, -0.62 * r), 0.32 * r, dark)                      # head
	ci.draw_circle(at + Vector2(-0.13 * r, -0.7 * r), 0.07 * r, CREAM)              # eyes
	ci.draw_circle(at + Vector2(0.13 * r, -0.7 * r), 0.07 * r, CREAM)
	ci.draw_circle(at + Vector2(0, 0.1 * r), 0.72 * r, col)                         # shell
	ci.draw_line(at + Vector2(0, -0.6 * r), at + Vector2(0, 0.8 * r), dark, maxf(2.0, 0.06 * r))
	for p in [Vector2(-0.38, -0.18), Vector2(0.38, -0.18), Vector2(-0.42, 0.32), Vector2(0.42, 0.32),
			Vector2(-0.18, 0.6), Vector2(0.18, 0.6)]:
		ci.draw_circle(at + p * r, 0.13 * r, dark)
	_shine(ci, at + Vector2(0, 0.05 * r), r * 0.85)


static func _bee(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := INK.lerp(col, 0.1)
	var wing := Color("dcecf6")
	Items._ellipse(ci, at + Vector2(-0.18 * r, -0.55 * r), 0.3 * r, 0.42 * r, wing, -0.35)   # wings, behind
	Items._ellipse(ci, at + Vector2(0.15 * r, -0.58 * r), 0.26 * r, 0.38 * r, wing.lightened(0.3), 0.3)
	for x in [-0.35, 0.0, 0.3]:   # little legs
		ci.draw_line(at + Vector2(x * r, 0.35 * r), at + Vector2((x - 0.06) * r, 0.62 * r), dark, maxf(2.0, 0.06 * r))
	var c := at + Vector2(-0.05 * r, 0.05 * r)
	var rx := 0.72 * r
	var ry := 0.48 * r
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-rx - 0.18 * r, 0.04 * r), c + Vector2(-rx + 0.1 * r, -0.1 * r),
		c + Vector2(-rx + 0.1 * r, 0.16 * r)]), dark)                                                    # sting
	Items._ellipse(ci, c, rx, ry, col)                                                                   # body
	_band(ci, c, rx, ry, -0.42 * rx, -0.18 * rx, dark)                                                   # stripes
	_band(ci, c, rx, ry, 0.06 * rx, 0.3 * rx, dark)
	ci.draw_circle(at + Vector2(0.68 * r, -0.02 * r), 0.3 * r, dark)                                     # head
	ci.draw_circle(at + Vector2(0.78 * r, -0.1 * r), 0.07 * r, CREAM)                                    # eye
	ci.draw_line(at + Vector2(0.7 * r, -0.28 * r), at + Vector2(0.86 * r, -0.62 * r), dark, maxf(2.0, 0.05 * r))
	ci.draw_circle(at + Vector2(0.86 * r, -0.62 * r), 0.06 * r, dark)
	_shine(ci, c + Vector2(0.05 * r, 0.0), r * 0.7)


static func _butterfly(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var low := col.lerp(Color("e27d8c"), 0.45)
	for s in [-1.0, 1.0]:
		Items._ellipse(ci, at + Vector2(0.46 * s * r, -0.3 * r), 0.48 * r, 0.4 * r, col, -0.5 * s)        # top wings
		Items._ellipse(ci, at + Vector2(0.34 * s * r, 0.38 * r), 0.32 * r, 0.3 * r, low, 0.5 * s)        # bottom wings
		ci.draw_circle(at + Vector2(0.55 * s * r, -0.35 * r), 0.15 * r, col.lightened(0.45))               # wing dots
		ci.draw_circle(at + Vector2(0.36 * s * r, 0.42 * r), 0.09 * r, low.lightened(0.45))
	var dark := INK.lerp(col, 0.1)
	Items._ellipse(ci, at + Vector2(0, 0.08 * r), 0.1 * r, 0.6 * r, dark)                               # body
	ci.draw_circle(at + Vector2(0, -0.56 * r), 0.13 * r, dark)
	for s in [-1.0, 1.0]:
		var tip := at + Vector2(0.3 * s * r, -0.98 * r)
		ci.draw_line(at + Vector2(0.04 * s * r, -0.64 * r), tip, dark, maxf(2.0, 0.05 * r))
		ci.draw_circle(tip, 0.06 * r, dark)


static func _caterpillar(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := INK.lerp(col, 0.15)
	var light := col.lightened(0.22)
	for i in 5:   # feet first, then the body balls from the tail to the head
		var x := (-0.78 + i * 0.34) * r
		ci.draw_circle(at + Vector2(x, 0.48 * r), 0.07 * r, dark)
	for i in 5:
		var x := (-0.78 + i * 0.34) * r
		var y := (0.18 - 0.12 * sin(i * 1.3)) * r
		ci.draw_circle(at + Vector2(x, y), 0.29 * r, col if i % 2 == 0 else light)
	var head := at + Vector2(0.72 * r, -0.2 * r)
	ci.draw_line(head + Vector2(-0.08 * r, -0.28 * r), head + Vector2(-0.2 * r, -0.6 * r), dark, maxf(2.0, 0.05 * r))
	ci.draw_line(head + Vector2(0.1 * r, -0.28 * r), head + Vector2(0.2 * r, -0.6 * r), dark, maxf(2.0, 0.05 * r))
	ci.draw_circle(head + Vector2(-0.2 * r, -0.6 * r), 0.06 * r, dark)
	ci.draw_circle(head + Vector2(0.2 * r, -0.6 * r), 0.06 * r, dark)
	ci.draw_circle(head, 0.34 * r, col.darkened(0.08))
	ci.draw_circle(head + Vector2(0.12 * r, -0.06 * r), 0.07 * r, INK)
	ci.draw_circle(head + Vector2(-0.12 * r, 0.08 * r), 0.07 * r, Color("f6b48f", 0.7))   # a little cheek
	_shine(ci, head, r * 0.45)


static func _snail(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var body := Color("e8d2a8")
	var dark := INK.lerp(body, 0.3)
	# body: a long soft foot along the bottom, rising into the head on the right
	var foot := PackedVector2Array()
	for i in 13:
		var a := lerpf(PI * 0.5, PI * 1.5, i / 12.0)
		foot.append(at + Vector2(-0.6 * r, 0.52 * r) + Vector2.from_angle(a) * 0.2 * r)
	foot.append(at + Vector2(0.55 * r, 0.32 * r))
	for i in 11:
		var a := lerpf(-PI * 0.75, PI * 0.5, i / 10.0)
		foot.append(at + Vector2(0.62 * r, 0.0) + Vector2.from_angle(a) * 0.26 * r)
	foot.append(at + Vector2(0.62 * r, 0.72 * r))
	ci.draw_colored_polygon(foot, body)
	for s in [0.0, 1.0]:   # eye stalks
		var tip := at + Vector2((0.6 + 0.2 * s) * r, -0.62 * r)
		ci.draw_line(at + Vector2((0.6 + 0.1 * s) * r, -0.15 * r), tip, body.darkened(0.08), maxf(2.0, 0.07 * r))
		ci.draw_circle(tip, 0.07 * r, dark)
	ci.draw_circle(at + Vector2(0.72 * r, 0.02 * r), 0.05 * r, dark)   # a small smile dot
	# shell: a round shell with a spiral
	var c := at + Vector2(-0.12 * r, 0.02 * r)
	ci.draw_circle(c, 0.56 * r, col)
	var spiral := PackedVector2Array()
	for i in 40:
		var t := i / 39.0
		spiral.append(c + Vector2.from_angle(-PI / 2 + t * TAU * 1.6) * (0.46 - 0.4 * t) * r)
	ci.draw_polyline(spiral, col.darkened(0.25), maxf(2.0, 0.08 * r))
	_shine(ci, c, r * 0.7)


static func _beetle(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := INK.lerp(col, 0.2)
	for s in [-1.0, 1.0]:   # legs, bent
		for i in 3:
			var y := (-0.2 + i * 0.36) * r
			var knee := at + Vector2(0.7 * s * r, y - 0.06 * r)
			ci.draw_line(at + Vector2(0.4 * s * r, y), knee, dark, maxf(2.0, 0.07 * r))
			ci.draw_line(knee, knee + Vector2(0.18 * s * r, (0.18 if i > 0 else -0.16) * r), dark, maxf(2.0, 0.07 * r))
	for s in [-1.0, 1.0]:   # feelers
		ci.draw_line(at + Vector2(0.08 * s * r, -0.78 * r), at + Vector2(0.3 * s * r, -1.02 * r), dark, maxf(2.0, 0.06 * r))
	ci.draw_circle(at + Vector2(0, -0.68 * r), 0.22 * r, dark)                    # head
	Items._ellipse(ci, at + Vector2(0, -0.42 * r), 0.36 * r, 0.16 * r, col.darkened(0.2))   # the neck plate
	Items._ellipse(ci, at + Vector2(0, 0.2 * r), 0.55 * r, 0.66 * r, col)          # the hard back
	ci.draw_line(at + Vector2(0, -0.32 * r), at + Vector2(0, 0.84 * r), col.darkened(0.25), maxf(2.0, 0.05 * r))
	Items._ellipse(ci, at + Vector2(-0.24 * r, 0.0), 0.1 * r, 0.3 * r, Color(1, 1, 1, 0.35), 0.15)   # a long shine
	ci.draw_circle(at + Vector2(-0.08 * r, -0.73 * r), 0.05 * r, CREAM)
	ci.draw_circle(at + Vector2(0.08 * r, -0.73 * r), 0.05 * r, CREAM)


# ---------------------------------------------------------------- toys

static func _teddy(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var light := col.lightened(0.35)
	var dark := col.darkened(0.45)
	for s in [-1.0, 1.0]:
		ci.draw_circle(at + Vector2(0.3 * s * r, 0.78 * r), 0.2 * r, col)          # feet
		ci.draw_circle(at + Vector2(0.3 * s * r, 0.8 * r), 0.1 * r, light)
		ci.draw_circle(at + Vector2(0.55 * s * r, 0.3 * r), 0.18 * r, col)         # arms
	Items._ellipse(ci, at + Vector2(0, 0.42 * r), 0.48 * r, 0.42 * r, col)         # body
	Items._ellipse(ci, at + Vector2(0, 0.46 * r), 0.28 * r, 0.24 * r, light)       # tummy
	for s in [-1.0, 1.0]:
		ci.draw_circle(at + Vector2(0.36 * s * r, -0.72 * r), 0.18 * r, col)       # ears
		ci.draw_circle(at + Vector2(0.36 * s * r, -0.72 * r), 0.09 * r, light)
	ci.draw_circle(at + Vector2(0, -0.36 * r), 0.44 * r, col)                      # head
	Items._ellipse(ci, at + Vector2(0, -0.22 * r), 0.2 * r, 0.15 * r, light)       # muzzle
	ci.draw_circle(at + Vector2(0, -0.27 * r), 0.06 * r, dark)                     # nose
	ci.draw_circle(at + Vector2(-0.17 * r, -0.44 * r), 0.055 * r, dark)            # eyes
	ci.draw_circle(at + Vector2(0.17 * r, -0.44 * r), 0.055 * r, dark)
	_shine(ci, at + Vector2(0, -0.36 * r), r * 0.55)


static func _duck(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var beak := Color("f2a649")
	var body := PackedVector2Array()   # a round body with a tail that tips up at the back
	for i in 17:
		var a := lerpf(0.0, PI, i / 16.0)
		body.append(at + Vector2(0.05 * r, 0.25 * r) + Vector2(cos(a) * 0.72 * r, sin(a) * 0.5 * r))
	body.append(at + Vector2(-0.9 * r, -0.12 * r))
	body.append(at + Vector2(-0.45 * r, 0.05 * r))
	body.append(at + Vector2(0.2 * r, -0.02 * r))
	body.append(at + Vector2(0.77 * r, 0.2 * r))
	ci.draw_colored_polygon(body, col)
	Items._ellipse(ci, at + Vector2(-0.08 * r, 0.3 * r), 0.36 * r, 0.18 * r, col.darkened(0.08), -0.2)   # wing
	ci.draw_circle(at + Vector2(0.3 * r, -0.36 * r), 0.36 * r, col)                                  # head
	Items._ellipse(ci, at + Vector2(0.72 * r, -0.26 * r), 0.22 * r, 0.1 * r, beak, 0.1)               # beak
	ci.draw_circle(at + Vector2(0.4 * r, -0.46 * r), 0.06 * r, INK)                                    # eye
	ci.draw_circle(at + Vector2(0.18 * r, -0.28 * r), 0.07 * r, Color("f6b48f", 0.7))                  # cheek
	_shine(ci, at + Vector2(0.3 * r, -0.36 * r), r * 0.5)


static func _car(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var glass := Color("eaf3f8")
	var wheel := Color("6b5a50")
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.38, -0.08) * r, at + Vector2(-0.2, -0.5) * r,
		at + Vector2(0.28, -0.5) * r, at + Vector2(0.48, -0.08) * r]), 0.1 * r, col.darkened(0.06))          # cabin
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.12, -0.15) * r, at + Vector2(-0.07, -0.4) * r,
		at + Vector2(0.07, -0.4) * r, at + Vector2(0.07, -0.15) * r]), 0.04 * r, glass)                       # windows
	_soft_poly(ci, PackedVector2Array([at + Vector2(0.17, -0.15) * r, at + Vector2(0.17, -0.4) * r,
		at + Vector2(0.24, -0.4) * r, at + Vector2(0.35, -0.15) * r]), 0.04 * r, glass)
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.82, -0.08) * r, at + Vector2(0.82, -0.08) * r,
		at + Vector2(0.82, 0.32) * r, at + Vector2(-0.82, 0.32) * r]), 0.12 * r, col)                         # body
	ci.draw_line(at + Vector2(-0.7, 0.02) * r, at + Vector2(0.7, 0.02) * r, col.lightened(0.3), maxf(2.0, 0.06 * r))
	ci.draw_circle(at + Vector2(0.86 * r, 0.06 * r), 0.07 * r, Color("f7d46b"))                             # light
	for x in [-0.48, 0.48]:
		ci.draw_circle(at + Vector2(x * r, 0.38 * r), 0.24 * r, wheel)
		ci.draw_circle(at + Vector2(x * r, 0.38 * r), 0.1 * r, Color("c9b8a4"))


static func _top(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var band := Color("f7d46b")
	ci.draw_line(at + Vector2(0, -0.55 * r), at + Vector2(0, -0.95 * r), STEM, maxf(3.0, 0.12 * r))    # handle
	ci.draw_circle(at + Vector2(0, -0.97 * r), 0.09 * r, STEM)
	var pts := PackedVector2Array()   # a wide rounded top that comes to a point at the bottom
	for i in 13:
		var a := lerpf(PI, TAU, i / 12.0)
		pts.append(at + Vector2(0, -0.12 * r) + Vector2(cos(a) * 0.86 * r, sin(a) * 0.5 * r))
	pts.append(at + Vector2(0.15 * r, 0.62 * r))
	pts.append(at + Vector2(0, 0.85 * r))
	pts.append(at + Vector2(-0.15 * r, 0.62 * r))
	ci.draw_colored_polygon(pts, col)
	var stripe := PackedVector2Array()   # a yellow band round the widest part
	for i in 13:
		stripe.append(at + Vector2(lerpf(-0.84, 0.84, i / 12.0) * r, (-0.16 + 0.1 * sin(i / 12.0 * PI)) * r))
	for i in 13:
		var x := lerpf(0.7, -0.7, i / 12.0)
		stripe.append(at + Vector2(x * r, (0.04 + 0.1 * sin((1.0 - i / 12.0) * PI)) * r))
	ci.draw_colored_polygon(stripe, band)
	ci.draw_circle(at + Vector2(0, 0.86 * r), 0.06 * r, STEM)   # the tip
	_shine(ci, at + Vector2(0, -0.2 * r), r * 0.8)


static func _blocks(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var cols := [col, Color("f6b48f"), Color("8fbfe0")]
	var boxes := [Vector2(-0.42, 0.42), Vector2(0.42, 0.42), Vector2(0.0, -0.38)]   # two at the bottom, one on top
	for i in 3:
		var c: Vector2 = at + boxes[i] * r
		var s := 0.38 * r
		var bc: Color = cols[i]
		_soft_poly(ci, PackedVector2Array([c + Vector2(-s, -s), c + Vector2(s, -s), c + Vector2(s, s), c + Vector2(-s, s)]),
			0.08 * r, bc)
		_soft_poly(ci, PackedVector2Array([c + Vector2(-0.6 * s, -0.6 * s), c + Vector2(0.6 * s, -0.6 * s),
			c + Vector2(0.6 * s, 0.6 * s), c + Vector2(-0.6 * s, 0.6 * s)]), 0.05 * r, bc.lightened(0.3))
		ci.draw_circle(c, 0.14 * r, bc.darkened(0.12))   # a dot, not a letter: the game speaks three languages


static func _rocket(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var fin := Color("e27d8c")
	for s in [-1.0, 1.0]:   # fins, behind
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.2 * s, 0.1) * r, at + Vector2(0.52 * s, 0.55) * r,
			at + Vector2(0.5 * s, 0.82) * r, at + Vector2(0.2 * s, 0.6) * r]), fin)
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-0.12, 0.6) * r, at + Vector2(0, 0.98) * r,
		at + Vector2(0.12, 0.6) * r]), Color("f7d46b"))   # a small flame, still
	var body := PackedVector2Array()
	for i in 13:   # a pointed nose
		var t := i / 12.0
		body.append(at + Vector2(lerpf(-0.3, 0.3, t) * r, (-0.35 - 0.6 * sin(t * PI)) * r))
	body.append(at + Vector2(0.3 * r, 0.65 * r))
	body.append(at + Vector2(-0.3 * r, 0.65 * r))
	ci.draw_colored_polygon(body, col)
	var nose := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		nose.append(at + Vector2(lerpf(-0.24, 0.24, t) * r, (-0.52 - 0.43 * sin(t * PI)) * r))
	ci.draw_colored_polygon(nose, fin)
	ci.draw_circle(at + Vector2(0, -0.08 * r), 0.17 * r, Color("c9b8a4"))   # the window
	ci.draw_circle(at + Vector2(0, -0.08 * r), 0.12 * r, Color("eaf3f8"))
	ci.draw_line(at + Vector2(-0.3, 0.38) * r, at + Vector2(0.3, 0.38) * r, col.darkened(0.15), maxf(2.0, 0.06 * r))
	_shine(ci, at + Vector2(0.05 * r, 0.1 * r), r * 0.6)


# ---------------------------------------------------------------- shapes

static func _star(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2 + i * TAU / 10.0
		pts.append(at + Vector2(0, 0.06 * r) + Vector2.from_angle(a) * (0.92 if i % 2 == 0 else 0.42) * r)
	_soft_poly(ci, pts, 0.08 * r, col)
	_shine(ci, at + Vector2(0.05 * r, 0.1 * r), r * 0.6)


static func _heart(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 40:   # the classic heart curve, scaled to fit
		var t := i * TAU / 40.0
		var x := 16.0 * pow(sin(t), 3)
		var y := -(13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t))
		pts.append(at + Vector2(x, y + 2.0) * r / 18.0)
	ci.draw_colored_polygon(pts, col)
	_shine(ci, at + Vector2(-0.1 * r, -0.1 * r), r * 0.8)


static func _moon(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	# A fat crescent: a circle with a smaller circle cut out of its right side (a thin one read as a sliver).
	var big := 0.9 * r
	var c := at + Vector2(0.12 * r, 0.0)
	var cut := c + Vector2(0.62 * r, -0.12 * r)
	var cut_r := 0.74 * r
	var pts := PackedVector2Array()
	for i in 72:   # the outer edge, outside the cut (bottom, round the left, to the top)
		var p := c + Vector2.from_angle(i * TAU / 72.0) * big
		if p.distance_to(cut) > cut_r:
			pts.append(p)
	for i in 72:   # back along the cut, inside the outer circle (top to bottom)
		var p := cut + Vector2.from_angle(TAU - i * TAU / 72.0) * cut_r
		if p.distance_to(c) < big:
			pts.append(p)
	ci.draw_colored_polygon(pts, col)
	ci.draw_circle(at + Vector2(-0.42 * r, 0.32 * r), 0.09 * r, col.darkened(0.12))   # two soft craters
	ci.draw_circle(at + Vector2(-0.2 * r, 0.6 * r), 0.06 * r, col.darkened(0.12))
	ci.draw_circle(at + Vector2(-0.5 * r, -0.2 * r), 0.11 * r, Color(1, 1, 1, 0.45))


static func _circle(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(at, 0.86 * r, col)
	_shine(ci, at, r)


static func _square(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var s := 0.72 * r
	_soft_poly(ci, PackedVector2Array([at + Vector2(-s, -s), at + Vector2(s, -s), at + Vector2(s, s), at + Vector2(-s, s)]),
		0.14 * r, col)
	_shine(ci, at, r)


static func _triangle(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 3:
		pts.append(at + Vector2(0, 0.14 * r) + Vector2.from_angle(-PI / 2 + i * TAU / 3.0) * 0.86 * r)
	_soft_poly(ci, pts, 0.14 * r, col)
	_shine(ci, at + Vector2(0.05 * r, 0.2 * r), r * 0.7)


# ---------------------------------------------------------------- pets

static func _dog(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var ear := col.darkened(0.3)
	var light := col.lightened(0.4)
	Items._ellipse(ci, at + Vector2(0, 0.5) * r, 0.46 * r, 0.4 * r, col)              # body
	for s in [-1.0, 1.0]:
		ci.draw_circle(at + Vector2(0.22 * s, 0.82) * r, 0.14 * r, light)            # paws
	ci.draw_circle(at + Vector2(0, -0.22) * r, 0.48 * r, col)                         # head
	for s in [-1.0, 1.0]:
		Items._ellipse(ci, at + Vector2(0.48 * s, -0.16) * r, 0.15 * r, 0.33 * r, ear, -0.25 * s)   # floppy ears
	Items._ellipse(ci, at + Vector2(0, -0.04) * r, 0.25 * r, 0.18 * r, light)        # muzzle
	Items._ellipse(ci, at + Vector2(0, -0.12) * r, 0.09 * r, 0.06 * r, INK)          # nose
	_eyes(ci, at + Vector2(0, -0.34) * r, 0.18 * r, 0.055 * r)
	_shine(ci, at + Vector2(0, -0.22) * r, r * 0.55)


static func _cat(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.25)
	var tail := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		tail.append(at + Vector2(0.3 + 0.55 * sin(t * 1.9), 0.72 - 0.75 * t) * r)
	ci.draw_polyline(tail, col, 0.13 * r)
	ci.draw_circle(tail[tail.size() - 1], 0.065 * r, col)
	Items._ellipse(ci, at + Vector2(0, 0.5) * r, 0.42 * r, 0.38 * r, col)             # body
	for s in [-1.0, 1.0]:
		ci.draw_circle(at + Vector2(0.18 * s, 0.84) * r, 0.12 * r, col.lightened(0.3))   # paws
		_soft_poly(ci, PackedVector2Array([at + Vector2(0.14 * s, -0.5) * r, at + Vector2(0.42 * s, -0.86) * r,
			at + Vector2(0.48 * s, -0.36) * r]), 0.05 * r, col)                       # ears
		_soft_poly(ci, PackedVector2Array([at + Vector2(0.24 * s, -0.5) * r, at + Vector2(0.4 * s, -0.72) * r,
			at + Vector2(0.42 * s, -0.46) * r]), 0.03 * r, Color("f2b7a8"))
	ci.draw_circle(at + Vector2(0, -0.2) * r, 0.46 * r, col)                          # head
	for x in [-0.1, 0.0, 0.1]:                                                         # stripes on the forehead
		ci.draw_line(at + Vector2(x, -0.62) * r, at + Vector2(x, -0.48) * r, dark, maxf(2.0, 0.05 * r))
	_eyes(ci, at + Vector2(0, -0.24) * r, 0.18 * r, 0.06 * r)
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-0.06, -0.08) * r, at + Vector2(0.06, -0.08) * r,
		at + Vector2(0, 0.0) * r]), Color("e27d8c"))                                    # nose
	for s in [-1.0, 1.0]:                                                              # whiskers
		for k in [-1.0, 1.0]:
			ci.draw_line(at + Vector2(0.14 * s, -0.04 + 0.03 * k) * r, at + Vector2(0.5 * s, -0.08 + 0.09 * k) * r,
				Color(INK, 0.45), maxf(1.5, 0.025 * r))
	_shine(ci, at + Vector2(0, -0.2) * r, r * 0.55)


static func _bunny(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var pink := Color("f2b7a8")
	for s in [-1.0, 1.0]:
		Items._ellipse(ci, at + Vector2(0.17 * s, -0.66) * r, 0.13 * r, 0.36 * r, col, 0.15 * s)     # long ears
		Items._ellipse(ci, at + Vector2(0.17 * s, -0.64) * r, 0.06 * r, 0.25 * r, pink, 0.15 * s)
	Items._ellipse(ci, at + Vector2(0, 0.52) * r, 0.44 * r, 0.38 * r, col)            # body
	for s in [-1.0, 1.0]:
		Items._ellipse(ci, at + Vector2(0.24 * s, 0.84) * r, 0.16 * r, 0.1 * r, col.lightened(0.3))   # feet
	ci.draw_circle(at + Vector2(0, -0.1) * r, 0.4 * r, col)                           # head
	_eyes(ci, at + Vector2(0, -0.16) * r, 0.16 * r, 0.055 * r)
	Items._ellipse(ci, at + Vector2(0, 0.0) * r, 0.06 * r, 0.045 * r, Color("e27d8c"))   # nose
	for s in [-1.0, 1.0]:
		ci.draw_circle(at + Vector2(0.24 * s, 0.04) * r, 0.07 * r, Color(pink, 0.7))   # cheeks
	_shine(ci, at + Vector2(0, -0.1) * r, r * 0.5)


static func _goldfish(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var fin := col.darkened(0.15)
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.4, 0.0) * r, at + Vector2(-0.92, -0.42) * r,
		at + Vector2(-0.76, 0.0) * r, at + Vector2(-0.92, 0.42) * r]), 0.07 * r, fin)   # tail
	Items._ellipse(ci, at + Vector2(0.0, -0.36) * r, 0.24 * r, 0.1 * r, fin, -0.3)        # top fin
	Items._ellipse(ci, at + Vector2(0.05, 0.0) * r, 0.58 * r, 0.4 * r, col)              # body
	Items._ellipse(ci, at + Vector2(0.02, 0.14) * r, 0.15 * r, 0.08 * r, fin, 0.5)        # side fin
	ci.draw_circle(at + Vector2(0.36, -0.08) * r, 0.1 * r, CREAM)                        # eye
	ci.draw_circle(at + Vector2(0.38, -0.08) * r, 0.055 * r, INK)
	ci.draw_arc(at + Vector2(0.74, -0.5) * r, 0.08 * r, 0, TAU, 16, Color("9cc9e8"), maxf(2.0, 0.035 * r))   # bubbles
	ci.draw_arc(at + Vector2(0.62, -0.76) * r, 0.05 * r, 0, TAU, 12, Color("9cc9e8"), maxf(2.0, 0.03 * r))
	_shine(ci, at + Vector2(0.1, 0.0) * r, r * 0.6)


static func _bird(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.2)
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.28, 0.32) * r, at + Vector2(-0.86, 0.74) * r,
		at + Vector2(-0.66, 0.84) * r, at + Vector2(-0.12, 0.48) * r]), 0.05 * r, dark)   # tail
	for x in [-0.05, 0.12]:                                                              # feet
		ci.draw_line(at + Vector2(x, 0.56) * r, at + Vector2(x + 0.04, 0.78) * r, Color("eeb050"), maxf(2.0, 0.05 * r))
	Items._ellipse(ci, at + Vector2(-0.02, 0.16) * r, 0.5 * r, 0.44 * r, col, -0.4)      # body
	Items._ellipse(ci, at + Vector2(0.1, 0.3) * r, 0.28 * r, 0.26 * r, col.lightened(0.35))   # belly
	Items._ellipse(ci, at + Vector2(-0.2, 0.14) * r, 0.3 * r, 0.17 * r, dark, -0.55)     # wing
	ci.draw_circle(at + Vector2(0.24, -0.36) * r, 0.33 * r, col)                         # head
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.5, -0.42) * r, at + Vector2(0.76, -0.32) * r,
		at + Vector2(0.5, -0.22) * r]), Color("eeb050"))                                   # beak
	ci.draw_circle(at + Vector2(0.33, -0.44) * r, 0.06 * r, INK)
	ci.draw_circle(at + Vector2(0.2, -0.26) * r, 0.07 * r, Color("f6b48f", 0.7))
	_shine(ci, at + Vector2(0.24, -0.36) * r, r * 0.45)


static func _turtle(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var skin := Color("c4d48a")
	for x in [-0.42, 0.34]:
		Items._ellipse(ci, at + Vector2(x, 0.42) * r, 0.14 * r, 0.18 * r, skin)          # legs
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-0.6, 0.24) * r, at + Vector2(-0.86, 0.36) * r,
		at + Vector2(-0.6, 0.36) * r]), skin)                                              # tail
	ci.draw_circle(at + Vector2(0.72, 0.06) * r, 0.2 * r, skin)                          # head
	ci.draw_circle(at + Vector2(0.78, 0.0) * r, 0.05 * r, INK)
	var dome := PackedVector2Array()
	for i in 17:
		var a := lerpf(PI, TAU, i / 16.0)
		dome.append(at + Vector2(-0.04, 0.32) * r + Vector2(cos(a) * 0.68, sin(a) * 0.66) * r)
	ci.draw_colored_polygon(dome, col)
	ci.draw_line(at + Vector2(-0.7, 0.32) * r, at + Vector2(0.62, 0.32) * r, col.darkened(0.2), maxf(3.0, 0.1 * r))
	for p in [Vector2(-0.34, 0.06), Vector2(0.02, -0.12), Vector2(0.32, 0.08), Vector2(-0.04, 0.16)]:
		ci.draw_circle(at + p * r, 0.12 * r, col.lightened(0.25))                        # shell pattern
	_shine(ci, at + Vector2(0.0, -0.05) * r, r * 0.6)


# ---------------------------------------------------------------- sea animals

static func _fish(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var fin := col.darkened(0.15)
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.45, 0.0) * r, at + Vector2(-0.9, -0.36) * r,
		at + Vector2(-0.9, 0.36) * r]), 0.08 * r, fin)                                     # tail
	Items._ellipse(ci, at + Vector2(-0.02, -0.38) * r, 0.26 * r, 0.12 * r, fin)          # top fin
	var c := at + Vector2(0.05, 0.0) * r
	Items._ellipse(ci, c, 0.6 * r, 0.42 * r, col)                                         # body
	_band(ci, c, 0.6 * r, 0.42 * r, -0.36 * r, -0.24 * r, CREAM)                          # cream stripes
	_band(ci, c, 0.6 * r, 0.42 * r, 0.08 * r, 0.2 * r, CREAM)
	ci.draw_circle(at + Vector2(0.42, -0.08) * r, 0.09 * r, CREAM)
	ci.draw_circle(at + Vector2(0.44, -0.08) * r, 0.05 * r, INK)
	_shine(ci, c + Vector2(0.15, 0.0) * r, r * 0.55)


static func _crab(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.2)
	for s in [-1.0, 1.0]:
		for i in 3:                                                                        # legs
			var y := 0.18 + i * 0.16
			var knee := at + Vector2(0.72 * s, y - 0.02) * r
			ci.draw_line(at + Vector2(0.4 * s, y - 0.06) * r, knee, dark, maxf(2.0, 0.07 * r))
			ci.draw_line(knee, knee + Vector2(0.12 * s, 0.18) * r, dark, maxf(2.0, 0.07 * r))
		ci.draw_line(at + Vector2(0.3 * s, -0.05) * r, at + Vector2(0.56 * s, -0.38) * r, dark, maxf(3.0, 0.09 * r))   # arms
		ci.draw_circle(at + Vector2(0.62 * s, -0.52) * r, 0.2 * r, col)                   # claws, with a notch
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.62 * s, -0.52) * r, at + Vector2(0.7 * s, -0.78) * r,
			at + Vector2(0.88 * s, -0.66) * r]), CREAM)
		ci.draw_line(at + Vector2(0.12 * s, -0.2) * r, at + Vector2(0.16 * s, -0.46) * r, dark, maxf(2.0, 0.05 * r))   # eye stalks
		ci.draw_circle(at + Vector2(0.16 * s, -0.5) * r, 0.08 * r, CREAM)
		ci.draw_circle(at + Vector2(0.17 * s, -0.5) * r, 0.045 * r, INK)
	Items._ellipse(ci, at + Vector2(0, 0.14) * r, 0.52 * r, 0.36 * r, col)               # body
	ci.draw_arc(at + Vector2(0, 0.12) * r, 0.16 * r, 0.4, PI - 0.4, 10, dark, maxf(2.0, 0.04 * r))   # smile
	_shine(ci, at + Vector2(0, 0.14) * r, r * 0.6)


static func _octopus(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	for i in 4:                                                                            # four curly legs
		var x0 := -0.36 + i * 0.24
		var dirn := -1.0 if i < 2 else 1.0
		var leg := PackedVector2Array()
		for k in 9:
			var t := k / 8.0
			leg.append(at + Vector2(x0 + dirn * 0.22 * t + 0.06 * sin(t * 6.0) * dirn, 0.1 + 0.66 * t) * r)
		ci.draw_polyline(leg, col, 0.17 * r)
		ci.draw_circle(leg[8], 0.085 * r, col)
	Items._ellipse(ci, at + Vector2(0, -0.22) * r, 0.5 * r, 0.52 * r, col)              # head
	Items._ellipse(ci, at + Vector2(0, 0.18) * r, 0.5 * r, 0.16 * r, col)
	for p in [Vector2(-0.24, -0.5), Vector2(0.22, -0.56), Vector2(0.02, -0.62)]:
		ci.draw_circle(at + p * r, 0.06 * r, col.lightened(0.3))                          # spots
	_eyes(ci, at + Vector2(0, -0.16) * r, 0.18 * r, 0.065 * r)
	ci.draw_circle(at + Vector2(-0.3, 0.0) * r, 0.07 * r, Color("e27d8c", 0.5))
	ci.draw_circle(at + Vector2(0.3, 0.0) * r, 0.07 * r, Color("e27d8c", 0.5))
	_shine(ci, at + Vector2(0, -0.25) * r, r * 0.6)


static func _jellyfish(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var light := col.lightened(0.3)
	for i in 5:                                                                            # wavy tentacles
		var x0 := -0.36 + i * 0.18
		var line := PackedVector2Array()
		for k in 10:
			var t := k / 9.0
			line.append(at + Vector2(x0 + 0.06 * sin(t * 8.0 + i), 0.05 + 0.82 * t) * r)
		ci.draw_polyline(line, light if i % 2 == 0 else col, maxf(2.5, 0.07 * r))
	var dome := PackedVector2Array()
	for i in 17:
		var a := lerpf(PI, TAU, i / 16.0)
		dome.append(at + Vector2(0, 0.08) * r + Vector2(cos(a) * 0.62, sin(a) * 0.62) * r)
	ci.draw_colored_polygon(dome, col)
	for i in 5:                                                                            # scalloped rim
		ci.draw_circle(at + Vector2(-0.5 + i * 0.25, 0.1) * r, 0.13 * r, col)
	for p in [Vector2(-0.3, -0.25), Vector2(0.28, -0.3), Vector2(0.0, -0.4)]:
		ci.draw_circle(at + p * r, 0.06 * r, light)
	_eyes(ci, at + Vector2(0, -0.08) * r, 0.16 * r, 0.055 * r)
	_shine(ci, at + Vector2(0, -0.2) * r, r * 0.6)


static func _starfish(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2 + i * TAU / 10.0
		pts.append(at + Vector2(0, 0.06 * r) + Vector2.from_angle(a) * (0.78 if i % 2 == 0 else 0.42) * r)
	_soft_poly(ci, pts, 0.15 * r, col)
	for i in 5:                                                                            # dots along each arm
		var a := -PI / 2 + i * TAU / 5.0
		for d in [0.26, 0.46]:
			ci.draw_circle(at + Vector2(0, 0.06 * r) + Vector2.from_angle(a) * d * r, 0.05 * r, col.lightened(0.35))
	_eyes(ci, at + Vector2(0, 0.02) * r, 0.12 * r, 0.05 * r)


static func _whale(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var spout := Color("9cc9e8")
	for x in [-0.12, 0.0, 0.12]:                                                           # the spout
		ci.draw_line(at + Vector2(0.28, -0.38) * r, at + Vector2(0.28 + x * 1.6, -0.82 + absf(x)) * r, spout, maxf(2.5, 0.07 * r))
	Items._ellipse(ci, at + Vector2(-0.82, -0.28) * r, 0.2 * r, 0.09 * r, col, -0.9)    # tail fluke
	Items._ellipse(ci, at + Vector2(-0.68, -0.34) * r, 0.2 * r, 0.09 * r, col, 0.6)
	ci.draw_line(at + Vector2(-0.55, 0.0) * r, at + Vector2(-0.74, -0.26) * r, col, 0.16 * r)
	var body := PackedVector2Array()
	for i in 25:
		var a := lerpf(0.0, TAU, i / 24.0)
		var squash := 0.44 if sin(a) > 0.0 else 0.4
		body.append(at + Vector2(0.06, 0.16) * r + Vector2(cos(a) * 0.66, sin(a) * squash) * r)
	ci.draw_colored_polygon(body, col)
	Items._ellipse(ci, at + Vector2(0.12, 0.38) * r, 0.46 * r, 0.16 * r, col.lightened(0.4))   # belly
	Items._ellipse(ci, at + Vector2(0.0, 0.32) * r, 0.18 * r, 0.08 * r, col.darkened(0.15), 0.5)   # flipper
	ci.draw_circle(at + Vector2(0.4, 0.06) * r, 0.055 * r, INK)
	ci.draw_circle(at + Vector2(0.5, 0.2) * r, 0.07 * r, Color("e27d8c", 0.45))
	_shine(ci, at + Vector2(0.1, 0.05) * r, r * 0.6)


# ---------------------------------------------------------------- farm animals

## Cute side view, facing right (redrawn 29 Dec 2026: the user couldn't tell the front-view heads apart from a
## distance): a long white body on four legs with big dark patches, a pink udder, a tail with a tuft, and a head with
## little horns and a pink muzzle.
static func _cow(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var patch := Color("5e4c44")
	var pink := Color("f2a7a0")
	ci.draw_polyline(PackedVector2Array([at + Vector2(-0.66, -0.02) * r, at + Vector2(-0.8, 0.2) * r,
		at + Vector2(-0.8, 0.36) * r]), col.darkened(0.1), maxf(2.0, 0.06 * r))           # tail
	ci.draw_circle(at + Vector2(-0.8, 0.4) * r, 0.07 * r, patch)                          # its tuft
	for x in [-0.5, -0.3, 0.2, 0.4]:                                                       # legs and hooves
		ci.draw_line(at + Vector2(x, 0.3) * r, at + Vector2(x, 0.68) * r, col.darkened(0.04), 0.15 * r)
		Items._ellipse(ci, at + Vector2(x, 0.72) * r, 0.08 * r, 0.06 * r, patch)
	Items._ellipse(ci, at + Vector2(0.1, 0.4) * r, 0.11 * r, 0.08 * r, pink)             # udder
	Items._ellipse(ci, at + Vector2(-0.08, 0.1) * r, 0.62 * r, 0.32 * r, col)            # body
	Items._ellipse(ci, at + Vector2(-0.32, 0.02) * r, 0.2 * r, 0.15 * r, patch, 0.3)     # big patches
	Items._ellipse(ci, at + Vector2(0.18, 0.16) * r, 0.16 * r, 0.13 * r, patch, -0.4)
	ci.draw_circle(at + Vector2(-0.5, 0.24) * r, 0.07 * r, patch)
	ci.draw_circle(at + Vector2(0.56, -0.5) * r, 0.065 * r, Color("efd9a6"))             # horn
	Items._ellipse(ci, at + Vector2(0.4, -0.34) * r, 0.14 * r, 0.07 * r, patch, -0.5)    # ear
	Items._ellipse(ci, at + Vector2(0.62, -0.24) * r, 0.26 * r, 0.25 * r, col)           # head
	Items._ellipse(ci, at + Vector2(0.54, -0.4) * r, 0.1 * r, 0.07 * r, patch, 0.3)      # a patch on the head
	Items._ellipse(ci, at + Vector2(0.8, -0.13) * r, 0.15 * r, 0.13 * r, pink)           # muzzle
	ci.draw_circle(at + Vector2(0.86, -0.15) * r, 0.03 * r, pink.darkened(0.3))
	_side_face(ci, at + Vector2(0.64, -0.3) * r, 0.075 * r, at + Vector2(0.72, -0.03) * r, 0.055 * r)
	_shine(ci, at + Vector2(-0.1, 0.0) * r, r * 0.5)


## Cute front view, big (the user: "the sheep good but its too small"): a big fluffy wool cloud on short legs, a
## light face (not dark, so the eyes don't glow), ears out sideways and a woolly fringe.
static func _sheep(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var face := Color("f0d6c2")
	var leg := Color("8a7262")
	for x in [-0.28, 0.28]:
		ci.draw_line(at + Vector2(x, 0.55) * r, at + Vector2(x, 0.92) * r, leg, maxf(3.0, 0.13 * r))   # legs
	for i in 14:                                                                           # wool: puffs round a middle
		var a := i * TAU / 14.0
		ci.draw_circle(at + Vector2(0, 0.08) * r + Vector2(cos(a) * 0.66, sin(a) * 0.54) * r, 0.27 * r, col.darkened(0.06))
	Items._ellipse(ci, at + Vector2(0, 0.08) * r, 0.7 * r, 0.6 * r, col)
	for s in [-1.0, 1.0]:
		Items._ellipse(ci, at + Vector2(0.44 * s, -0.12) * r, 0.19 * r, 0.1 * r, face.darkened(0.1), 0.3 * s)   # ears
	Items._ellipse(ci, at + Vector2(0, -0.06) * r, 0.36 * r, 0.38 * r, face)            # face
	for i in 5:
		ci.draw_circle(at + Vector2(-0.24 + i * 0.12, -0.42) * r, 0.13 * r, col)         # a woolly fringe
	_cute_face(ci, at + Vector2(0, -0.1) * r, 0.16 * r, 0.09 * r, at + Vector2(0, 0.16) * r, 0.07 * r)
	_shine(ci, at + Vector2(0.15, 0.2) * r, r * 0.7)


## Cute side view, facing right: a big round pink body on four short legs, a curly tail, a folded ear and a big flat
## snout at the front (the pig's shape from a distance).
static func _pig(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.16)
	ci.draw_arc(at + Vector2(-0.74, -0.04) * r, 0.11 * r, -PI * 0.2, PI * 1.4, 12, dark, maxf(2.0, 0.06 * r))   # curly tail
	for x in [-0.42, -0.2, 0.18, 0.38]:                                                    # short legs
		ci.draw_line(at + Vector2(x, 0.34) * r, at + Vector2(x, 0.68) * r, col.darkened(0.06), 0.16 * r)
		Items._ellipse(ci, at + Vector2(x, 0.72) * r, 0.08 * r, 0.05 * r, dark.darkened(0.15))
	Items._ellipse(ci, at + Vector2(-0.06, 0.08) * r, 0.66 * r, 0.42 * r, col)           # body
	ci.draw_circle(at + Vector2(0.5, -0.08) * r, 0.33 * r, col)                           # head
	_soft_poly(ci, PackedVector2Array([at + Vector2(0.32, -0.34) * r, at + Vector2(0.5, -0.36) * r,
		at + Vector2(0.48, -0.1) * r]), 0.04 * r, dark)                                   # folded ear
	Items._ellipse(ci, at + Vector2(0.84, 0.0) * r, 0.1 * r, 0.15 * r, dark)             # snout
	ci.draw_circle(at + Vector2(0.86, -0.05) * r, 0.03 * r, dark.darkened(0.4))
	ci.draw_circle(at + Vector2(0.86, 0.05) * r, 0.03 * r, dark.darkened(0.4))
	_side_face(ci, at + Vector2(0.6, -0.16) * r, 0.075 * r, at + Vector2(0.66, 0.13) * r, 0.055 * r)
	_shine(ci, at + Vector2(-0.1, -0.05) * r, r * 0.6)


static func _hen(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var red := Color("df5454")
	for x in [-0.1, 0.14]:                                                                 # legs
		ci.draw_line(at + Vector2(x, 0.56) * r, at + Vector2(x, 0.84) * r, Color("eeb050"), maxf(2.5, 0.06 * r))
	for i in 3:                                                                            # tail feathers
		Items._ellipse(ci, at + Vector2(-0.56 + i * 0.05, -0.08 - i * 0.1) * r, 0.24 * r, 0.1 * r, col.darkened(0.15 + 0.05 * i), -0.9 + i * 0.2)
	Items._ellipse(ci, at + Vector2(-0.04, 0.2) * r, 0.56 * r, 0.44 * r, col)             # body
	Items._ellipse(ci, at + Vector2(-0.1, 0.18) * r, 0.28 * r, 0.16 * r, col.darkened(0.12), -0.3)   # wing
	for p in [Vector2(0.22, -0.66), Vector2(0.34, -0.7), Vector2(0.46, -0.64)]:
		ci.draw_circle(at + p * r, 0.08 * r, red)                                         # comb
	ci.draw_circle(at + Vector2(0.34, -0.36) * r, 0.28 * r, col)                         # head
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.58, -0.42) * r, at + Vector2(0.78, -0.34) * r,
		at + Vector2(0.58, -0.26) * r]), Color("eeb050"))                                  # beak
	Items._ellipse(ci, at + Vector2(0.56, -0.16) * r, 0.05 * r, 0.08 * r, red)            # wattle
	ci.draw_circle(at + Vector2(0.42, -0.42) * r, 0.055 * r, INK)
	_shine(ci, at + Vector2(0.0, 0.15) * r, r * 0.6)


static func _chick(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var orange := Color("eeb050")
	for x in [-0.14, 0.14]:
		ci.draw_line(at + Vector2(x, 0.62) * r, at + Vector2(x, 0.84) * r, orange, maxf(2.5, 0.06 * r))
		ci.draw_line(at + Vector2(x - 0.08, 0.86) * r, at + Vector2(x + 0.08, 0.86) * r, orange, maxf(2.5, 0.06 * r))
	ci.draw_circle(at + Vector2(0, 0.22) * r, 0.46 * r, col)                              # body
	ci.draw_circle(at + Vector2(0.04, -0.34) * r, 0.32 * r, col)                          # head
	for a in [-0.4, 0.0, 0.4]:                                                             # a little tuft
		ci.draw_line(at + Vector2(0.04, -0.62) * r, at + Vector2(0.04, -0.62) * r + Vector2.from_angle(-PI / 2 + a) * 0.16 * r,
			col.darkened(0.12), maxf(2.0, 0.05 * r))
	Items._ellipse(ci, at + Vector2(-0.24, 0.22) * r, 0.12 * r, 0.22 * r, col.darkened(0.1), 0.4)   # wing
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.28, -0.36) * r, at + Vector2(0.46, -0.3) * r,
		at + Vector2(0.28, -0.22) * r]), orange)
	ci.draw_circle(at + Vector2(0.14, -0.42) * r, 0.055 * r, INK)
	ci.draw_circle(at + Vector2(0.02, -0.24) * r, 0.07 * r, Color("f6b48f", 0.7))
	_shine(ci, at + Vector2(0, 0.2) * r, r * 0.55)


static func _horse(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var mane := col.darkened(0.4)
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-0.42, 0.9) * r, at + Vector2(-0.16, -0.3) * r,
		at + Vector2(0.24, -0.36) * r, at + Vector2(0.3, 0.9) * r]), col)                   # neck
	_soft_poly(ci, PackedVector2Array([at + Vector2(0.0, -0.64) * r, at + Vector2(0.08, -0.92) * r,
		at + Vector2(0.18, -0.6) * r]), 0.04 * r, col)                                       # ear
	Items._ellipse(ci, at + Vector2(0.28, -0.24) * r, 0.5 * r, 0.27 * r, col, 0.62)        # head
	Items._ellipse(ci, at + Vector2(0.56, 0.12) * r, 0.2 * r, 0.18 * r, col.lightened(0.2))   # nose
	ci.draw_circle(at + Vector2(0.62, 0.14) * r, 0.04 * r, mane)
	for i in 6:                                                                            # mane
		var t := i / 5.0
		ci.draw_circle(at + Vector2(lerpf(-0.08, -0.38, t), lerpf(-0.56, 0.72, t)) * r, 0.13 * r, mane)
	ci.draw_circle(at + Vector2(0.2, -0.32) * r, 0.055 * r, INK)
	_shine(ci, at + Vector2(0.25, -0.25) * r, r * 0.5)


# ---------------------------------------------------------------- sweets

static func _cupcake(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var paper := Color("8fbfe0")
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.56, 0.1) * r, at + Vector2(0.56, 0.1) * r,
		at + Vector2(0.4, 0.82) * r, at + Vector2(-0.4, 0.82) * r]), 0.06 * r, paper)        # the paper cup
	for i in 5:
		var x := -0.36 + i * 0.18
		ci.draw_line(at + Vector2(x * 1.2, 0.2) * r, at + Vector2(x, 0.76) * r, paper.darkened(0.12), maxf(2.0, 0.04 * r))
	Items._ellipse(ci, at + Vector2(0, 0.06) * r, 0.66 * r, 0.24 * r, col)                 # frosting, in a swirl
	Items._ellipse(ci, at + Vector2(0, -0.18) * r, 0.5 * r, 0.22 * r, col.lightened(0.1))
	Items._ellipse(ci, at + Vector2(0, -0.4) * r, 0.32 * r, 0.18 * r, col)
	ci.draw_circle(at + Vector2(0.04, -0.62) * r, 0.14 * r, Color("df5454"))               # a cherry
	ci.draw_line(at + Vector2(0.06, -0.74) * r, at + Vector2(0.18, -0.9) * r, STEM, maxf(2.0, 0.04 * r))
	var bits := [Color("f7d46b"), Color("8fbfe0"), Color("8cc084")]
	var spots := [Vector2(-0.4, 0.04), Vector2(0.3, 0.0), Vector2(-0.15, -0.22), Vector2(0.24, -0.26), Vector2(-0.02, 0.1)]
	for i in spots.size():
		var q: Vector2 = at + spots[i] * r
		ci.draw_line(q, q + Vector2(0.08, -0.04 + 0.04 * (i % 2)) * r, bits[i % 3], maxf(2.0, 0.05 * r))


static func _donut(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(at, 0.82 * r, Color("e0a87a"))                                          # the dough
	var icing := PackedVector2Array()
	for i in 36:
		var a := i * TAU / 36.0
		icing.append(at + Vector2.from_angle(a) * (0.7 + 0.05 * sin(a * 6.0)) * r)
	ci.draw_colored_polygon(icing, col)
	ci.draw_circle(at, 0.3 * r, Color("e0a87a"))
	ci.draw_circle(at, 0.22 * r, CREAM)                                                     # the hole
	var bits := [Color("f7d46b"), Color("8fbfe0"), Color("8cc084"), CREAM]
	for i in 10:
		var a := i * TAU / 10.0 + 0.3
		var q := at + Vector2.from_angle(a) * (0.48 + 0.08 * (i % 2)) * r
		ci.draw_line(q, q + Vector2.from_angle(a * 2.3) * 0.1 * r, bits[i % 4], maxf(2.0, 0.05 * r))
	_shine(ci, at + Vector2(0, -0.1) * r, r * 0.9)


static func _lollipop(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	ci.draw_line(at + Vector2(0, 0.1) * r, at + Vector2(0, 0.95) * r, Color("efe2cc"), maxf(3.0, 0.11 * r))   # stick
	var c := at + Vector2(0, -0.25) * r
	ci.draw_circle(c, 0.6 * r, col)
	var spiral := PackedVector2Array()
	for i in 48:
		var t := i / 47.0
		spiral.append(c + Vector2.from_angle(t * TAU * 2.2) * (0.06 + 0.46 * t) * r)
	ci.draw_polyline(spiral, CREAM, maxf(3.0, 0.1 * r))
	_shine(ci, c, r * 0.75)


static func _icecream(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var cone := Color("e0a87a")
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-0.42, -0.05) * r, at + Vector2(0.42, -0.05) * r,
		at + Vector2(0, 0.95) * r]), cone)
	for i in 3:                                                                              # waffle lines
		var t := 0.25 + i * 0.25
		ci.draw_line(at + Vector2(-0.42 + 0.42 * t, -0.05 + t) * r, at + Vector2(0.42 * (1.0 - t * 0.3), -0.05 + t * 0.4) * r,
			cone.darkened(0.15), maxf(2.0, 0.04 * r))
	ci.draw_circle(at + Vector2(0, -0.4) * r, 0.46 * r, col)                                # the scoop
	for x in [-0.32, -0.1, 0.14, 0.34]:                                                      # a soft drippy edge
		ci.draw_circle(at + Vector2(x, -0.04 + 0.04 * absf(x)) * r, 0.14 * r, col)
	ci.draw_circle(at + Vector2(0.1, -0.86) * r, 0.1 * r, Color("df5454"))
	_shine(ci, at + Vector2(0, -0.4) * r, r * 0.6)


static func _cookie(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var edge := PackedVector2Array()
	for i in 30:
		var a := i * TAU / 30.0
		edge.append(at + Vector2.from_angle(a) * (0.8 + 0.03 * sin(a * 7.0)) * r)
	ci.draw_colored_polygon(edge, col)
	for p in [Vector2(-0.35, -0.3), Vector2(0.2, -0.42), Vector2(0.38, 0.05), Vector2(-0.1, 0.1), Vector2(-0.4, 0.35),
			Vector2(0.15, 0.45)]:
		Items._ellipse(ci, at + p * r, 0.1 * r, 0.08 * r, Color("7a5236"), p.x * 3.0)      # chocolate chips
	_shine(ci, at, r * 0.9)


static func _candy(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	for s in [-1.0, 1.0]:                                                                    # twisted ends
		_soft_poly(ci, PackedVector2Array([at + Vector2(0.4 * s, 0.0) * r, at + Vector2(0.88 * s, -0.36) * r,
			at + Vector2(0.88 * s, 0.36) * r]), 0.06 * r, col.darkened(0.1))
	var c := at
	Items._ellipse(ci, c, 0.52 * r, 0.4 * r, col)
	_band(ci, c, 0.52 * r, 0.4 * r, -0.3 * r, -0.16 * r, CREAM)
	_band(ci, c, 0.52 * r, 0.4 * r, 0.02 * r, 0.16 * r, CREAM)
	_shine(ci, c, r * 0.6)


# ---------------------------------------------------------------- vegetables

static func _carrot(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	for a in [-0.5, 0.0, 0.5]:                                                               # leaves
		Items._ellipse(ci, at + Vector2(0.38, -0.56) * r + Vector2.from_angle(-PI / 4 + a) * 0.24 * r, 0.24 * r, 0.08 * r,
			Color("6fa866"), -PI / 4 + a)
	var tip := at + Vector2(-0.62, 0.66) * r
	var top := at + Vector2(0.3, -0.3) * r
	var side := (top - tip).orthogonal().normalized() * 0.26 * r
	_soft_poly(ci, PackedVector2Array([top + side, top - side, tip]), 0.06 * r, col)
	ci.draw_circle(top, 0.26 * r, col)
	for t in [0.3, 0.5, 0.7]:                                                                # little ridges
		var q := top.lerp(tip, t)
		ci.draw_line(q + side * 0.5 * (1.0 - t), q + side * 0.1, col.darkened(0.15), maxf(2.0, 0.04 * r))
	_shine(ci, top + (tip - top) * 0.2, r * 0.5)


static func _corn(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var husk := Color("8cc084")
	Items._ellipse(ci, at + Vector2(0, -0.05) * r, 0.34 * r, 0.76 * r, col)                 # the cob
	for row in 6:                                                                            # kernels
		for k in 3:
			ci.draw_circle(at + Vector2(-0.16 + k * 0.16, -0.58 + row * 0.2) * r, 0.065 * r, col.lightened(0.25))
	for s in [-1.0, 1.0]:                                                                    # husk leaves
		var pts := PackedVector2Array()
		for i in 9:
			var t := i / 8.0
			pts.append(at + Vector2(s * (0.12 + 0.34 * sin(t * PI) * 0.9), 0.86 - 1.1 * t) * r)
		for i in 9:
			var t := 1.0 - i / 8.0
			pts.append(at + Vector2(s * (0.12 + 0.12 * sin(t * PI)), 0.86 - 1.0 * t) * r)
		ci.draw_colored_polygon(pts, husk if s < 0 else husk.darkened(0.1))


static func _peapod(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var pod := PackedVector2Array()   # a long open pod, tilted, with a curl at one end
	for i in 21:
		var t := i / 20.0
		pod.append(at + Vector2(lerpf(-0.82, 0.82, t), 0.08 + 0.34 * sin(t * PI)).rotated(-0.35) * r)
	for i in 21:
		var t := 1.0 - i / 20.0
		pod.append(at + Vector2(lerpf(-0.82, 0.82, t), 0.08 - 0.12 * sin(t * PI)).rotated(-0.35) * r)
	ci.draw_colored_polygon(pod, col.darkened(0.12))
	for i in 4:                                                                              # the peas
		var x := -0.45 + i * 0.3
		ci.draw_circle(at + Vector2(x, 0.1).rotated(-0.35) * r, 0.16 * r, col.lightened(0.15))
		ci.draw_circle(at + Vector2(x - 0.05, 0.05).rotated(-0.35) * r, 0.04 * r, Color(1, 1, 1, 0.45))
	ci.draw_line(at + Vector2(0.8, 0.06).rotated(-0.35) * r, at + Vector2(0.94, -0.16).rotated(-0.35) * r, Color("6fa866"),
		maxf(2.0, 0.05 * r))


static func _pumpkin(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	ci.draw_line(at + Vector2(0, -0.4) * r, at + Vector2(0.08, -0.72) * r, STEM, maxf(3.0, 0.12 * r))
	Items._ellipse(ci, at + Vector2(0.24, -0.68) * r, 0.2 * r, 0.09 * r, Color("6fa866"), -0.3)
	Items._ellipse(ci, at + Vector2(-0.38, 0.12) * r, 0.42 * r, 0.52 * r, col.darkened(0.08))   # lumps
	Items._ellipse(ci, at + Vector2(0.38, 0.12) * r, 0.42 * r, 0.52 * r, col.darkened(0.08))
	Items._ellipse(ci, at + Vector2(0, 0.1) * r, 0.42 * r, 0.56 * r, col)
	_shine(ci, at + Vector2(0, 0.05) * r, r * 0.7)


static func _mushroom(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.22, 0.0) * r, at + Vector2(0.22, 0.0) * r,
		at + Vector2(0.28, 0.82) * r, at + Vector2(-0.28, 0.82) * r]), 0.1 * r, Color("efe2cc"))   # stalk
	var cap := PackedVector2Array()
	for i in 21:
		var a := lerpf(PI, TAU, i / 20.0)
		cap.append(at + Vector2(0, 0.08) * r + Vector2(cos(a) * 0.82, sin(a) * 0.7) * r)
	ci.draw_colored_polygon(cap, col)
	Items._ellipse(ci, at + Vector2(0, 0.08) * r, 0.82 * r, 0.1 * r, col.darkened(0.1))
	for p in [Vector2(-0.42, -0.2), Vector2(0.1, -0.42), Vector2(0.46, -0.12), Vector2(-0.08, -0.06)]:
		ci.draw_circle(at + p * r, 0.1 * r, CREAM)                                            # dots
	_shine(ci, at + Vector2(0.05, -0.2) * r, r * 0.5)


static func _broccoli(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.14, -0.05) * r, at + Vector2(0.14, -0.05) * r,
		at + Vector2(0.2, 0.82) * r, at + Vector2(-0.2, 0.82) * r]), 0.08 * r, Color("b9d68f"))   # stalk
	for p in [Vector2(-0.42, -0.04), Vector2(0.42, -0.04), Vector2(-0.24, -0.4), Vector2(0.24, -0.4), Vector2(0, -0.6),
			Vector2(0, -0.1)]:
		ci.draw_circle(at + p * r, 0.3 * r, col)                                             # florets
	for p in [Vector2(-0.3, -0.12), Vector2(0.18, -0.45), Vector2(0.38, 0.0), Vector2(-0.08, -0.55)]:
		ci.draw_circle(at + p * r, 0.07 * r, col.lightened(0.2))
	_shine(ci, at + Vector2(0, -0.3) * r, r * 0.7)


# ---------------------------------------------------------------- vehicles

static func _wheel(ci: CanvasItem, at: Vector2, rr: float) -> void:
	ci.draw_circle(at, rr, Color("6b5a50"))
	ci.draw_circle(at, rr * 0.42, Color("c9b8a4"))


static func _bus(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.88, -0.46) * r, at + Vector2(0.88, -0.46) * r,
		at + Vector2(0.88, 0.36) * r, at + Vector2(-0.88, 0.36) * r]), 0.14 * r, col)
	for i in 4:                                                                              # windows
		var x := -0.7 + i * 0.36
		_soft_poly(ci, PackedVector2Array([at + Vector2(x, -0.34) * r, at + Vector2(x + 0.26, -0.34) * r,
			at + Vector2(x + 0.26, -0.08) * r, at + Vector2(x, -0.08) * r]), 0.04 * r, Color("eaf3f8"))
	_soft_poly(ci, PackedVector2Array([at + Vector2(0.62, -0.34) * r, at + Vector2(0.8, -0.34) * r,
		at + Vector2(0.8, 0.26) * r, at + Vector2(0.62, 0.26) * r]), 0.04 * r, col.darkened(0.15))   # door
	ci.draw_line(at + Vector2(-0.84, 0.1) * r, at + Vector2(0.56, 0.1) * r, col.lightened(0.35), maxf(2.0, 0.07 * r))
	ci.draw_circle(at + Vector2(0.9, 0.18) * r, 0.06 * r, Color("fbe7a6"))
	for x in [-0.5, 0.5]:
		_wheel(ci, at + Vector2(x, 0.4) * r, 0.18 * r)


static func _boat(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var wave := Color("9cc9e8")
	ci.draw_line(at + Vector2(0.0, 0.3) * r, at + Vector2(0.0, -0.88) * r, STEM, maxf(2.5, 0.06 * r))   # mast
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.06, -0.84) * r, at + Vector2(0.66, 0.16) * r,
		at + Vector2(0.06, 0.16) * r]), Color("f7efe3").darkened(0.04))                       # sails
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-0.06, -0.62) * r, at + Vector2(-0.06, 0.16) * r,
		at + Vector2(-0.5, 0.16) * r]), Color("f7d46b"))
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.82, 0.24) * r, at + Vector2(0.82, 0.24) * r,
		at + Vector2(0.55, 0.62) * r, at + Vector2(-0.55, 0.62) * r]), 0.06 * r, col)        # hull
	ci.draw_line(at + Vector2(-0.7, 0.36) * r, at + Vector2(0.7, 0.36) * r, CREAM, maxf(2.0, 0.06 * r))
	var w := PackedVector2Array()
	for i in 25:
		var t := i / 24.0
		w.append(at + Vector2(lerpf(-0.9, 0.9, t), 0.74 + 0.05 * sin(t * TAU * 3.0)) * r)
	ci.draw_polyline(w, wave, maxf(3.0, 0.08 * r))


static func _plane(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var wing := col.darkened(0.15)
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.1, -0.02) * r, at + Vector2(0.2, -0.02) * r,
		at + Vector2(-0.1, -0.7) * r, at + Vector2(-0.3, -0.7) * r]), 0.05 * r, wing)       # far wing
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.7, 0.0) * r, at + Vector2(-0.56, 0.0) * r,
		at + Vector2(-0.68, -0.44) * r, at + Vector2(-0.84, -0.44) * r]), 0.05 * r, wing)   # tail fin
	Items._ellipse(ci, at + Vector2(0, 0.04) * r, 0.86 * r, 0.22 * r, col)                 # body
	ci.draw_circle(at + Vector2(0.66, 0.02) * r, 0.18 * r, col)                           # nose
	for i in 4:
		ci.draw_circle(at + Vector2(-0.34 + i * 0.22, -0.02) * r, 0.065 * r, Color("eaf3f8"))
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.12, 0.1) * r, at + Vector2(0.22, 0.1) * r,
		at + Vector2(-0.1, 0.72) * r, at + Vector2(-0.3, 0.72) * r]), 0.05 * r, wing)       # near wing
	_shine(ci, at + Vector2(0.3, 0.05) * r, r * 0.45)


static func _bike(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var tyre := Color("6b5a50")
	var back := at + Vector2(-0.5, 0.3) * r
	var front := at + Vector2(0.5, 0.3) * r
	for w in [back, front]:
		ci.draw_arc(w, 0.32 * r, 0, TAU, 28, tyre, maxf(3.0, 0.09 * r))
		ci.draw_circle(w, 0.06 * r, tyre)
	var seat := at + Vector2(-0.22, -0.3) * r
	var bars := at + Vector2(0.32, -0.42) * r
	var pedal := at + Vector2(0.0, 0.32) * r
	var w2 := maxf(3.0, 0.09 * r)
	ci.draw_line(back, pedal, col, w2)                                                       # the frame
	ci.draw_line(pedal, seat, col, w2)
	ci.draw_line(seat, back, col, w2)
	ci.draw_line(seat + Vector2(0.06, 0.08) * r, bars + Vector2(0.02, 0.18) * r, col, w2)
	ci.draw_line(pedal, bars + Vector2(0.02, 0.18) * r, col, w2)
	ci.draw_line(bars, front, col, w2)
	Items._ellipse(ci, seat + Vector2(-0.02, -0.04) * r, 0.16 * r, 0.06 * r, tyre)        # seat
	ci.draw_line(bars, bars + Vector2(-0.16, -0.04) * r, tyre, maxf(3.0, 0.08 * r))      # handle
	ci.draw_circle(pedal, 0.08 * r, col.darkened(0.2))


static func _tractor(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	ci.draw_line(at + Vector2(0.42, -0.14) * r, at + Vector2(0.42, -0.5) * r, Color("6b5a50"), maxf(3.0, 0.08 * r))   # exhaust
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.7, -0.72) * r, at + Vector2(-0.12, -0.72) * r,
		at + Vector2(-0.12, 0.0) * r, at + Vector2(-0.7, 0.0) * r]), 0.08 * r, col)          # cab
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.58, -0.6) * r, at + Vector2(-0.24, -0.6) * r,
		at + Vector2(-0.24, -0.24) * r, at + Vector2(-0.58, -0.24) * r]), 0.04 * r, Color("eaf3f8"))
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.74, -0.1) * r, at + Vector2(0.78, -0.1) * r,
		at + Vector2(0.78, 0.36) * r, at + Vector2(-0.74, 0.36) * r]), 0.1 * r, col)          # body
	ci.draw_line(at + Vector2(0.1, 0.06) * r, at + Vector2(0.66, 0.06) * r, col.darkened(0.2), maxf(2.0, 0.05 * r))
	_wheel(ci, at + Vector2(-0.42, 0.42) * r, 0.42 * r)                                     # big back wheel
	_wheel(ci, at + Vector2(0.56, 0.54) * r, 0.24 * r)


static func _train(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := Color("6b5a50")
	_soft_poly(ci, PackedVector2Array([at + Vector2(0.36, -0.62) * r, at + Vector2(0.56, -0.62) * r,
		at + Vector2(0.52, -0.12) * r, at + Vector2(0.4, -0.12) * r]), 0.04 * r, dark)        # chimney
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.84, -0.7) * r, at + Vector2(-0.2, -0.7) * r,
		at + Vector2(-0.2, 0.3) * r, at + Vector2(-0.84, 0.3) * r]), 0.08 * r, col)           # cab
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.7, -0.56) * r, at + Vector2(-0.34, -0.56) * r,
		at + Vector2(-0.34, -0.24) * r, at + Vector2(-0.7, -0.24) * r]), 0.04 * r, Color("eaf3f8"))
	ci.draw_line(at + Vector2(-0.9, -0.74) * r, at + Vector2(-0.14, -0.74) * r, dark, maxf(3.0, 0.08 * r))   # roof
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.24, -0.2) * r, at + Vector2(0.74, -0.2) * r,
		at + Vector2(0.74, 0.3) * r, at + Vector2(-0.24, 0.3) * r]), 0.14 * r, col.lightened(0.12))   # boiler
	ci.draw_line(at + Vector2(0.1, -0.2) * r, at + Vector2(0.1, 0.3) * r, col.darkened(0.15), maxf(2.0, 0.05 * r))
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.74, 0.18) * r, at + Vector2(0.94, 0.5) * r,
		at + Vector2(0.74, 0.5) * r]), dark)                                                 # the front guard
	for x in [-0.56, -0.08, 0.4]:
		_wheel(ci, at + Vector2(x, 0.46) * r, 0.2 * r)


# ---------------------------------------------------------------- leaves and flowers

static func _stem(ci: CanvasItem, at: Vector2, r: float, from_y: float) -> void:
	ci.draw_line(at + Vector2(0, from_y) * r, at + Vector2(0.04, 0.95) * r, Color("6fa866"), maxf(3.0, 0.08 * r))
	Items._ellipse(ci, at + Vector2(0.2, 0.62) * r, 0.2 * r, 0.08 * r, Color("8cc084"), -0.5)


static func _daisy(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	_stem(ci, at, r, 0.0)
	var c := at + Vector2(0, -0.22) * r
	for i in 8:
		var a := i * TAU / 8.0
		Items._ellipse(ci, c + Vector2.from_angle(a) * 0.36 * r, 0.24 * r, 0.12 * r, col, a)
	ci.draw_circle(c, 0.2 * r, Color("f5c242"))
	ci.draw_circle(c + Vector2(-0.06, -0.06) * r, 0.06 * r, Color(1, 1, 1, 0.45))


static func _tulip(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	_stem(ci, at, r, -0.1)
	Items._ellipse(ci, at + Vector2(-0.24, 0.5) * r, 0.3 * r, 0.09 * r, Color("8cc084"), -1.0)
	var cup := PackedVector2Array()
	for i in 13:   # the round bottom of the cup
		var a := lerpf(0.0, PI, i / 12.0)
		cup.append(at + Vector2(0, -0.32) * r + Vector2(cos(a) * 0.4, sin(a) * 0.36) * r)
	for p in [Vector2(-0.4, -0.72), Vector2(-0.2, -0.5), Vector2(0.0, -0.8), Vector2(0.2, -0.5), Vector2(0.4, -0.72)]:
		cup.append(at + p * r)   # three petal tips across the top
	_soft_poly(ci, cup, 0.05 * r, col)
	ci.draw_line(at + Vector2(0, -0.66) * r, at + Vector2(0, -0.1) * r, col.darkened(0.12), maxf(2.0, 0.04 * r))
	_shine(ci, at + Vector2(0, -0.3) * r, r * 0.5)


static func _sunflower(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	_stem(ci, at, r, 0.0)
	var c := at + Vector2(0, -0.2) * r
	for i in 12:
		var a := i * TAU / 12.0
		Items._ellipse(ci, c + Vector2.from_angle(a) * 0.4 * r, 0.2 * r, 0.1 * r, col if i % 2 == 0 else col.darkened(0.08), a)
	ci.draw_circle(c, 0.28 * r, Color("8a6248"))
	for i in 7:
		ci.draw_circle(c + Vector2.from_angle(i * 2.4) * (0.06 + 0.02 * i) * r, 0.035 * r, Color("b08560"))


static func _mapleleaf(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	ci.draw_line(at + Vector2(0, 0.4) * r, at + Vector2(0.05, 0.95) * r, Color("9c7b62"), maxf(3.0, 0.07 * r))
	var pts := PackedVector2Array()
	var lobes := [0.92, 0.42, 0.7, 0.38, 0.62, 0.48, 0.3, 0.48, 0.62, 0.38, 0.7, 0.42]   # long and short in turn
	for i in lobes.size():
		var a := -PI / 2 + i * TAU / lobes.size()
		var d: float = lobes[i]
		pts.append(at + Vector2(0, 0.06) * r + Vector2.from_angle(a) * d * r)
	_soft_poly(ci, pts, 0.05 * r, col)
	for i in [0, 2, 10]:   # veins
		ci.draw_line(at + Vector2(0, 0.3) * r, at + Vector2(0, 0.06) * r + Vector2.from_angle(-PI / 2 + i * TAU / 12.0) * 0.6 * r,
			col.darkened(0.15), maxf(2.0, 0.04 * r))


static func _roundleaf(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	ci.draw_line(at + Vector2(-0.3, 0.45) * r, at + Vector2(-0.6, 0.85) * r, Color("9c7b62"), maxf(3.0, 0.07 * r))
	var pts := PackedVector2Array()
	for i in 24:
		var a := i * TAU / 24.0
		var d := 0.62 + 0.18 * maxf(0.0, cos(a - (-PI / 4))) * maxf(0.0, cos(a - (-PI / 4)))   # a soft point to one side
		pts.append(at + Vector2(0.05, -0.05) * r + Vector2.from_angle(a) * d * r)
	ci.draw_colored_polygon(pts, col)
	ci.draw_line(at + Vector2(-0.36, 0.42) * r, at + Vector2(0.5, -0.5) * r, col.darkened(0.15), maxf(2.0, 0.05 * r))
	for t in [0.3, 0.55]:
		var q := (at + Vector2(-0.36, 0.42) * r).lerp(at + Vector2(0.5, -0.5) * r, t)
		ci.draw_line(q, q + Vector2(-0.28, -0.1) * r, col.darkened(0.15), maxf(2.0, 0.035 * r))
		ci.draw_line(q, q + Vector2(0.1, 0.28) * r, col.darkened(0.15), maxf(2.0, 0.035 * r))
	_shine(ci, at, r * 0.7)


static func _longleaf(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 17:
		var t := i / 16.0
		pts.append(at + Vector2(lerpf(-0.86, 0.86, t), -0.24 * sin(t * PI)).rotated(-0.8) * r)
	for i in 17:
		var t := 1.0 - i / 16.0
		pts.append(at + Vector2(lerpf(-0.86, 0.86, t), 0.24 * sin(t * PI)).rotated(-0.8) * r)
	ci.draw_colored_polygon(pts, col)
	ci.draw_line(at + Vector2(-0.95, 0.0).rotated(-0.8) * r, at + Vector2(0.75, 0.0).rotated(-0.8) * r, col.darkened(0.18),
		maxf(2.0, 0.045 * r))
	_shine(ci, at + Vector2(-0.1, 0.1) * r, r * 0.5)


# ---------------------------------------------------------------- doodle things

static func _house(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var wall := Color("f7e3b5")
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.6, -0.1) * r, at + Vector2(0.6, -0.1) * r,
		at + Vector2(0.6, 0.82) * r, at + Vector2(-0.6, 0.82) * r]), 0.06 * r, wall)
	_soft_poly(ci, PackedVector2Array([at + Vector2(0, -0.86) * r, at + Vector2(0.86, -0.04) * r,
		at + Vector2(-0.86, -0.04) * r]), 0.08 * r, col)                                   # roof
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.14, 0.3) * r, at + Vector2(0.14, 0.3) * r,
		at + Vector2(0.14, 0.82) * r, at + Vector2(-0.14, 0.82) * r]), 0.06 * r, Color("9c7b62"))   # door
	for x in [-0.4, 0.4]:
		_soft_poly(ci, PackedVector2Array([at + Vector2(x - 0.12, 0.12) * r, at + Vector2(x + 0.12, 0.12) * r,
			at + Vector2(x + 0.12, 0.36) * r, at + Vector2(x - 0.12, 0.36) * r]), 0.03 * r, Color("9cc9e8"))


static func _tree(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.1, 0.0) * r, at + Vector2(0.1, 0.0) * r,
		at + Vector2(0.16, 0.9) * r, at + Vector2(-0.16, 0.9) * r]), 0.05 * r, Color("9c7b62"))
	for p in [Vector2(-0.32, -0.2), Vector2(0.32, -0.2), Vector2(0, -0.5), Vector2(0, -0.1)]:
		ci.draw_circle(at + p * r, 0.38 * r, col)
	ci.draw_circle(at + Vector2(-0.26, -0.48) * r, 0.12 * r, Color(1, 1, 1, 0.35))


static func _umbrella(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var hook := PackedVector2Array()
	for i in 11:
		var a := lerpf(0.0, PI, i / 10.0)
		hook.append(at + Vector2(-0.12, 0.72) * r + Vector2(cos(a) * 0.12, sin(a) * 0.12) * r)
	ci.draw_line(at + Vector2(0, -0.4) * r, at + Vector2(0, 0.72) * r, Color("6b5a50"), maxf(3.0, 0.07 * r))
	ci.draw_polyline(hook, Color("6b5a50"), maxf(3.0, 0.07 * r))
	var top := PackedVector2Array()
	for i in 21:
		var a := lerpf(PI, TAU, i / 20.0)
		top.append(at + Vector2(0, 0.0) * r + Vector2(cos(a) * 0.86, sin(a) * 0.7) * r)
	ci.draw_colored_polygon(top, col)
	for i in 4:                                                                              # scalloped edge
		ci.draw_circle(at + Vector2(-0.64 + i * 0.43, 0.0) * r, 0.22 * r, CREAM)
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -0.7) * r, at + Vector2(0.22, -0.02) * r,
		at + Vector2(-0.22, -0.02) * r]), col.lightened(0.3))                                 # a lighter panel
	ci.draw_circle(at + Vector2(0, -0.72) * r, 0.06 * r, Color("6b5a50"))


static func _kite(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var tail := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		tail.append(at + Vector2(0.1 + 0.08 * sin(t * TAU * 1.5), 0.36 + 0.58 * t) * r)
	ci.draw_polyline(tail, Color("6b5a50"), maxf(2.0, 0.04 * r))
	for i in [4, 8]:
		var q: Vector2 = tail[i]
		ci.draw_colored_polygon(PackedVector2Array([q, q + Vector2(-0.14, -0.08) * r, q + Vector2(-0.14, 0.08) * r]), Color("e27d8c"))
		ci.draw_colored_polygon(PackedVector2Array([q, q + Vector2(0.14, -0.08) * r, q + Vector2(0.14, 0.08) * r]), Color("e27d8c"))
	var k := [at + Vector2(0, -0.9) * r, at + Vector2(0.5, -0.3) * r, at + Vector2(0.1, 0.4) * r, at + Vector2(-0.5, -0.3) * r]
	var mid := at + Vector2(0, -0.3) * r
	var cols := [col, col.lightened(0.3), col, col.lightened(0.3)]
	for i in 4:                                                                              # four panels in two tones
		ci.draw_colored_polygon(PackedVector2Array([mid, k[i], k[(i + 1) % 4]]), cols[i])


static func _cup(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var steam := Color("c9b8a4")
	for x in [-0.18, 0.12]:
		var s := PackedVector2Array()
		for i in 9:
			var t := i / 8.0
			s.append(at + Vector2(x + 0.06 * sin(t * TAU), -0.4 - 0.46 * t) * r)
		ci.draw_polyline(s, steam, maxf(2.0, 0.05 * r))
	ci.draw_arc(at + Vector2(0.52, 0.2) * r, 0.2 * r, -PI / 2, PI / 2, 14, col, maxf(3.0, 0.1 * r))   # handle
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.54, -0.3) * r, at + Vector2(0.54, -0.3) * r,
		at + Vector2(0.44, 0.7) * r, at + Vector2(-0.44, 0.7) * r]), 0.1 * r, col)
	Items._ellipse(ci, at + Vector2(0, -0.26) * r, 0.46 * r, 0.08 * r, Color("9c7b62"))   # the drink inside
	ci.draw_circle(at + Vector2(0, 0.2) * r, 0.14 * r, col.lightened(0.35))               # a little spot
	_shine(ci, at + Vector2(0, 0.2) * r, r * 0.7)


static func _key(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var c := at + Vector2(-0.44, -0.3) * r
	ci.draw_circle(c, 0.36 * r, col)
	ci.draw_circle(c, 0.14 * r, CREAM)
	var w := maxf(4.0, 0.16 * r)
	ci.draw_line(c + Vector2(0.24, 0.24) * r, at + Vector2(0.62, 0.68) * r, col, w)
	for t in [0.62, 0.86]:   # the teeth
		var q := (c + Vector2(0.24, 0.24) * r).lerp(at + Vector2(0.62, 0.68) * r, t)
		ci.draw_line(q, q + Vector2(0.16, -0.14) * r, col, w * 0.8)
	_shine(ci, c, r * 0.6)


# ---------------------------------------------------------------- made-up critters

static func _blob(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	# A slime drop: a soft pointed top, a round body and a little puddle it sits in.
	Items._ellipse(ci, at + Vector2(0, 0.62) * r, 0.78 * r, 0.2 * r, col.darkened(0.08))    # the puddle
	var pts := PackedVector2Array()
	for i in 25:
		var a := lerpf(-PI / 2, PI * 1.5, i / 24.0)
		var d := 0.58 + 0.24 * pow(maxf(0.0, -sin(a)), 6.0)   # pulled up into a soft point at the top
		pts.append(at + Vector2(0, 0.14) * r + Vector2(cos(a) * 0.62, sin(a) * d) * r)
	ci.draw_colored_polygon(pts, col)
	ci.draw_circle(at + Vector2(0.52, 0.56) * r, 0.1 * r, col)                               # a drip
	_eyes(ci, at + Vector2(0, 0.06) * r, 0.2 * r, 0.12 * r, CREAM)
	_eyes(ci, at + Vector2(0.03, 0.08) * r, 0.2 * r, 0.06 * r)
	ci.draw_arc(at + Vector2(0, 0.26) * r, 0.14 * r, 0.3, PI - 0.3, 10, col.darkened(0.35), maxf(2.0, 0.05 * r))
	_shine(ci, at + Vector2(0, 0.0) * r, r * 0.7)
static func _fluff(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	for x in [-0.22, 0.22]:
		Items._ellipse(ci, at + Vector2(x, 0.78) * r, 0.14 * r, 0.08 * r, col.darkened(0.25))   # feet
	for i in 16:                                                                               # fuzzy edge
		var a := i * TAU / 16.0
		ci.draw_circle(at + Vector2(0, 0.06) * r + Vector2.from_angle(a) * 0.6 * r, 0.16 * r, col.darkened(0.05))
	ci.draw_circle(at + Vector2(0, 0.06) * r, 0.62 * r, col)
	_eyes(ci, at + Vector2(0, -0.04) * r, 0.2 * r, 0.075 * r)
	ci.draw_circle(at + Vector2(-0.36, 0.14) * r, 0.08 * r, Color("e27d8c", 0.45))
	ci.draw_circle(at + Vector2(0.36, 0.14) * r, 0.08 * r, Color("e27d8c", 0.45))
	_shine(ci, at, r * 0.8)


static func _spiky(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	for i in 7:                                                                                 # soft spikes over the top
		var a := lerpf(PI * 1.1, PI * 1.9, i / 6.0)
		var b := at + Vector2(0, 0.12) * r + Vector2.from_angle(a) * 0.5 * r
		_soft_poly(ci, PackedVector2Array([b + Vector2.from_angle(a + PI / 2) * 0.13 * r,
			b + Vector2.from_angle(a) * 0.34 * r, b - Vector2.from_angle(a + PI / 2) * 0.13 * r]), 0.04 * r, col.darkened(0.15))
	for x in [-0.26, 0.26]:
		ci.draw_line(at + Vector2(x, 0.5) * r, at + Vector2(x, 0.82) * r, col.darkened(0.25), maxf(3.0, 0.09 * r))
	Items._ellipse(ci, at + Vector2(0, 0.14) * r, 0.58 * r, 0.52 * r, col)
	ci.draw_circle(at + Vector2(0, 0.06) * r, 0.18 * r, CREAM)                                # one big eye
	ci.draw_circle(at + Vector2(0.03, 0.08) * r, 0.09 * r, INK)
	ci.draw_arc(at + Vector2(0, 0.3) * r, 0.12 * r, 0.3, PI - 0.3, 10, col.darkened(0.35), maxf(2.0, 0.05 * r))
	_shine(ci, at + Vector2(0, 0.1) * r, r * 0.6)


static func _longneck(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.2)
	for x in [-0.46, -0.16, 0.14]:
		ci.draw_line(at + Vector2(x, 0.48) * r, at + Vector2(x, 0.88) * r, dark, maxf(3.0, 0.1 * r))   # legs
	var neck := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		neck.append(at + Vector2(0.18 + 0.26 * t + 0.08 * sin(t * PI), 0.2 - 0.86 * t) * r)
	ci.draw_polyline(neck, col, 0.22 * r)
	Items._ellipse(ci, at + Vector2(-0.16, 0.3) * r, 0.5 * r, 0.3 * r, col)                 # body
	for p in [Vector2(-0.36, 0.22), Vector2(-0.06, 0.36), Vector2(0.0, 0.12)]:
		ci.draw_circle(at + p * r, 0.08 * r, col.lightened(0.3))                              # spots
	var head: Vector2 = neck[8]
	Items._ellipse(ci, head + Vector2(0.1, 0.0) * r, 0.22 * r, 0.16 * r, col)
	ci.draw_line(head + Vector2(-0.04, -0.12) * r, head + Vector2(-0.08, -0.28) * r, dark, maxf(2.0, 0.05 * r))
	ci.draw_circle(head + Vector2(-0.08, -0.3) * r, 0.05 * r, Color("f7d46b"))
	ci.draw_circle(head + Vector2(0.14, -0.04) * r, 0.045 * r, INK)


static func _wiggle(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var body := PackedVector2Array()
	for i in 16:
		var t := i / 15.0
		body.append(at + Vector2(lerpf(-0.72, 0.5, t), 0.5 - 0.5 * t + 0.16 * sin(t * TAU)) * r)
	ci.draw_polyline(body, col, 0.3 * r)
	ci.draw_circle(body[0], 0.15 * r, col)
	for i in [3, 7, 11]:
		var q: Vector2 = body[i]
		ci.draw_circle(q, 0.07 * r, col.lightened(0.3))                                       # stripes as dots
	var head := at + Vector2(0.52, -0.12) * r
	for s in [-1.0, 1.0]:                                                                     # eyes on stalks
		var tip := head + Vector2(0.14 * s, -0.5) * r
		ci.draw_line(head + Vector2(0.06 * s, -0.12) * r, tip, col.darkened(0.1), maxf(2.0, 0.06 * r))
		ci.draw_circle(tip, 0.1 * r, CREAM)
		ci.draw_circle(tip + Vector2(0.02, 0.01) * r, 0.05 * r, INK)
	ci.draw_circle(head, 0.24 * r, col)
	ci.draw_arc(head + Vector2(0, 0.02) * r, 0.1 * r, 0.3, PI - 0.3, 10, col.darkened(0.35), maxf(2.0, 0.04 * r))


static func _trio(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	for s in [-1.0, 1.0]:
		_soft_poly(ci, PackedVector2Array([at + Vector2(0.18 * s, -0.4) * r, at + Vector2(0.44 * s, -0.86) * r,
			at + Vector2(0.4 * s, -0.36) * r]), 0.04 * r, Color("f7e3b5"))                  # two little horns
		Items._ellipse(ci, at + Vector2(0.66 * s, 0.24) * r, 0.16 * r, 0.1 * r, col.darkened(0.1), 0.5 * s)   # arms
	ci.draw_circle(at + Vector2(0, 0.14) * r, 0.62 * r, col)
	Items._ellipse(ci, at + Vector2(0, 0.42) * r, 0.34 * r, 0.24 * r, col.lightened(0.3))    # tummy
	for x in [-0.22, 0.0, 0.22]:                                                             # three eyes
		var y := -0.12 if x == 0.0 else -0.04
		ci.draw_circle(at + Vector2(x, y) * r, 0.09 * r, CREAM)
		ci.draw_circle(at + Vector2(x + 0.01, y + 0.01) * r, 0.045 * r, INK)
	_shine(ci, at + Vector2(0, 0.1) * r, r * 0.7)


# ---------------------------------------------------------------- picnic food

static func _noodles(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var noodle := Color("f7d46b")
	ci.draw_line(at + Vector2(0.1, -0.1) * r, at + Vector2(0.6, -0.86) * r, Color("c9a27a"), maxf(3.0, 0.06 * r))   # chopsticks
	ci.draw_line(at + Vector2(0.22, -0.08) * r, at + Vector2(0.8, -0.74) * r, Color("c9a27a"), maxf(3.0, 0.06 * r))
	for i in 5:                                                                               # noodles over the rim
		var x := -0.5 + i * 0.24
		var w := PackedVector2Array()
		for k in 7:
			var t := k / 6.0
			w.append(at + Vector2(x + 0.06 * sin(t * TAU), 0.02 - 0.3 * t + 0.1 * t * t) * r)
		ci.draw_polyline(w, noodle, maxf(3.0, 0.08 * r))
	Items._ellipse(ci, at + Vector2(0, 0.0) * r, 0.78 * r, 0.14 * r, noodle.darkened(0.08))
	var bowl := PackedVector2Array()
	for i in 17:
		var a := lerpf(0.0, PI, i / 16.0)
		bowl.append(at + Vector2(0, 0.0) * r + Vector2(cos(a) * 0.82, sin(a) * 0.72) * r)
	ci.draw_colored_polygon(bowl, col)
	ci.draw_line(at + Vector2(-0.6, 0.3) * r, at + Vector2(0.6, 0.3) * r, CREAM, maxf(2.0, 0.06 * r))   # a stripe
	_shine(ci, at + Vector2(0, 0.3) * r, r * 0.7)


static func _sandwich(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var crust := col.darkened(0.15)
	var tri := func(dy: float, c: Color) -> void:
		_soft_poly(ci, PackedVector2Array([at + Vector2(-0.78, 0.5 + dy) * r, at + Vector2(0.78, 0.5 + dy) * r,
			at + Vector2(0.0, -0.66 + dy) * r]), 0.12 * r, c)
	tri.call(0.14, crust)
	ci.draw_line(at + Vector2(-0.7, 0.5) * r, at + Vector2(0.7, 0.5) * r, Color("8cc084"), maxf(4.0, 0.14 * r))   # lettuce
	ci.draw_line(at + Vector2(-0.6, 0.4) * r, at + Vector2(0.6, 0.4) * r, Color("df5454"), maxf(3.0, 0.08 * r))   # tomato
	ci.draw_line(at + Vector2(-0.5, 0.32) * r, at + Vector2(0.5, 0.32) * r, Color("f5c242"), maxf(3.0, 0.08 * r))   # cheese
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.62, 0.26) * r, at + Vector2(0.62, 0.26) * r,
		at + Vector2(0.0, -0.66) * r]), 0.12 * r, col)                                     # top slice
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.42, 0.14) * r, at + Vector2(0.42, 0.14) * r,
		at + Vector2(0.0, -0.46) * r]), 0.08 * r, col.lightened(0.3))


static func _juice(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	ci.draw_line(at + Vector2(0.16, -0.5) * r, at + Vector2(0.24, -0.92) * r, Color("8fbfe0"), maxf(3.0, 0.07 * r))   # straw
	ci.draw_line(at + Vector2(0.24, -0.92) * r, at + Vector2(0.4, -0.98) * r, Color("8fbfe0"), maxf(3.0, 0.07 * r))
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.44, -0.62) * r, at + Vector2(0.44, -0.62) * r,
		at + Vector2(0.44, 0.84) * r, at + Vector2(-0.44, 0.84) * r]), 0.08 * r, col.lightened(0.55))
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.44, -0.2) * r, at + Vector2(0.44, -0.2) * r,
		at + Vector2(0.44, 0.6) * r, at + Vector2(-0.44, 0.6) * r]), 0.04 * r, col)        # the label
	ci.draw_circle(at + Vector2(0, 0.2) * r, 0.22 * r, col.lightened(0.35))               # a fruit on the label
	Items._ellipse(ci, at + Vector2(0.12, -0.04) * r, 0.1 * r, 0.05 * r, Color("6fa866"), -0.4)
	ci.draw_line(at + Vector2(-0.44, -0.62) * r, at + Vector2(0.44, -0.62) * r, col.lightened(0.3), maxf(2.0, 0.05 * r))


static func _riceball(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	_soft_poly(ci, PackedVector2Array([at + Vector2(0, -0.82) * r, at + Vector2(0.82, 0.62) * r,
		at + Vector2(-0.82, 0.62) * r]), 0.24 * r, col)
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.32, 0.18) * r, at + Vector2(0.32, 0.18) * r,
		at + Vector2(0.32, 0.72) * r, at + Vector2(-0.32, 0.72) * r]), 0.04 * r, Color("4f6b55"))   # seaweed
	for p in [Vector2(-0.24, -0.1), Vector2(0.2, -0.24), Vector2(0.38, 0.12), Vector2(-0.44, 0.3)]:
		Items._ellipse(ci, at + p * r, 0.05 * r, 0.03 * r, col.darkened(0.1), p.x * 2.0)   # rice grains
	_shine(ci, at + Vector2(0, -0.1) * r, r * 0.6)


static func _watermelon(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var wedge := func(rr: float, c: Color) -> void:
		var pts := PackedVector2Array()
		for i in 21:
			var a := lerpf(0.15, PI - 0.15, i / 20.0)
			pts.append(at + Vector2(0, -0.42) * r + Vector2(cos(a) * rr, sin(a) * rr) * r)
		ci.draw_colored_polygon(pts, c)
	wedge.call(0.9, Color("6fa866"))                                                          # rind
	wedge.call(0.8, Color("d8ebb0"))
	wedge.call(0.72, col)                                                                     # flesh
	for p in [Vector2(-0.3, -0.08), Vector2(0.0, 0.06), Vector2(0.3, -0.08), Vector2(-0.14, 0.2), Vector2(0.14, 0.2)]:
		Items._ellipse(ci, at + p * r, 0.04 * r, 0.065 * r, INK)                           # seeds
	ci.draw_circle(at + Vector2(-0.4, -0.3) * r, 0.07 * r, Color(1, 1, 1, 0.4))


static func _popsicle(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	_soft_poly(ci, PackedVector2Array([at + Vector2(-0.08, 0.3) * r, at + Vector2(0.08, 0.3) * r,
		at + Vector2(0.08, 0.95) * r, at + Vector2(-0.08, 0.95) * r]), 0.06 * r, Color("e8d2a8"))   # stick
	var body := PackedVector2Array()   # a round top and soft bottom corners
	for i in 13:
		var a := lerpf(PI, TAU, i / 12.0)
		body.append(at + Vector2(0, -0.42) * r + Vector2(cos(a) * 0.42, sin(a) * 0.42) * r)
	body.append(at + Vector2(0.42, 0.42) * r)
	body.append(at + Vector2(0.34, 0.52) * r)
	body.append(at + Vector2(-0.34, 0.52) * r)
	body.append(at + Vector2(-0.42, 0.42) * r)
	ci.draw_colored_polygon(body, col)
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-0.42, 0.06) * r, at + Vector2(0.42, -0.1) * r,
		at + Vector2(0.42, 0.42) * r, at + Vector2(0.34, 0.52) * r, at + Vector2(-0.34, 0.52) * r,
		at + Vector2(-0.42, 0.42) * r]), Color("f7d46b"))                                    # a second flavour, on a slant
	_shine(ci, at + Vector2(0, -0.4) * r, r * 0.7)


# ---------------------------------------------------------------- helpers

## Two dot eyes, `apart` from the middle each way.
static func _eyes(ci: CanvasItem, mid: Vector2, apart: float, size: float, col := INK) -> void:
	ci.draw_circle(mid + Vector2(-apart, 0), size, col)
	ci.draw_circle(mid + Vector2(apart, 0), size, col)


## A friendly face (the user, 29 Dec 2026: the farm animals' dot eyes looked like a "death stare"): round eyes
## with a white sparkle, pink cheeks below them and a small smile at `smile` (width `w`). For animals the kids hold.
static func _cute_face(ci: CanvasItem, mid: Vector2, apart: float, size: float, smile: Vector2, w: float) -> void:
	for s in [-1.0, 1.0]:
		var e := mid + Vector2(apart * s, 0)
		ci.draw_circle(e, size, INK)
		ci.draw_circle(e + Vector2(-0.35, -0.35) * size, size * 0.45, Color(1, 1, 1, 0.95))   # sparkle
		ci.draw_circle(mid + Vector2((apart + size * 1.2) * s, size * 2.2), size * 1.25, Color("f29a9a", 0.55))   # cheek
	ci.draw_arc(smile + Vector2(0, -w * 0.55), w, 0.55, PI - 0.55, 10, INK, maxf(1.5, w * 0.45))


## The same friendly face for an animal seen from the side: one round eye with a sparkle, a pink cheek below it
## and a small smile at `smile`.
static func _side_face(ci: CanvasItem, eye: Vector2, size: float, smile: Vector2, w: float) -> void:
	ci.draw_circle(eye, size, INK)
	ci.draw_circle(eye + Vector2(-0.35, -0.35) * size, size * 0.45, Color(1, 1, 1, 0.95))
	ci.draw_circle(eye + Vector2(size * 0.4, size * 2.4), size * 1.2, Color("f29a9a", 0.55))
	ci.draw_arc(smile + Vector2(0, -w * 0.55), w, 0.55, PI - 0.55, 10, INK, maxf(1.5, w * 0.45))


static func _shine(ci: CanvasItem, at: Vector2, r: float) -> void:
	ci.draw_circle(at + Vector2(-0.35 * r, -0.25 * r), 0.13 * r, Color(1, 1, 1, 0.45))


## A filled polygon with soft, rounded corners: the polygon pulled in by `rad`, then a thick outline of the
## same colour and a circle at each corner put the size back.
static func _soft_poly(ci: CanvasItem, pts: PackedVector2Array, rad: float, col: Color) -> void:
	var mid := Vector2.ZERO
	for p in pts:
		mid += p
	mid /= pts.size()
	var inner := PackedVector2Array()
	for p in pts:
		inner.append(p + (mid - p).normalized() * rad)
	ci.draw_colored_polygon(inner, col)
	var loop := inner.duplicate()
	loop.append(inner[0])
	ci.draw_polyline(loop, col, rad * 2.0)
	for p in inner:
		ci.draw_circle(p, rad, col)


## A stripe across an ellipse (centre c, radii rx and ry) from x0 to x1, following its curved edge.
static func _band(ci: CanvasItem, c: Vector2, rx: float, ry: float, x0: float, x1: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 7:
		var x := lerpf(x0, x1, i / 6.0)
		pts.append(c + Vector2(x, -ry * sqrt(maxf(0.0, 1.0 - (x / rx) * (x / rx))) * 0.98))
	for i in 7:
		var x := lerpf(x1, x0, i / 6.0)
		pts.append(c + Vector2(x, ry * sqrt(maxf(0.0, 1.0 - (x / rx) * (x / rx))) * 0.98))
	ci.draw_colored_polygon(pts, col)
