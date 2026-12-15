class_name DialogueContent
extends RefCounted

const CHAT := {
	"Eirini": "The mart opens whenever you arrive and closes shortly before you leave. Convenient, isn't it?",
	"Zeke": "I put up a ‘Free Wi-Fi’ sign. John asked if that was the password. It is now. Saves me a conversation.",
	"Omotola": "I made a seating chart for the school assembly. The raccoons ate it in alphabetical order. That's progress.",
	"Adhiraj": "The Infinite Loop is a very efficient route. Eventually.",
	"Adrien": "Marymoor Meadows: excellent views, suspiciously athletic raccoons.",
	"Andrew": "Hansel asked for a standing ovation at nine. I booked a conference room, moved the chairs out and practiced until eight fifty-nine.",
	"Hansel": "I bought the mall benches. Sitting is still free. Getting up requires a premium membership.",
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
		"Zeke": "Welcome to my bar. I pour the root beer. John supplies the bubbles. You fixing my Wi-Fi or just here to lean on the counter?",
		"Omotola": "Principal Omotola, Redmond Ridge. I run a very tight school. Except for the science project. It's loose somewhere in town.",
		"Adhiraj": "Welcome to Infinite Loop. Please hold while I innovate this greeting.",
		"Adrien": "Lovely day for Marymoor. What would you like to know?",
		"Andrew": "Colin! I'm Hansel's executive assistant. His brilliant new kiosks charge people to skip ads. Even the ads are getting ads. Could you quietly help?",
		"Hansel": "I run Cloud Nine Mall. Call me Hansel. I'd shake your hand, but Andrew hasn't finished pricing that yet.",
		"Axel": "Welcome, Colin. Donut? Burrito? Questionable life choice?",
		"Camilo": "Colin! Infinite Loop's shortcuts are calling your name.",
		"Elsy": "Hi Colin. Have you seen my project materials—or a raccoon with glitter?",
		"Eric": "Hey! Have you come to fix the router or hear a terrible joke?",
		"Jaimin": "Hi Colin. Coffee, directions, or a bit of both?",
		"Tola": "Hey Colin. The park is lovely if you avoid the raccoon athletics program."
	}
	var profile := CastData.by_name(person_name)
	if profile.has("greeting"):
		greetings[person_name] = profile.greeting
	var hint := "Meet Eirini at the mart, Principal Omotola at school or Zeke at The Cache Bar. For Hansel's schemes, start with Andrew at Cloud Nine Mall. Seven cards unlock the stadium race."
	if completed[4] and not completed[5]:
		hint = "Ask Theo outside Ridge School for Fare Game. He has a bus waiting for you! Andrew at Cloud Nine Mall handles the next chapter."
	elif completed[5] and not completed[6]:
		hint = "Meet Andrew at Cloud Nine Mall for Moon With a View. Eirini, Omotola, Zeke and Theo can replay earlier jobs. Seven cards unlock the stadium race."
	if active_mission == 4:
		greetings.Hansel = "Somebody's closing my pop-ups! Andrew, put a pop-up on the close button!"
		greetings.Andrew = "I'll keep Hansel busy. Follow the gold markers and bump the remaining kiosks with your car!"
	elif active_mission == 5:
		greetings.Hansel = "Free rides? Impossible. I personally put a price sticker on every seat!"
		greetings.Andrew = "Keep driving. I accidentally filed the fare schedule under Fiction. Brake in the rings until the meter fills."
		greetings.Theo = "Take the yellow bus through the gold rings. Slow to a stop in each one. That's the whole rhythm section, right there."
	elif active_mission == 6:
		greetings.Hansel = "Look up tonight, Colin. That's my GOOD side. I bought the other side too, just in case."
		greetings.Andrew = "I can't believe I'm doing this. Redirect all three dishes, then get out at the stadium and walk to the green console."
	elif completed[6]:
		greetings.Hansel = "My lunar premiere drew one viewer. A toaster. Worse, it skipped the ad. Is your town hiring?"
		greetings.Andrew = "I quit! Theo hired me to run the school bus playlist. My first executive decision: no commercials."
		greetings.Theo = "Andrew's on playlist duty now. He tried to take minutes at a drum solo."
	elif completed[5]:
		greetings.Hansel = "The bus was a wash. Now, imagine a billboard you can see from every home. Perfectly round. Full once a month."
		greetings.Andrew = "Hansel's renting the moon for ads. I signed off on the projector. I can't sign off on this. Will you help me take it offline?"
		greetings.Theo = "Andrew saved the route. Go see him at Cloud Nine Mall. He keeps asking if the moon has a returns policy."
	elif completed[4]:
		greetings.Hansel = "Six kiosks gone. No matter! The school bus is now a subscription. Windows cost extra."
		greetings.Andrew = "I should be selling bus passes. Instead I sent Theo the one clause that makes the route free. Find him outside Ridge School. Please don't mention my name."
		greetings.Theo = "Andrew says one free loop voids Hansel's bus contract. I'll lend you my bus. Brake in each gold ring until the stop registers. Ready?"
		greetings.Omotola = "Hansel tried to invoice me for a field trip to our own playground. Theo has a plan. He's outside by the bus stop."
	var options: Array = [
		{"text": "What's new in Redmond?", "action": "chat", "response": profile.get("chat", CHAT.get(person_name, "Beautiful day in Redmond!"))},
		{"text": "Where can I find missions?", "action": "chat", "response": hint}
	]
	var givers := {"Eirini": 0, "Omotola": 1, "Zeke": 2, "Andrew": 4, "Theo": 5}
	if person_name == "Hansel":
		options.push_front({"text": "Who's the fellow with the clipboard?", "action": "chat", "response": "Andrew. My former assistant. He left me a two-week notice and a lifetime supply of paper clips." if completed[6] else "Andrew, my right-hand man. He handles the details. Go ask him about Malware Mallfunction. And if he says ‘confidential,’ tell him I authorized a leak."})
	elif person_name == "Andrew":
		options.push_front({"text": "Does Hansel know about this?", "action": "chat", "response": "He knows now. I left my resignation on the projector." if completed[6] else "He said, ‘Make the complaints disappear.’ I've chosen to interpret that in the way that leaves us with customers."})
		if completed[5] and active_mission < 0:
			options.push_front({"text": "Replay Moon With a View" if completed[6] else "Let's cancel the moon ads!", "action": "mission", "value": 6})
	elif person_name == "John":
		options.push_front({"text": "What's your record?", "action": "chat", "response": "One sip. Forty-seven seconds of hiccups. Zeke tuned his jukebox to me."})
	if person_name == "Theo" and not completed[4]:
		options.push_front({"text": "Can I drive the school bus?", "action": "chat", "response": "Get the Ridge School Bus at a CARS phone, or clear Andrew's kiosks at Cloud Nine Mall and come back for my free bus route."})
	elif givers.has(person_name):
		var mission_id: int = givers[person_name]
		var option_text := "Drive the free route — Fare Game" if mission_id == 5 else "Got an errand for me?"
		if completed[mission_id]:
			option_text = "Can I replay %s?" % MissionManager.MISSIONS[mission_id].title.capitalize()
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
			text = "Ask Eirini, Omotola or Zeke for jobs. For Hansel's story, see Andrew at the mall, Theo at school, then Andrew again. Follow gold markers. Cups buy cars. Seven cards unlock the race and Lake Launcher. Progress saves automatically."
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
				{"text": "Where can I find missions?", "action": "chat", "response": "Ask Eirini at Byte Size Mart, Omotola at school, Zeke at The Cache Bar, or Andrew at Cloud Nine Mall. Seven cards unlock the Overlake stadium race."},
				{"text": "How do I play?", "action": "tutorial", "value": "root"},
				{"text": "Move on", "action": "close"}
			]}
	return {"speaker": "REDMOND", "text": "There is nothing to do here. Yet.", "options": [{"text": "Continue", "action": "close"}]}

static func phone(owned: Array, selected: String, cups: int, card_count: int) -> Dictionary:
	var options: Array = []
	var cars := [
		{"id": "comet", "name": "Red Comet", "cost": 0},
		{"id": "cruiser", "name": "Campus Cruiser", "cost": 10},
		{"id": "rally", "name": "Raccoon Rally", "cost": 25},
		{"id": "launcher", "name": "Lake Launcher", "cost": 40},
		{"id": "van", "name": "Byte Size Express", "cost": 14},
		{"id": "bus", "name": "Ridge School Bus", "cost": 18}
	]
	for car in cars:
		var action := "buy_car"
		var suffix := " — %d cups" % car.cost
		if owned.has(car.id):
			action = "select_car"
			suffix = " — DRIVING" if selected == car.id else " — SELECT"
		elif car.id == "launcher" and card_count < 7:
			action = "locked_car"
			suffix = " — FIND 7 CARDS"
		options.append({"text": car.name + suffix, "action": action, "value": car.id, "cost": car.cost})
	options.append({"text": "Driving help", "action": "tutorial", "value": "driving"})
	options.append({"text": "Hang up", "action": "close"})
	return {"speaker": "CARS VEHICLE PHONE  •  %d CUPS" % cups, "text": "Swap your current vehicle. Try the Express delivery van, or drive a school bus! Theo also gives you the bus for free on his route after Andrew's first job.", "options": options}
