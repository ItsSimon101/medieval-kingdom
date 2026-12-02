extends Node2D

const SAVE := "user://alderford.cfg"
const NAMES := ["Alder", "Reed", "Moss"]
const PEOPLE := ["Mara and Oren", "Edith and Finn", "Ada and Wren"]
const CREAM := Color("#f6e8c8")

var state := {"day": 0, "treasury": 0, "grain": 0, "purse": 0, "reserve": 0,
	"barn": false, "plot": -1, "ruling": "Pending", "last": "Advance a day to bring the first harvest to market."}
var hamlet := preload("res://hamlet.gd").new()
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
	var view := SubViewport.new()
	view.size = Vector2i(700,537)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	view.add_child(hamlet)
	var frame := TextureRect.new()
	frame.position = Vector2(17,103)
	frame.texture = view.get_texture()
	frame.size = Vector2(view.size)
	add_child(frame)
	frame.gui_input.connect(hamlet.handle)
	hamlet.household_clicked.connect(inspect)
	hamlet.plot_clicked.connect(place_mill)
	label_at(self,"Wheel  zoom     •     Right drag  orbit     •     Middle drag  pan", Vector2(23,645),690,15)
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
	hamlet.update_village(selected,state.barn,state.plot,placing)

func advance() -> void:
	hamlet.start_trip()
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

func place_mill(index: int) -> void:
	if placing and state.treasury >= 36 and state.plot == -1:
		state.plot = index
		state.treasury -= 36
		placing = false
		refresh("The crown spent 36 copper on a mill. Future harvests gain 50 grain.")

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
	hamlet.reset_trip()
	state = saved
	placing = false
	refresh("Saved village restored.")
