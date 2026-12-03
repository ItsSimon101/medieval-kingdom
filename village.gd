extends Node2D

const City := preload("res://city.gd")
var census_day := -1
const Manor := preload("res://manor.gd")
var book := preload("res://manor_book.gd").new()
var roll_button: Button
var ward_button: Button

const SAVE := "user://alderford.cfg"
const NAMES := ["Alder", "Reed", "Moss"]
const PEOPLE := ["Mara and Oren", "Edith and Finn", "Ada and Wren"]
const CREAM := Color("#f6e8c8")

const WORKS := ["Granary", "Timber yard", "Mill"]
const PRICE := 36
const INITIAL := {"day": 0, "treasury": 36, "grain": 0, "purse": 0, "reserve": 0,
	"barn": false, "plot": -1, "ruling": "Pending", "last": "Waiting for the first harvest.",
	"granary": -1, "yard": -1, "stored": 0, "bulk": 0, "storing": false, "yard_trip": false,
	"commission": false, "barn_record": "", "time": 0.0, "paused": false, "speed": 1, "cargo": 0, "wood": 0, "stock_grain": 0, "stock_wood": 0,
	"reed": 18, "moss": 8, "reed_last": "No orders dispatched yet.", "moss_last": "No timber delivered yet."}
var state: Dictionary = INITIAL.duplicate()
var view := SubViewport.new()
var frame := TextureRect.new()
var guide: Label
var guide_left := 0.0
var muted := false
var clock_button: Button
var speed_button: Button
var hamlet := preload("res://hamlet.gd").new()
var selected := 0
var project := ""
var property_name := ""
var ledger_title: Label
var stats: Label
var family: Label
var ledger: Label
var build_buttons: Array[Button] = []
var grant: Button
var decline: Button
var notice: Label

var heading := SystemFont.new()

func paper(at: Vector2, dimensions: Vector2, tone: Color) -> void:
	var panel := ColorRect.new()
	panel.position = at
	panel.size = dimensions
	panel.color = tone
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)

func button_skin(fill: String, edge: String) -> StyleBoxFlat:
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color(fill)
	skin.border_color = Color(edge)
	skin.set_border_width_all(1)
	skin.set_corner_radius_all(3)
	return skin

func label_at(parent: Node, words: String, pos: Vector2, width: int, font_size: int) -> Label:
	var item := Label.new()
	item.text = words
	item.position = pos
	item.size.x = width
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	item.add_theme_font_size_override("font_size", font_size)
	item.modulate = Color("#443c30") if pos.x >= 890 and pos.y >= 95 else CREAM
	if font_size >= 20: item.add_theme_font_override("font",heading)
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(item)
	return item

func button(words: String, x: int, y: int, width: int, action: Callable) -> Button:
	var item := Button.new()
	item.text = words
	item.position = Vector2(x, y)
	item.size = Vector2(width, 38)
	item.add_theme_stylebox_override("normal",button_skin("#445449","#75816c"))
	item.add_theme_stylebox_override("hover",button_skin("#596a57","#a49e78"))
	item.add_theme_stylebox_override("pressed",button_skin("#34453d","#c0ae81"))
	item.add_theme_stylebox_override("disabled",button_skin("#d4c6a9","#c2b499"))
	item.add_theme_color_override("font_disabled_color",Color("#675f51"))
	item.add_theme_color_override("font_color",CREAM)
	item.pressed.connect(action)
	add_child(item)
	return item

func _ready() -> void:
	Manor.ensure(state)
	City.ensure(state)
	hamlet.east.life.restore(state)
	census_day = -1
	heading.font_names = PackedStringArray(["Georgia","Liberation Serif","serif"])
	paper(Vector2(15,100),Vector2(874,543),Color("#a69573"))
	paper(Vector2(895,94),Vector2(350,555),Color("#e9ddc0"))
	paper(Vector2(909,328),Vector2(322,1),Color("#c1b292"))
	paper(Vector2(909,452),Vector2(322,1),Color("#c1b292"))
	view.audio_listener_enable_3d = true
	view.msaa_3d = Viewport.MSAA_2X
	view.size = Vector2i(870,537)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	view.add_child(hamlet)
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.position = Vector2(17,103)
	frame.texture = view.get_texture()
	frame.size = Vector2(view.size)
	add_child(frame)
	frame.gui_input.connect(hamlet.handle)
	hamlet.citizen_clicked.connect(inspect_citizen)
	hamlet.household_clicked.connect(inspect)
	hamlet.plot_clicked.connect(place_project)
	hamlet.property_clicked.connect(inspect_property)
	label_at(self,"Wheel  zoom    •    Right drag  orbit    •    Middle drag  pan    •    B  Eastbank    •    C  census    •    P  ward", Vector2(23,645),860,15)
	label_at(self, "Alderford", Vector2(26, 10), 320, 38)
	stats = label_at(self, "", Vector2(26, 63), 800, 18)
	label_at(self, "Household register", Vector2(905, 97), 345, 25)
	for i in NAMES.size():
		button(NAMES[i], 905 + 111*i, 145, 105, inspect.bind(i))
	family = label_at(self, "", Vector2(905, 196), 328, 16)
	ledger_title = label_at(self, "Last transaction", Vector2(905, 337), 340, 23)
	ledger = label_at(self, "", Vector2(905, 372), 328, 16)
	for i in WORKS.size():
		var choice := button(WORKS[i],905+i*111,465,108,start_build.bind(WORKS[i]))
		choice.tooltip_text = "36 copper · " + effect(WORKS[i])
		build_buttons.append(choice)
	label_at(self, "Petition · seed for the Alders", Vector2(905, 513), 340, 20)
	label_at(self, "Grant 30 grain for a larger daily crop.", Vector2(905, 547), 328, 16)
	grant = button("Grant seed", 905, 580, 164, rule.bind(true))
	decline = button("Decline", 1077, 580, 164, rule.bind(false))
	ward_button = button("Ward meeting",280,21,172,show_roll.bind("Ward"))
	clock_button = button("Pause", 470, 21, 100, toggle_clock)
	speed_button = button("1×", 580, 21, 70, cycle_speed)
	button("Walk the lane",687,21,156,toggle_view)
	roll_button = button("Manor roll",852,21,177,show_roll.bind("Council"))
	add_child(book)
	book.setup(self)
	hamlet.deed_clicked.connect(show_roll.bind("Deeds"))
	button("Save", 1054, 37, 88, save_game)
	button("Load", 1152, 37, 91, load_game)
	notice = label_at(self, "", Vector2(26, 677), 1210, 17)
	if FileAccess.file_exists(SAVE):
		load_game()
	else:
		refresh("Choose a 36c public work, then click a marked site. Select a building to inspect it.")
		tick(18.8)
	guide = label_at(self,"",Vector2(20,674),1220,17)
	guide.modulate = Color.WHITE
	guide.add_theme_color_override("font_shadow_color",Color("#19231e"))
	guide.add_theme_constant_override("shadow_offset_x",2)
	guide.add_theme_constant_override("shadow_offset_y",2)
	toggle_view()

func toggle_view() -> void:
	hamlet.stop_following()
	var entering := not hamlet.wander.active
	for child in get_children():
		if child is CanvasItem and child != frame and child != guide and child != book:
			child.visible = not entering
	if entering:
		hamlet.wander.enter(hamlet)
		frame.position = Vector2.ZERO
		view.size = Vector2i(1260,730)
		frame.size = Vector2(view.size)
		guide.text = "WASD  walk    •    Click to look around    •    ← →  turn    •    Tab / Esc  govern    •    B  Eastbank    •    C  census    •    P  ward    •    R  manor roll    •    M  sound"
		guide_left = 9
	else:
		hamlet.wander.leave(hamlet)
		frame.position = Vector2(17,103)
		view.size = Vector2i(870,537)
		frame.size = Vector2(view.size)
	guide.visible = entering

func inspect_citizen(id: int) -> void:
	book.offset = 0
	book.citizen = id
	show_roll("Eastbank")

func show_roll(which: String) -> void:
	if hamlet.wander.active: toggle_view()
	book.move_to_front()
	book.open_page(which)

func _input(event: InputEvent) -> void:
	if not is_instance_valid(guide): return
	if event is InputEventKey and event.pressed and not event.echo:
		if book.visible:
			if event.keycode in [KEY_ESCAPE,KEY_R,KEY_TAB,KEY_C,KEY_P]:
				book.close()
				get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_ESCAPE and hamlet.following>=0:
			hamlet.stop_following()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_B:
			hamlet.stop_following()
			if hamlet.wander.active:
				hamlet.wander.position = Vector3(17.2,0,1.3)
				hamlet.wander.heading = -1.35
				hamlet.wander.update_camera(hamlet)
			else:
				hamlet.focus = Vector3(30,0,0)
				hamlet.camera.size = 46
				hamlet.aim()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_P:
			show_roll("Ward")
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_C:
			inspect_citizen(-1)
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_R:
			show_roll("Council")
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_TAB or (event.keycode == KEY_ESCAPE and hamlet.wander.active):
			toggle_view()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_M:
			muted = not muted
			AudioServer.set_bus_mute(0,muted)
	elif hamlet.wander.active:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			hamlet.wander.look(event.relative)

func money(copper: int) -> String:
	return "%dg %ds %dc" % [floori(copper/900.0), floori(copper/30.0)%30, copper%30]

func inspect(index: int) -> void:
	property_name = ""
	selected = index
	refresh()

func refresh(message := "") -> void:
	var t := float(state.time)
	var minutes := 360 + floori(t*35)
	stats.text = "Day %d   %02d:%02d     Treasury  %s     Stores  %d grain" % [state.day+1, floori(minutes/60.0), minutes%60, money(state.treasury), state.grain]
	ward_button.text = "%d missed supper" % state.city.ward.missed if state.city.ward.missed>0 else "Ward meeting"
	roll_button.text = "Court in session" if Manor.available(state) else "Manor roll"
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
			if state.storing and t >= 4 and t < 12: activity = "Storing %d grain in the granary" % state.cargo
			if t >= 20: activity = "Walking home to the kitchen" if t < 22 else "Home for the evening"
			if t < 2: activity = "Walking out to the field"
			stock = "%d grain reserved%s" % [state.reserve," · owns barn" if state.barn else ""]
			if state.granary >= 0: stock += " · %d in granary" % state.stored
			purse = state.purse
			ledger.text = state.last
		1:
			activity = "Opening the market"
			if t >= 4 and t < 12: activity = "Preparing timber orders" if state.storing else "Waiting for Oren’s grain"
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
	ledger_title.text = "Last transaction"
	if property_name != "":
		family.text = property_name + "\n" + ownership(property_name)
		ledger_title.text = "In the village"
		match property_name:
			"Granary": ledger.text = "%d grain in storage for the next bulk sale." % state.stored
			"Timber yard": ledger.text = state.moss_last
			"Barn", "Mill": ledger.text = state.last
	for i in WORKS.size():
		var built := site_for(WORKS[i]) >= 0
		build_buttons[i].disabled = built or state.treasury < PRICE
		build_buttons[i].text = "Cancel" if project == WORKS[i] else WORKS[i]
	grant.disabled = state.ruling != "Pending" or state.grain < 30
	decline.disabled = state.ruling != "Pending"
	if state.ruling != "Pending":
		grant.text = "Seed granted" if state.ruling == "Granted" else "Petition declined"
	else:
		grant.text = "Grant seed"
	if not message.is_empty():
		notice.text = message
	hamlet.update_village(selected,state,project,property_name)
	hamlet.update_estates(state)
	show_workers()

func toggle_clock() -> void:
	state.paused = not state.paused
	refresh()

func cycle_speed() -> void:
	state.speed = 1 if state.speed == 4 else state.speed * 2
	refresh()

var follow_notice:=""
func update_follow() -> void:
	var id:=hamlet.following
	if id<0:
		if follow_notice!="" and notice.text==follow_notice:notice.text=""
		follow_notice=""
		return
	if not state.city.people[id].alive:
		hamlet.stop_following()
		notice.text=state.city.people[id].name+" has died."
		return
	var a:Dictionary=state.city.errands.people[id]
	var place:=hamlet.east.life.roads.place(a.place)
	follow_notice="%s    ·    %s %s    ·    %s    ·    Esc to stop" % [state.city.people[id].name,"Walking to" if state.city.errands.clock<a.arrives else "At",place,a.reason]
	notice.text=follow_notice
	hamlet.focus=hamlet.east.positions[id]
	hamlet.pointer.position=hamlet.focus+Vector3.UP*1.62
	hamlet.pointer.show()
	hamlet.aim()

func _process(delta: float) -> void:
	hamlet.wander.tick(hamlet,delta)
	if hamlet.wander.active:
		guide_left = maxf(0,guide_left-delta)
		guide.visible = guide_left>0
	if not state.paused and not book.visible:
		tick(delta * state.speed * (.12 if hamlet.wander.active else 1.0))
	update_follow()

func tick(seconds: float) -> void:
	var before: float = state.time
	var after := before + seconds
	while after >= 24:
		process_interval(before,24)
		state.day += 1
		Manor.dawn(state)
		City.dawn(state)
		hamlet.east.life.begin(state.city)
		after -= 24
		before = 0
	process_interval(before,after)
	state.time = after
	if floori(before*35) != floori(after*35) or after < seconds:
		refresh()
	else:
		show_workers()

func show_workers() -> void:
	if census_day != state.day:
		hamlet.east.sync(state.city)
		census_day = state.day
	hamlet.east.animate(state.city,state.time)
	hamlet.show_routines(state.time,state.cargo,state.wood,state.stock_grain,state.stock_wood,state.granary if state.storing else -1,state.yard if state.yard_trip else -1)

func process_interval(before: float, after: float) -> void:
	hamlet.east.life.advance(state.city,after)
	if before < 4 and after >= 4:
		Manor.harvest(state)
		if state.commission:
			state.barn = true
			state.commission = false
			notice.text = "The Alder barn is finished. Click it to see the commission."
		var crop := 110 if state.barn else 100
		if state.ruling == "Granted": crop += 50
		if state.plot >= 0: crop += 50
		state.cargo = roundi(crop*.6)
		var tribute := roundi(crop*.3)
		state.grain += tribute
		state.reserve += crop-tribute-state.cargo
		state.storing = state.granary >= 0 and state.day % 2 == 0
		if not state.storing:
			state.bulk = state.stored
			state.cargo += state.stored
			state.stored = 0
	if before < 8 and after >= 8:
		state.yard_trip = state.yard >= 0
		state.wood = (12 if state.yard_trip else 6) + (2 if Manor.has(state,"axle") else 0)
	if before < 12 and after >= 12:
		if state.storing:
			state.stored += state.cargo
			state.last = "Day %d · Stored %d grain for tomorrow’s bulk order." % [state.day+1,state.cargo]
			state.cargo = 0
		else:
			var sold: int = state.cargo
			var gross: int = sold + floori(state.bulk/5.0)
			state.bulk = 0
			var tax := roundi(gross*.3)
			state.treasury += tax
			state.purse += gross-tax
			state.stock_grain += sold
			state.cargo = 0
			state.last = "Day %d · Delivered %d grain. Earned %dc after %dc crown tax." % [state.day+1,sold,gross-tax,tax]
	if before < 16 and after >= 16:
		var commission_now: bool = not state.barn and not state.commission and state.purse >= 84 and state.wood >= 6
		if commission_now:
			state.purse -= 84
			state.moss += 12
			state.wood -= 6
			state.commission = true
			state.barn_record = "Day %d · Alders paid Moss 12c for 6 timber and builders 72c." % (state.day+1)
			state.last = state.barn_record
			notice.text = "The Alders commissioned a barn. Work finishes next morning."
		var payment: int = state.wood*2
		state.moss += payment
		state.stock_wood += state.wood
		state.moss_last = "Day %d · Delivered %d timber for %dc to the merchant order." % [state.day+1,state.wood,payment]
		if commission_now: state.moss_last = "Sold 6 timber to the Alders for 12c. Merchant sales: %dc." % payment
		state.wood = 0
	if before < 20 and after >= 20:
		City.market_close(state)
		Manor.sell(state)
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

func site_for(kind: String) -> int:
	match kind:
		"Granary": return state.granary
		"Timber yard": return state.yard
		"Mill": return state.plot
	return -1

func effect(kind: String) -> String:
	match kind:
		"Granary": return "Stores alternate harvests. Merchants pay 1c extra per 5 stored grain on the next sale."
		"Timber yard": return "Ada takes the yard route and delivers 12 timber per day instead of 6."
		"Mill": return "Adds 50 grain to each harvest."
		"Barn": return "Sheltered threshing adds 10 grain per harvest."
	return ""

func ownership(kind: String) -> String:
	if kind == "Barn":
		return "Alder family · " + state.barn_record + " " + effect(kind)
	return "Crown property · Treasury paid 36c. " + effect(kind)

func inspect_property(kind: String) -> void:
	property_name = kind
	refresh()

func start_build(kind: String) -> void:
	if project == kind:
		project = ""
		refresh("Placement cancelled.")
	elif kind in WORKS and site_for(kind) < 0 and state.treasury >= PRICE:
		project = kind
		refresh("Choose a marked site for the %s · 36c. %s" % [kind.to_lower(),effect(kind)])

func place_project(index: int) -> void:
	if project == "" or state.treasury < PRICE or index < 0 or index >= hamlet.PLOTS.size():
		return
	if index in [state.granary,state.yard,state.plot] or site_for(project) >= 0:
		return
	match project:
		"Granary": state.granary = index
		"Timber yard": state.yard = index
		"Mill": state.plot = index
	state.treasury -= PRICE
	property_name = project
	project = ""
	refresh("Construction complete. " + effect(property_name))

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
	hamlet.stop_following()
	Manor.ensure(state)
	City.ensure(state)
	hamlet.east.life.restore(state)
	census_day = -1
	project = ""
	property_name = ""
	if state.barn and state.barn_record == "": state.barn_record = "Paid 84c under the original barn contract."
	refresh("Saved village restored.")
