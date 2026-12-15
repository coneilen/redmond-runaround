class_name DialogueContent
extends RefCounted

const CHAT := {
	"Eirini": "The mart opens whenever you arrive and closes shortly before you leave. Convenient, isn't it?",
	"Zeke": "The Cache Bar Wi-Fi achieved sentience. It now refuses to cache anything out of principle.",
	"Omotola": "The school raccoons have formed a science club. Their first experiment was stealing the science club.",
	"Adhiraj": "The Infinite Loop is a very efficient route. Eventually.",
	"Adrien": "Marymoor Meadows: excellent views, suspiciously athletic raccoons.",
	"Andrew": "I tested your car. The horn works. Extensively.",
	"Axel": "Byte Size Mart sells burritos in three states: cold, hot, and regret.",
	"Camilo": "Try the campus shortcut. Legal? Probably. Fun? Definitely.",
	"Elsy": "School project rule one: never trust a raccoon with glitter.",
	"Eric": "The Cache Bar's password is still 'password'. Don't tell the router.",
	"Jaimin": "Coffee cups are collectibles. Hydration is a side effect.",
	"Tola": "Redmond drivers indicate with remarkable confidence. Accuracy varies."
}

static func character(person_name: String, active_mission: int, completed: Array) -> Dictionary:
	var greetings := {
		"Eirini": "Hi Colin! Welcome to Byte Size Mart. What can I help you find?",
		"Zeke": "Colin! The Wi-Fi is down, the snacks are up, and I have a situation.",
		"Omotola": "Good morning, Colin. The science project is missing. The raccoons look pleased with themselves.",
		"Adhiraj": "Welcome to Infinite Loop. Please hold while I innovate this greeting.",
		"Adrien": "Lovely day for Marymoor. What would you like to know?",
		"Andrew": "Hey Colin. Your car is still in one piece. Impressive.",
		"Axel": "Welcome, Colin. Donut? Burrito? Questionable life choice?",
		"Camilo": "Colin! Infinite Loop's shortcuts are calling your name.",
		"Elsy": "Hi Colin. Have you seen my project materials—or a raccoon with glitter?",
		"Eric": "Hey! Have you come to fix the router or hear a terrible joke?",
		"Jaimin": "Hi Colin. Coffee, directions, or a bit of both?",
		"Tola": "Hey Colin. The park is lovely if you avoid the raccoon athletics program."
	}
	var options: Array = [
		{"text": "What's new in Redmond?", "action": "chat", "response": CHAT.get(person_name, "Beautiful day in Redmond!")},
		{"text": "Where can I find missions?", "action": "chat", "response": "Eirini at Byte Size Mart has a breakfast delivery. Omotola at Redmond Ridge School needs help with a science project. Zeke at The Cache Bar has a router emergency. Look for their names on the minimap: M, S and C."}
	]
	var givers := {"Eirini": 0, "Omotola": 1, "Zeke": 2}
	if givers.has(person_name):
		var mission_id: int = givers[person_name]
		var titles := ["Byte-Sized Breakfast", "Detention Dash", "Cache Crash"]
		var option_text := "Got an errand for me?"
		if completed[mission_id]:
			option_text = "Can I replay %s?" % titles[mission_id]
		if active_mission >= 0:
			options.append({"text": option_text, "action": "chat", "response": "Finish your current errand first. The objective and timer are in the top-right corner."})
		else:
			options.append({"text": option_text, "action": "mission", "value": mission_id})
	options.append({"text": "How do I play?", "action": "tutorial", "value": "root"})
	options.append({"text": "See you around.", "action": "close"})
	return {"speaker": person_name.to_upper(), "text": greetings.get(person_name, "Hi Colin!"), "options": options}

static func tutorial(topic: String) -> Dictionary:
	var text := "What would you like a hand with?"
	var options: Array = [
		{"text": "On-foot controls", "action": "tutorial", "value": "foot"},
		{"text": "Driving and recovering", "action": "tutorial", "value": "driving"},
		{"text": "Missions, cups and saving", "action": "tutorial", "value": "missions"},
		{"text": "Back to the conversation", "action": "back"},
		{"text": "Got it—let's play!", "action": "close"}
	]
	match topic:
		"foot":
			text = "ON FOOT: Use WASD or the left stick to move. Move the mouse or right stick to look. Hold Shift / right shoulder to sprint and press Space / A to jump. Press E / X near a person, object or car to interact."
		"driving":
			text = "DRIVING: Press E / X near the red car. Use WASD / triggers to accelerate and reverse, and A/D / left stick to steer. Space / A is the handbrake. Press E to exit when slow, R / Y to recover, H / B for the horn, and F11 for fullscreen."
		"missions":
			text = "MISSIONS: Ask Eirini, Omotola or Zeke for an errand through conversation. Follow the top-right objective and gold minimap markers before time runs out. Collect coffee cups for score. Missions, cups and object discoveries save automatically on your Mac."
		_:
			return {"text": text, "options": options}
	return {"text": text, "options": [
		{"text": "Show all help topics", "action": "tutorial", "value": "root"},
		{"text": "Back to the conversation", "action": "back"},
		{"text": "Got it—let's play!", "action": "close"}
	]}

static func world(interaction_id: String) -> Dictionary:
	match interaction_id:
		"checkout":
			return {"speaker": "BYTE SIZE SELF-CHECKOUT", "text": "WELCOME, VALUED CUSTOMER. YOUR ITEM IS PROBABLY IN THE BAGGING AREA.", "options": [
				{"text": "Scan a donut", "action": "scan_donut"},
				{"text": "Ask for mission help", "action": "chat", "response": "Eirini is just outside. Choose 'Got an errand for me?' when you talk to her. Please take your receipt and your existential dread."},
				{"text": "Step away", "action": "close"}
			]}
		"wifi":
			return {"speaker": "THE CACHE BAR WI-FI", "text": "One light is blinking. Another is pretending to blink. The router awaits your technical expertise.", "options": [
				{"text": "Turn it off and on again", "action": "reboot"},
				{"text": "Who needs this router?", "action": "chat", "response": "Zeke does! Ask him about Cache Crash. The backup router is at Redmond Ridge School; bring it back to the glowing marker outside the bar."},
				{"text": "Leave it blinking", "action": "close"}
			]}
		"bell":
			return {"speaker": "REDMOND RIDGE SCHOOL BELL", "text": "The rope is within reach. The raccoons are watching. This feels like a mistake with excellent comedic timing.", "options": [
				{"text": "Ring the bell", "action": "ring_bell"},
				{"text": "Ask about Detention Dash", "action": "chat", "response": "Talk to Omotola, then drive through the gold gates in order. A car is much faster than running. The route loops back to the school."},
				{"text": "Back away quietly", "action": "close"}
			]}
		"loop":
			return {"speaker": "THE INFINITE LOOP", "text": "A monument to innovation, iteration, and going around the same thing repeatedly.", "options": [
				{"text": "Give it a spin", "action": "spin_loop"},
				{"text": "Where does breakfast go?", "action": "chat", "response": "Collect all four breakfast boxes, then drive to the green delivery marker just south of this sculpture. Eirini starts the errand at Byte Size Mart."},
				{"text": "Exit the loop", "action": "close"}
			]}
		"coffee":
			return {"speaker": "CAFFEINE CASCADE ESPRESSO", "text": "The machine offers cloud-brewed coffee. Nobody knows why it needs a password. It is very confident about foam.", "options": [
				{"text": "Order an espresso speed boost", "action": "brew_coffee"},
				{"text": "How do I sprint?", "action": "chat", "response": "Hold Shift or the controller's right shoulder while moving. An espresso makes you even faster for 15 seconds."},
				{"text": "Maybe just water", "action": "close"}
			]}
		"bike":
			return {"speaker": "SAMMAMISH CYCLES PAINT STAND", "text": "The sign says 'TWO WHEELS. ZERO MEETINGS.' The paint stand says your car needs a new look.", "options": [
				{"text": "Repaint my car", "action": "paint_menu"},
				{"text": "How do I drive?", "action": "tutorial", "value": "driving"},
				{"text": "Roll away", "action": "close"}
			]}
		"paint":
			return {"speaker": "CHOOSE A CAR COLOR", "text": "No charge. The paint is 100% digital and 87% dry.", "options": [
				{"text": "Red Comet red", "action": "car_color", "value": "e75b56"},
				{"text": "Lake Sammamish blue", "action": "car_color", "value": "459ec4"},
				{"text": "School bus yellow", "action": "car_color", "value": "efb94f"},
				{"text": "Resilient Raccoon purple", "action": "car_color", "value": "8c68b5"},
				{"text": "Back", "action": "back"}
			]}
		"raccoon":
			return {"speaker": "MARYMOOR RACCOON", "text": "The raccoon gives you the confident stare of a tiny mayor who has just cancelled your trash service.", "options": [
				{"text": "Offer a snack", "action": "feed_raccoon"},
				{"text": "Ask for directions", "action": "chat", "response": "The raccoon points east toward town, then west toward a trash can. Helpful landmarks: school south, shops in the middle, campus north."},
				{"text": "Back away slowly", "action": "close"}
			]}
		"lake":
			return {"speaker": "LAKE SAMMAMISH PIER", "text": "The water is calm. A smooth stone sits beside the pier, practically begging to become a tiny boat with commitment issues.", "options": [
				{"text": "Skip the stone", "action": "skip_stone"},
				{"text": "Enjoy the view", "action": "chat", "response": "You take a moment. Somewhere across town, a router blinks and a raccoon commits academic misconduct. Redmond is a good place to be."},
				{"text": "Return to the trail", "action": "close"}
			]}
		"sign":
			return {"speaker": "WELCOME TO REDMOND", "text": "City of Very Good Drivers. Population: more than the minimap suggests.", "options": [
				{"text": "Where am I?", "action": "chat", "response": "Shops and The Cache Bar sit near the central road. Infinite Loop is north. Redmond Ridge School is south. Marymoor Meadows is west and Lake Sammamish is east."},
				{"text": "Where can I find missions?", "action": "chat", "response": "Ask Eirini at Byte Size Mart, Omotola at the school, or Zeke at The Cache Bar. Choose 'Got an errand for me?' in their conversations."},
				{"text": "How do I play?", "action": "tutorial", "value": "root"},
				{"text": "Move on", "action": "close"}
			]}
	return {"speaker": "REDMOND", "text": "There is nothing to do here. Yet.", "options": [{"text": "Continue", "action": "close"}]}
