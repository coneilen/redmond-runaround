extends RefCounted
## Decorative only. The episode owns the roots, stateful labels and lifetimes.
const Art := preload("res://scripts/episode_art.gd")
const Sights := preload("res://scripts/redmond_sights.gd")

static func _disc(parent: Node3D, pos: Vector3, radius: float, depth: float, tint: Color) -> MeshInstance3D:
	var disc := Toon.cylinder(parent,radius,depth,pos,tint)
	disc.rotation.x = PI/2
	return disc

static func _print(parent: Node3D, text: String, pos: Vector3, height: float, color: Color) -> Label3D:
	var label := Toon.label(parent,text,pos,64,color)
	label.outline_size = 0
	label.pixel_size = height/64.0
	return label

static func _seal(parent: Node3D, pos: Vector3, radius: float, tint := Art.GOLD) -> void:
	var badge := Node3D.new()
	parent.add_child(badge)
	badge.position = pos
	badge.scale = Vector3.ONE*radius
	_disc(badge,Vector3.ZERO,1,.16,Art.INK)
	_disc(badge,Vector3.BACK*.1,.87,.08,tint)
	for side in [-1,1]:
		for y in [-.28,.13]:
			Toon.box(badge,Vector3(.72,.19,.09),Vector3(side*.249,y,.16),Art.INK).rotation.z = -side*.6

static func fee_notice(root: Node3D) -> Label3D:
	# The evidence camera aims at y=8. Face the actual photo spot, and
	# keep both supports outside the falling rider's silhouette.
	root.rotation.y = -1.08
	for side in [-1,1]:
		var foot := Vector3(side*2.53,0,0)
		Toon.cylinder(root,.167,8,foot+Vector3.UP*4,Art.INK)
		Toon.cylinder(root,.33,.83,foot+Vector3.UP*.415,Sights.TEAL)
		for y in [.88,5.93]:
			Toon.cylinder(root,.238,.23,foot+Vector3.UP*y,Art.GOLD)
	var face := Toon.box(root,Vector3(7.36,3.64,.49),Vector3.UP*8,Art.INK)
	Toon.box(face,Vector3(7.12,3.39,.12),Vector3.BACK*.28,Art.GOLD)
	Toon.box(face,Vector3(6.94,3.21,.08),Vector3.BACK*.36,Art.INK)
	Toon.box(face,Vector3(6.76,1.03,.12),Vector3(0,.96,.406),Sights.TEAL)
	_print(face,"DEPARTMENT OF GOING UP",Vector3(0,.96,.48),.426,Art.PAPER)
	_seal(face,Vector3(0,2.04,.37),.66)
	for side in [-1,1]:
		for y in [-1.33,1.33]:
			_disc(face,Vector3(3.24*side,y,.49),.072,.071,Art.GOLD)
	return _print(face,"",Vector3(0,-.52,.43),.461,Art.GOLD)

static func noticeboard(parent: Node) -> Label3D:
	var board := Node3D.new()
	board.name = "CommunityBoard"
	# Keep the entire cap and both posts clear of the maple at (-26, -14).
	board.position = Vector3(-30,0,-16)
	parent.add_child(board)
	for side in [-1,1]:
		var post := Vector3(side*1.97,1.72,0)
		Toon.box(board,Vector3(.23,3.42,.29),post,Sights.WOOD)
		Toon.box(board,Vector3(.33,.51,.36),Vector3(post.x,.26,0),Art.INK)
	var frame := Toon.box(board,Vector3(4.58,2.59,.32),Vector3.UP*2.22,Art.INK)
	Toon.box(frame,Vector3(4.39,2.41,.14),Vector3.BACK*.18,Sights.WOOD)
	Toon.box(frame,Vector3(4.17,2.19,.06),Vector3.BACK*.265,Color("ce8951"))
	Toon.box(frame,Vector3(5,.17,1.06),Vector3(0,1.4,0),Art.INK).rotation.x = .21
	Toon.box(frame,Vector3(4.96,.13,1.04),Vector3(0,1.485,.02),Sights.RED).rotation.x = .21
	Toon.box(frame,Vector3(4.19,.51,.14),Vector3(0,.87,.34),Sights.TEAL)
	_print(frame,"REDMOND   •   COMMUNITY NEWS",Vector3(0,.865,.423),.198,Art.PAPER)
	for side in [-1,1]:
		for i in range(2):
			var note := Toon.box(frame,Vector3(.47,.58,.04),Vector3(side*1.711,.176-i*.787,.33),Art.GOLD if i==0 else Art.TEAL)
			note.rotation.z = side*(.12 if i else -.17)
			for j in range(3):
				Toon.box(note,Vector3(.32-.053*j,.025,.012),Vector3(0,.064-.088*j,.022),Sights.WOOD)
			Toon.sphere(note,.052,Vector3(0,.197,.04),Art.BERRY)
	var paper := Toon.box(frame,Vector3(2.69,1.42,.048),Vector3(0,-.219,.36),Art.PAPER)
	paper.rotation.z = .031
	for side in [-1,1]:
		Toon.sphere(paper,.067,Vector3(side*1.132,.576,.053),Art.BERRY)
	return _print(paper,"",Vector3(0,-.032,.036),.154,Art.INK)

static func director(coon: Node3D) -> Label3D:
	# Local raccoon front is -Z. Turn the new executive toward the avenue.
	coon.rotation.y = PI-.28
	coon.position.y = .30
	var hat := Toon.cylinder(coon,.56,.1,Vector3(.075,1.793,-.026),Art.INK)
	hat.rotation.z = -.13
	Toon.cylinder(hat,.39,.49,Vector3.UP*.28,Art.INK,.445)
	Toon.cylinder(hat,.428,.124,Vector3.UP*.15,Art.BERRY)
	Toon.box(hat,Vector3(.158,.105,.05),Vector3(0,.15,-.427),Art.GOLD)
	for side in [-1,1]:
		Toon.box(coon,Vector3(.073,.42,.05),Vector3(side*.135,.627,-.554),Art.BERRY).rotation.z = -side*.54
	var badge := Node3D.new()
	coon.add_child(badge)
	badge.rotation.y = PI
	_seal(badge,Vector3(0,.43,.626),.215)
	var tag := Toon.label(coon,"DIRECTOR",Vector3(0,2.75,0),39,Art.GOLD)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.pixel_size = .008
	return tag

static func letter(root: Node3D) -> void:
	root.position = Vector3(0,-.418,1.016)
	root.rotation.z = -.14
	Toon.box(root,Vector3(.66,.437,.051),Vector3.ZERO,Art.INK)
	for side in [-1,1]:
		var sheet := Toon.box(root,Vector3(.633,.408,.012),Vector3(0,0,side*.031),Art.PAPER)
		sheet.rotation.y = PI if side<0 else 0.0
		for fold in [-1,1]:
			Toon.box(sheet,Vector3(.36,.016,.008),Vector3(fold*.15,.085,.011),Sights.WOOD).rotation.z = fold*.59
			Toon.box(sheet,Vector3(.315,.01,.008),Vector3(fold*.18,-.108,.011),Color("d7a36a")).rotation.z = -fold*.53
			Toon.box(sheet,Vector3(.046,.115,.013),Vector3(fold*.03,-.108,.018),Art.BERRY).rotation.z = fold*.26
		_seal(sheet,Vector3(0,-.026,.029),.09,Art.CORAL)
		Toon.box(sheet,Vector3(.103,.088,.01),Vector3(.235,.136,.02),Sights.TEAL)
		_print(sheet,"404",Vector3(.235,.136,.028),.041,Art.PAPER)

static func courier(van: TrafficCar) -> void:
	var body := van.get_node("Coachwork") as Node3D
	body.get_node("Branding").hide()
	for side in [-1,1]:
		var sideboard := Toon.box(body,Vector3(2.62,.98,.084),Vector3(side*1.131,1.46,.891),Art.INK)
		sideboard.rotation.y = side*PI/2
		_print(sideboard,"SHREDDER\nEXPRESS",Vector3(0,0,.052),.312,Art.PAPER)
		for i in range(3):
			Toon.box(sideboard,Vector3(.107,.42,.032),Vector3(side*(.72+i*.19),-.73,.063),Art.GOLD).rotation.z = side*.38
	var roof := Toon.box(body,Vector3(1.79,.787,.47),Vector3(0,2.59,.73),Art.INK)
	for end in [-1,1]:
		var panel := Toon.box(roof,Vector3(1.62,.631,.055),Vector3(0,0,.251*end),Art.GOLD)
		panel.rotation.y = PI if end<0 else 0.0
		_print(panel,"404",Vector3(0,0,.04),.51,Art.INK)
	_seal(body,Vector3(0,1.43,2.708),.443)
