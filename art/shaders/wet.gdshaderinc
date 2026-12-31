// Rain on the level: what decks and the plane share. It needs bands.gdshaderinc before it.

// The lean of the water's surface where rings spread from drops, one to a cell at a time.
vec2 rings(vec2 p, float time) {
	vec2 lean = vec2(0.0);
	for (int k = 0; k < 2; k++) {
		vec2 q = p * (1.3 + 0.9 * float(k)) + 17.3 * float(k);
		vec2 cell = floor(q);
		float due = time * 1.1 + hash(cell + 5.0) * 7.0;
		float age = fract(due);
		vec2 at = cell + 0.3 + 0.4 * vec2(hash(cell + floor(due)), hash(cell.yx + floor(due) + 3.0));
		vec2 off = q - at;
		float r = length(off);
		float wave = sin((r - age * 0.42) * 48.0) * exp(-abs(r - age * 0.42) * 22.0) * (1.0 - age);
		lean += off / max(r, 1e-3) * wave;
	}
	return lean;
}

// How deep in a puddle a place in the world is, 0 to 1; water gathers along seams first.
float puddle_at(vec2 xz, float seam) {
	float pool = noise(xz * 0.33) * 0.65 + noise(xz * 1.1 + 9.0) * 0.35;
	return smoothstep(0.5, 0.62, pool + seam * 0.1);
}
