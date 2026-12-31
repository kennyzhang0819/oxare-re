extends RefCounted
# The way through levels/ground/01_inside.tscn, as stops for Routes.roll().

const STOPS := [
	{"to": Vector2(0, 0)}, {"to": Vector2(-3.4, -4), "speed": 4.0}, {"to": Vector2(-9, -3.5)}, {"to": Vector2(-3, -4)}, {"to": Vector2(4, -2.2)}, {"to": Vector2(7.5, -2.8), "speed": 3.0, "near": 0.4},
	{"to": Vector2(7.5, -11)}, {"to": Vector2(10, -16)}, {"to": Vector2(10, -21)}, {"to": Vector2(9.5, -26)}, {"to": Vector2(3, -26.5)}, {"to": Vector2(-3, -26.5)}, {"to": Vector2(-8, -26.5)},
	{"to": Vector2(-8, -15)}, {"to": Vector2(-7, -18.5)}, {"to": Vector2(-4, -18.5), "when": "get_node(\"Side/CourtDoor/CourtGate\").is_open()"}, {"to": Vector2(0, -19)},
]
