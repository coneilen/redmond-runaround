class_name CastData
extends RefCounted

# Original cartoon interpretations of the supplied team references. The source
# photographs remain outside the repository and are never needed at runtime.
const PEOPLE := [
	{"name": "Colin", "full_name": "Colin Neilens", "skin": "#efbd9c", "hair": "#92908d", "style": "bald", "glasses": true, "square_frames": true, "beard": false, "shirt": "#253b58", "accent": "#f7f3e8"},
	{"name": "Eirini", "full_name": "Eirini Tsantouli", "skin": "#efbd9c", "hair": "#75452e", "style": "bangs", "glasses": false, "beard": false, "shirt": "#596a72", "accent": "#c4b89a"},
	{"name": "Zeke", "full_name": "Zeke Arany-Lucas", "skin": "#edb18e", "hair": "#ff398a", "style": "curly", "glasses": true, "beard": false, "shirt": "#202b39", "accent": "#f5cf4c"},
	{"name": "Adhiraj", "full_name": "Adhiraj Sood", "skin": "#c98e68", "hair": "#202024", "style": "short", "glasses": false, "beard": true, "shirt": "#5d7a70", "accent": "#77a9dc"},
	{"name": "Adrien", "full_name": "Adrien Tétar", "skin": "#e5af8c", "hair": "#5f493b", "style": "short", "glasses": true, "square_frames": true, "beard": true, "shirt": "#f2eee4", "accent": "#385778"},
	{"name": "Andrew", "full_name": "Andrew Clements", "skin": "#e9b493", "hair": "#51453d", "style": "short", "glasses": false, "beard": false, "shirt": "#283647", "accent": "#45cfcd"},
	{"name": "Hansel", "full_name": "Hansel Ip", "skin": "#d99f71", "hair": "#332825", "style": "crop", "glasses": false, "beard": false, "shirt": "#393443", "accent": "#d2e5f7"},
	{"name": "Axel", "full_name": "Axel Palomino", "skin": "#d49b77", "hair": "#17191d", "style": "slick", "glasses": false, "beard": true, "shirt": "#703e3b", "accent": "#faf5e9"},
	{"name": "Camilo", "full_name": "Camilo Vasquez", "skin": "#dca17d", "hair": "#392e2b", "style": "short", "glasses": false, "beard": false, "shirt": "#edac55", "accent": "#fff0c7"},
	{"name": "Elsy", "full_name": "Elsy Pinzon", "skin": "#d6a17e", "hair": "#191a20", "style": "long", "glasses": false, "beard": false, "shirt": "#68668f", "accent": "#8ca6c9"},
	{"name": "Eric", "full_name": "Eric Shen", "skin": "#e5b18e", "hair": "#191a20", "style": "spiky", "glasses": false, "beard": false, "shirt": "#34363f", "accent": "#dad7cf"},
	{"name": "Jaimin", "full_name": "Jaimin Patel", "skin": "#c18b65", "hair": "#1c1d22", "style": "short", "glasses": false, "beard": false, "shirt": "#737980", "accent": "#4e8b75"},
	{"name": "Omotola", "full_name": "Omotola Elujulo", "skin": "#804932", "hair": "#211b28", "style": "long", "glasses": false, "beard": false, "shirt": "#42335f", "accent": "#ef5971"},
	{"name": "Tola", "full_name": "Tola Adeola", "skin": "#875637", "hair": "#1d1b1b", "style": "short", "glasses": false, "beard": false, "shirt": "#e55850", "accent": "#f4c54d"},
	{
		"name": "Chaitanya", "full_name": "Chaitanya", "skin": "#b87650", "hair": "#302525", "style": "slick", "glasses": false, "beard": false, "shirt": "#bd7829", "accent": "#174d52",
		"position": Vector3(-38, 0, -71), "yaw": PI,
		"greeting": "Colin! Try the bell on my bike. It sounds exactly like a tiny hotel lobby.",
		"chat": "Sammamish Cycles mixed me a color called Sunset. I rode home at dusk and lost my bike for eleven minutes."
	},
	{
		"name": "Chau", "full_name": "Chau", "skin": "#e4a27c", "hair": "#20212a", "style": "long", "glasses": true, "beard": false, "shirt": "#f3dab2", "accent": "#34877d",
		"position": Vector3(-53, 0, 14), "yaw": 0.0,
		"greeting": "Come see, Colin! They drew my portrait in the foam. Quick, before my glasses melt!",
		"chat": "I started a sketch club at Caffeine Cascade. Everyone draws the same muffin. Whoever finishes first gets to eat the model."
	},
	{
		"name": "David", "full_name": "David", "skin": "#d79670", "hair": "#21212b", "style": "crop", "glasses": false, "beard": false, "shirt": "#384555", "accent": "#ff8754",
		"position": Vector3(91, 0, 23), "yaw": PI * 0.5,
		"greeting": "Hey, Colin. I've got a perfect skipping stone here. Feel how flat that is!",
		"chat": "I gave a kid on the pier my best stone. Eight skips! Then she handed me a better one. We've been trading rocks all afternoon."
	},
	{
		"name": "John", "full_name": "John", "skin": "#e5ac8d", "hair": "#63554e", "style": "crop", "glasses": true, "square_frames": true, "beard": false, "shirt": "#67483e", "accent": "#91ded5",
		"position": Vector3(38, 0, 13), "yaw": 0.0,
		"greeting": "COLIN! Zeke just tapped a fresh keg of root beer! Listen! You can hear the fizz from HERE!",
		"chat": "I come to The Cache Bar every day for a root beer float. Today the foam went right over my glasses. For a second I could SEE vanilla!"
	},
	{
		"name": "Lin", "full_name": "Lin", "skin": "#c48e6b", "hair": "#28252b", "style": "bald", "glasses": true, "square_frames": true, "beard": false, "shirt": "#48438b", "accent": "#f7dd8e",
		"position": Vector3(179, 0, 97), "yaw": 0.0,
		"greeting": "Colin! I saved you a seat. You can see the finish line and the pretzel stand without turning your head.",
		"chat": "We started cheering for the last car as loud as the first. Now the last three drivers keep waving each other through."
	},
	{
		"name": "Theo", "full_name": "Theo", "skin": "#e2a17a", "hair": "#25202a", "style": "long", "glasses": true, "beard": false, "shirt": "#39365b", "accent": "#ffbe39",
		"position": Vector3(-53, 0, 64), "yaw": 0.0,
		"greeting": "Morning, Colin! I drive the school bus. The kids pick the songs. I get one solo on the door lever.",
		"chat": "Our quietest kid wrote a song about her dog. By the last stop the whole bus knew the chorus. Her dog was waiting there. Nailed his part."
	}
]

# Silhouette sheet: torso width, stature, leg length, head width / height,
# jaw width, nose projection, eyelid opening and smile width. All relative
# to the shared rig; heights and lengths are independent of animations.
const SHAPES := {
	"Colin":     [1.14, 1.00, 0.88, 0.98, 1.04, 1.12, 1.10, 0.84, 0.98],
	"Eirini":    [0.92, 0.95, 0.95, 1.04, 0.96, 0.91, 0.77, 1.06, 1.02],
	"Zeke":      [1.09, 1.00, 0.95, 0.98, 1.02, 1.09, 1.12, 0.91, 1.09],
	"Adhiraj":   [1.03, 1.04, 1.08, 0.89, 1.04, 1.09, 1.18, 0.88, 0.94],
	"Adrien":    [0.93, 1.06, 1.11, 1.02, 1.01, 0.94, 1.13, 1.04, 0.87],
	"Andrew":    [0.98, 1.17, 1.34, 0.97, 0.97, 0.98, 1.12, 1.00, 0.89],
	"Hansel":    [1.06, 1.02, 1.04, 0.85, 1.08, 1.05, 1.17, 0.80, 1.13],
	"Axel":      [1.11, 1.01, 0.93, 0.95, 1.00, 1.15, 0.99, 0.89, 1.12],
	"Camilo":    [0.96, 1.16, 1.38, 0.92, 1.00, 0.94, 1.12, 0.88, 0.93],
	"Elsy":      [0.91, 0.96, 1.06, 1.08, 0.95, 0.88, 0.81, 1.07, 0.96],
	"Eric":      [0.96, 1.02, 1.09, 0.92, 1.04, 0.94, 0.90, 0.90, 1.01],
	"Jaimin":    [0.98, 1.04, 1.16, 0.92, 1.02, 1.02, 1.03, 0.90, 1.12],
	"Omotola":   [1.01, 1.03, 1.05, 0.94, 1.01, 0.91, 0.97, 1.02, 1.06],
	"Tola":      [1.02, 1.05, 1.10, 0.95, 1.05, 0.98, 1.01, 0.95, 1.10],
	"Chaitanya": [1.01, 1.02, 1.10, 0.96, 1.01, 1.05, 1.07, 0.94, 0.95],
	"Chau":      [0.89, 0.95, 1.03, 1.08, 0.98, 0.86, 0.80, 1.02, 0.89],
	"David":     [1.14, 1.06, 0.98, 0.88, 1.03, 1.13, 1.04, 0.91, 0.97],
	"John":      [1.17, 0.94, 0.85, 1.01, 0.96, 1.18, 1.16, 0.88, 1.14],
	"Lin":       [0.97, 0.99, 1.07, 1.06, 0.97, 0.96, 0.88, 0.89, 1.05],
	"Theo":      [0.92, 1.05, 1.14, 1.00, 1.06, 0.93, 0.96, 1.02, 1.01],
}

# Shoulder breadth, waist, sleeve length and trouser cut. Independent of
# stature so that two people of the same height read differently in silhouette.
const TAILOR := {
	"Colin": Vector4(1.18,1.32,1.04,1.22), "Eirini": Vector4(0.95,0.95,0.97,0.94),
	"Zeke": Vector4(1.08,1.04,1.0,1.06), "Adhiraj": Vector4(1.16,0.97,1.06,1.05),
	"Adrien": Vector4(1.06,0.93,1.03,0.95), "Andrew": Vector4(1.09,0.94,1.15,0.93),
	"Hansel": Vector4(1.12,0.91,1.0,0.98), "Axel": Vector4(1.09,1.0,1.04,1.08),
	"Camilo": Vector4(1.06,0.89,1.18,0.89), "Elsy": Vector4(1.11,1.04,0.98,0.93),
	"Eric": Vector4(1.07,0.96,1.04,0.95), "Jaimin": Vector4(1.02,0.98,1.09,1.0),
	"Omotola": Vector4(1.02,0.97,1.01,1.02), "Tola": Vector4(1.12,0.92,1.06,1.04),
	"Chaitanya": Vector4(1.08,1.0,1.03,0.99), "Chau": Vector4(0.94,0.92,1.0,0.9),
	"David": Vector4(1.09,0.97,1.05,1.09), "John": Vector4(1.04,1.18,0.95,1.13),
	"Lin": Vector4(1.01,0.99,0.97,0.96), "Theo": Vector4(0.97,0.94,1.05,0.94),
}

static func by_name(person_name: String) -> Dictionary:
	for person in PEOPLE:
		if person.name == person_name:
			return person
	return PEOPLE[0]
