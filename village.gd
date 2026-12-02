extends Node2D

const SAVE := "user://alderford.cfg"
const NAMES := ["Alder", "Reed", "Moss"]
const PEOPLE := ["Mara and Oren", "Edith and Finn", "Ada and Wren"]
const CREAM := Color("#f6e8c8")

const INITIAL := {"day": 0, "treasury": 0, "grain": 0, "purse": 0, "reserve": 0,
	"barn": false, "plot": -1, "ruling": "Pending", "last": "Waiting for the first harvest.",
	"time": 0.0, "paused": false, "speed": 1, "cargo": 0, "wood": 0, "stock_grain": 0, "stock_wood": 0,
	"reed": 18, "moss": 8, "reed_last": "No orders dispatched yet.", "moss_last": "No timber delivered yet."}
var state: Dictionary = INITIAL.duplicate()
var clock_button: Button
var speed_button: Button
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
	label_at(self, "Last transaction", Vector2(735, 337), 340, 23)
	ledger = label_at(self, "", Vector2(735, 372), 340, 17)
	build = button("Place public mill · 36 copper", 735, 465, 338, start_build)
	label_at(self, "Petition · seed for the Alders", Vector2(735, 513), 340, 20)
	label_at(self, "Grant 30 grain for a larger daily crop.", Vector2(735, 547), 340, 16)
	grant = button("Grant seed", 735, 580, 164, rule.bind(true))
	decline = button("Decline", 909, 580, 164, rule.bind(false))
	clock_button = button("Pause", 470, 21, 100, toggle_clock)
	speed_button = button("1×", 580, 21, 70, cycle_speed)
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
	var t := float(state.time)
	var minutes := 360 + floori(t*35)
	stats.text = "Day %d   %02d:%02d     Treasury  %s     Stores  %d grain" % [state.day+1, floori(minutes/60.0), minutes%60, money(state.treasury), state.grain]
	clock_button.text = "Play" if state.paused else "Pause"
	speed_button.text = "%d×" % state.speed
	var activity: String
	var stock: String
	var purse: int
	match selected:
		0:
			activity = "Harvesting the field"
			if t >= 4 and t < 12: activity = "Carrying %d grain to market" % state.cargo
			elif t >= 12 and t < 20: activity = "Walking back to the field"
			elif t >= 20: activity = "Waiting for the morning harvest"
			stock = "%d grain reserved%s" % [state.reserve," · owns barn" if state.barn else ""]
			purse = state.purse
			ledger.text = state.last
		1:
			activity = "Opening the market"
			if t >= 4 and t < 12: activity = "Waiting for Oren’s grain"
			elif t >= 12 and t < 16: activity = "Waiting for Ada’s timber"
			elif t >= 16 and t < 20: activity = "Packing the merchant order"
			elif t >= 20: activity = "Closing up and heading home"
			stock = "Stall stock · %d grain, %d timber" % [state.stock_grain,state.stock_wood]
			purse = state.reed
			ledger.text = state.reed_last
		2:
			activity = "Cutting timber in the grove"
			if t >= 8 and t < 16: activity = "Carrying %d timber to market" % state.wood
			elif t >= 16: activity = "Returning to the grove"
			stock = "%d cut timber on hand" % state.wood
			purse = state.moss
			ledger.text = state.moss_last
	family.text = "%s household · %s\n%s · %s\n%s\nPurse  %s" % [NAMES[selected], PEOPLE[selected], ["Oren","Edith","Ada"][selected],activity,stock,money(purse)]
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
	show_workers()

func toggle_clock() -> void:
	state.paused = not state.paused
	refresh()

func cycle_speed() -> void:
	state.speed = 1 if state.speed == 4 else state.speed * 2
	refresh()

func _process(delta: float) -> void:
	if not state.paused:
		tick(delta * state.speed)

func tick(seconds: float) -> void:
	var before: float = state.time
	var after := before + seconds
	while after >= 24:
		process_interval(before,24)
		state.day += 1
		after -= 24
		before = 0
	process_interval(before,after)
	state.time = after
	if floori(before*35) != floori(after*35) or after < seconds:
		refresh()
	show_workers()

func show_workers() -> void:
	hamlet.show_routines(state.time,state.cargo,state.wood,state.stock_grain,state.stock_wood)

func process_interval(before: float, after: float) -> void:
	if before < 4 and after >= 4:
		var crop := 100
		if state.ruling == "Granted": crop += 50
		if state.plot >= 0: crop += 50
		state.cargo = roundi(crop*.6)
		var tribute := roundi(crop*.3)
		state.grain += tribute
		state.reserve += crop-tribute-state.cargo
	if before < 8 and after >= 8:
		state.wood = 6
	if before < 12 and after >= 12:
		var sold: int = state.cargo
		var tax := roundi(sold*.3)
		state.treasury += tax
		state.purse += sold-tax
		state.stock_grain += sold
		state.cargo = 0
		state.last = "Day %d · Delivered %d grain. Earned %dc after %dc crown tax." % [state.day+1,sold,sold-tax,tax]
		if not state.barn and state.purse >= 84:
			state.barn = true
			state.purse -= 84
			state.last += " Built barn for 84c."
	if before < 16 and after >= 16:
		var payment: int = state.wood*2
		state.moss += payment
		state.stock_wood += state.wood
		state.moss_last = "Day %d · Delivered %d timber for %dc to the merchant order." % [state.day+1,state.wood,payment]
		state.wood = 0
	if before < 20 and after >= 20:
		var fee := ceili((state.stock_grain + state.stock_wood)/10.0)
		state.reed += fee
		state.reed_last = "Day %d · Dispatched %d grain and %d timber. Merchant paid %dc handling." % [state.day+1,state.stock_grain,state.stock_wood,fee]
		state.stock_grain = 0
		state.stock_wood = 0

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
	if not saved is Dictionary or not saved.has_all(["day","treasury","grain","purse","reserve","barn","plot","ruling","last"]):
		refresh("This save could not be read.")
		return
	state = INITIAL.duplicate()
	state.merge(saved,true)
	placing = false
	refresh("Saved village restored.")
