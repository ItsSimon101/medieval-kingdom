extends Node2D

const SAVE := "user://alderford.cfg"
const MAP := Rect2(22, 100, 685, 562)
const NAMES := ["Alder", "Reed", "Moss"]
const PEOPLE := ["Mara and Oren", "Edith and Finn", "Ada and Wren"]
const HOMES := [Vector2(185, 365), Vector2(365, 430), Vector2(507, 375)]
const PLOTS := [Vector2(110, 510), Vector2(415, 552)]
const CREAM := Color("#f6e8c8")
const INK := Color("#26382e")

var state := {"day": 0, "treasury": 0, "grain": 0, "purse": 0, "reserve": 0,
	"barn": false, "plot": -1, "ruling": "Pending", "last": "Advance a day to bring the first harvest to market."}
var selected := 0
var placing := false
var stats: Label
var family: Label
var ledger: Label
var build: Button
var grant: Button
var decline: Button
var notice: Label

func label_at(parent: Node, words: String, pos: Vector2, width: int, font_size: int) -> Label:
	var item := Label.new()
	item.text = words
	item.position = pos
	item.size.x = width
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	item.add_theme_font_size_override("font_size", font_size)
	item.modulate = CREAM
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(item)
	return item

func button(words: String, x: int, y: int, width: int, action: Callable) -> Button:
	var item := Button.new()
	item.text = words
	item.position = Vector2(x, y)
	item.size = Vector2(width, 38)
	item.pressed.connect(action)
	add_child(item)
	return item

func _ready() -> void:
	label_at(self, "Alderford", Vector2(26, 10), 320, 38)
	stats = label_at(self, "", Vector2(26, 63), 800, 18)
	label_at(self, "Household register", Vector2(735, 97), 345, 25)
	for i in NAMES.size():
		button(NAMES[i], 735 + 113*i, 145, 105, inspect.bind(i))
	family = label_at(self, "", Vector2(735, 196), 340, 17)
	label_at(self, "Last harvest", Vector2(735, 315), 340, 23)
	ledger = label_at(self, "", Vector2(735, 353), 340, 17)
	build = button("Place public mill · 36 copper", 735, 454, 338, start_build)
	label_at(self, "Petition · seed for the Alders", Vector2(735, 513), 340, 20)
	label_at(self, "Grant 30 grain for a larger daily crop.", Vector2(735, 547), 340, 16)
	grant = button("Grant seed", 735, 580, 164, rule.bind(true))
	decline = button("Decline", 909, 580, 164, rule.bind(false))
	button("Advance one day", 535, 36, 172, advance)
	button("Save", 884, 37, 88, save_game)
	button("Load", 982, 37, 91, load_game)
	notice = label_at(self, "", Vector2(26, 677), 1048, 17)
	if FileAccess.file_exists(SAVE):
		load_game()
	else:
		refresh("Select a cottage to inspect its household.")

func money(copper: int) -> String:
	return "%dg %ds %dc" % [floori(copper/900.0), floori(copper/30.0)%30, copper%30]

func inspect(index: int) -> void:
	selected = index
	refresh()

func refresh(message := "") -> void:
	stats.text = "Day %d     Treasury  %s     Stores  %d grain" % [state.day, money(state.treasury), state.grain]
	var property: String = ["Cottage and farm", "Cottage and market", "Riverside cottage"][selected]
	if selected == 0 and state.barn:
		property += " and barn (84 copper from harvest sales)"
	family.text = "%s household · %s\n%s\nPurse  %s     Grain  %d" % [NAMES[selected], PEOPLE[selected], property, money(state.purse if selected == 0 else [0, 18, 8][selected]), state.reserve if selected == 0 else 0]
	ledger.text = state.last
	build.disabled = state.plot >= 0 or state.treasury < 36
	grant.disabled = state.ruling != "Pending" or state.grain < 30
	decline.disabled = state.ruling != "Pending"
	if state.ruling != "Pending":
		grant.text = "Seed granted" if state.ruling == "Granted" else "Petition declined"
	else:
		grant.text = "Grant seed"
	if not message.is_empty():
		notice.text = message
	queue_redraw()

func advance() -> void:
	state.day += 1
	var crop := 100
	if state.ruling == "Granted":
		crop += 50
	if state.plot >= 0:
		crop += 50
	var sold := roundi(crop*0.60)
	var tribute := roundi(crop*0.30)
	var tax := roundi(sold*0.30)
	state.reserve += crop-sold-tribute
	state.grain += tribute
	state.purse += sold-tax
	state.treasury += tax
	state.last = "%d grain harvested · %d sold for %d copper. The Alders kept %d grain and %d copper. Your share was %d grain and %d copper." % [crop,sold,sold,crop-sold-tribute,sold-tax,tribute,tax]
	var message := "Market day complete."
	if not state.barn and state.purse >= 84:
		state.purse -= 84
		state.barn = true
		message = "The Alders spent 84 copper from their harvests to build a barn beside the farm."
	refresh(message)

func rule(approved: bool) -> void:
	if state.ruling != "Pending" or (approved and state.grain < 30):
		return
	state.ruling = "Granted" if approved else "Declined"
	if approved:
		state.grain -= 30
	refresh("Seed granted. Future crops gain 50 grain." if approved else "Petition declined. The treasury keeps its grain.")

func start_build() -> void:
	placing = true
	refresh("Choose one of the two marked mill sites.")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var point: Vector2 = event.position
		for i in PLOTS.size():
			if placing and point.distance_to(PLOTS[i]) < 45 and state.treasury >= 36 and state.plot == -1:
				state.plot = i
				state.treasury -= 36
				placing = false
				refresh("The crown spent 36 copper on a mill. Future harvests gain 50 grain.")
				return
		for i in HOMES.size():
			if point.distance_to(HOMES[i]-Vector2(0,12)) < 46:
				inspect(i)
				return

func save_game() -> void:
	var file := ConfigFile.new()
	file.set_value("village","state",state)
	refresh("Village saved." if file.save(SAVE) == OK else "Could not save this village.")

func load_game() -> void:
	var file := ConfigFile.new()
	if file.load(SAVE) != OK:
		refresh("No readable save found.")
		return
	var saved = file.get_value("village","state",null)
	if not saved is Dictionary or not saved.has_all(state.keys()):
		refresh("This save could not be read.")
		return
	state = saved
	placing = false
	refresh("Saved village restored.")

func caption(at: Vector2, words: String) -> void:
	draw_string(ThemeDB.fallback_font, at, words, HORIZONTAL_ALIGNMENT_CENTER, 132, 16, INK)

func house(at: Vector2, words: String, roof: Color, scale_factor := 1.0) -> void:
	draw_set_transform(at,0,Vector2.ONE*scale_factor)
	draw_rect(Rect2(-23,-24,46,32),Color("#ead6a6"))
	draw_colored_polygon(PackedVector2Array([Vector2(-30,-22),Vector2(-5,-50),Vector2(30,-22)]),roof)
	draw_rect(Rect2(-5,-10,10,18),Color("#735440"))
	draw_rect(Rect2(10,-16,7,8),Color("#ffd580"))
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	caption(at+Vector2(-66,28),words)

func _draw() -> void:
	draw_rect(MAP,Color("#9eb889"))
	var river := PackedVector2Array([Vector2(610,100),Vector2(580,190),Vector2(631,295),Vector2(600,415),Vector2(633,535),Vector2(583,662)])
	draw_polyline(river,Color("#729eaa"),64,true)
	for i in 28:
		var p := Vector2(49+(i*137)%505,125+(i*89)%500)
		draw_circle(p,8,Color("#829e73"))
		draw_circle(p-Vector2(2,3),6,Color("#90ab7e"))
	draw_polyline(PackedVector2Array([Vector2(170,220),HOMES[0],HOMES[1],HOMES[2],Vector2(455,252)]),Color("#ccbd96"),15,true)
	for i in 7:
		draw_line(Vector2(230+i*9,242),Vector2(245+i*9,274),Color("#c79d55"),6,true)
	house(Vector2(128,235),"Townhouse",Color("#624951"),1.35)
	house(Vector2(276,226),"Alder farm",Color("#925644"))
	house(Vector2(462,252),"Market",Color("#a96e46"))
	if state.barn:
		house(Vector2(335,302),"Alder barn",Color("#7e4c3a"),0.77)
	for i in HOMES.size():
		if selected == i:
			draw_arc(HOMES[i],34,0,TAU,48,Color("#fff0b0"),3,true)
		house(HOMES[i],NAMES[i]+" cottage",Color("#85644e"))
	if state.plot >= 0:
		house(PLOTS[state.plot],"Crown mill",Color("#555e61"))
	elif placing:
		for p in PLOTS:
			draw_circle(p,27,Color("#e2d6a5"))
			caption(p+Vector2(-66,5),"Mill site")
