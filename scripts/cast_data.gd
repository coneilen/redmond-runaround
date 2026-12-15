class_name CastData
extends RefCounted

# Original cartoon interpretations of the supplied team references. The source
# photographs remain outside the repository and are never needed at runtime.
const PEOPLE := [
	{"name": "Colin", "full_name": "Colin Neilens", "skin": "#efbd9c", "hair": "#8c908b", "style": "bald", "glasses": true, "beard": false, "shirt": "#253b58", "accent": "#f7f3e8"},
	{"name": "Eirini", "full_name": "Eirini Tsantouli", "skin": "#efbd9c", "hair": "#75452e", "style": "bangs", "glasses": false, "beard": false, "shirt": "#596a72", "accent": "#c4b89a"},
	{"name": "Zeke", "full_name": "Zeke Arany-Lucas", "skin": "#edb18e", "hair": "#e66b24", "style": "curly", "glasses": true, "beard": false, "shirt": "#202b39", "accent": "#f5cf4c"},
	{"name": "Adhiraj", "full_name": "Adhiraj Sood", "skin": "#c98e68", "hair": "#202024", "style": "short", "glasses": false, "beard": true, "shirt": "#5d7a70", "accent": "#77a9dc"},
	{"name": "Adrien", "full_name": "Adrien Tétar", "skin": "#e5af8c", "hair": "#5f493b", "style": "short", "glasses": true, "beard": true, "shirt": "#f2eee4", "accent": "#385778"},
	{"name": "Andrew", "full_name": "Andrew Clements", "skin": "#e9b493", "hair": "#51453d", "style": "short", "glasses": false, "beard": false, "shirt": "#283647", "accent": "#45cfcd"},
	{"name": "Hansel", "full_name": "Hansel Ip", "skin": "#d99f71", "hair": "#332825", "style": "crop", "glasses": false, "beard": false, "shirt": "#393443", "accent": "#d2e5f7"},
	{"name": "Axel", "full_name": "Axel Palomino", "skin": "#d49b77", "hair": "#17191d", "style": "slick", "glasses": false, "beard": true, "shirt": "#703e3b", "accent": "#faf5e9"},
	{"name": "Camilo", "full_name": "Camilo Vasquez", "skin": "#e3b08c", "hair": "#29282b", "style": "short", "glasses": false, "beard": false, "shirt": "#526b83", "accent": "#96adbd"},
	{"name": "Elsy", "full_name": "Elsy Pinzon", "skin": "#d6a17e", "hair": "#191a20", "style": "long", "glasses": false, "beard": false, "shirt": "#68668f", "accent": "#8ca6c9"},
	{"name": "Eric", "full_name": "Eric Shen", "skin": "#e5b18e", "hair": "#191a20", "style": "spiky", "glasses": false, "beard": false, "shirt": "#34363f", "accent": "#dad7cf"},
	{"name": "Jaimin", "full_name": "Jaimin Patel", "skin": "#c18b65", "hair": "#1c1d22", "style": "short", "glasses": false, "beard": false, "shirt": "#737980", "accent": "#4e8b75"},
	{"name": "Omotola", "full_name": "Omotola Elujulo", "skin": "#835032", "hair": "#18171c", "style": "long", "glasses": false, "beard": false, "shirt": "#eee8dc", "accent": "#db5867"},
	{"name": "Tola", "full_name": "Tola Adeola", "skin": "#875637", "hair": "#1d1b1b", "style": "short", "glasses": false, "beard": false, "shirt": "#e55850", "accent": "#f4c54d"}
]

static func by_name(person_name: String) -> Dictionary:
	for person in PEOPLE:
		if person.name == person_name:
			return person
	return PEOPLE[0]
