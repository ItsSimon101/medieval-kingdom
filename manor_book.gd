extends ColorRect

const Manor := preload("res://manor.gd")
var village
var page := "Council"
var house := 0
var content := VBoxContainer.new()
var scroll := ScrollContainer.new()
var subhead := Label.new()

func setup(host) -> void:
	village=host
	size=Vector2(1260,730)
	color=Color("#17241ff2")
	mouse_filter=Control.MOUSE_FILTER_STOP
	var sheet:=PanelContainer.new()
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#e9ddc0")
	style.set_corner_radius_all(7)
	style.content_margin_left=32
	style.content_margin_right=32
	style.content_margin_top=20
	style.content_margin_bottom=16
	sheet.add_theme_stylebox_override("panel",style)
	sheet.position=Vector2(140,32)
	sheet.size=Vector2(980,666)
	add_child(sheet)
	var layout:=VBoxContainer.new()
	layout.add_theme_constant_override("separation",10)
	sheet.add_child(layout)
	var top:=HBoxContainer.new()
	layout.add_child(top)
	var title:=line(top,"The manor roll",31)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	action(top,"Close",close)
	layout.add_child(subhead)
	subhead.add_theme_color_override("font_color",Color("#514b38"))
	var tabs:=HBoxContainer.new()
	layout.add_child(tabs)
	for name_ in ["Council","Families","Deeds","Chronicle"]:
		action(tabs,name_,open_page.bind(name_))
	layout.add_child(HSeparator.new())
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	layout.add_child(scroll)
	content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",10)
	scroll.add_child(content)
	hide()

func line(parent: Node,words: String,points:=18) -> Label:
	var item:=Label.new()
	item.text=words
	item.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	item.add_theme_color_override("font_color",Color("#423d30"))
	item.add_theme_font_size_override("font_size",points)
	if points>=22: item.add_theme_font_override("font",village.heading)
	parent.add_child(item)
	return item

func action(parent: Node,words: String,callable_: Callable) -> Button:
	var btn:=Button.new()
	btn.text=words
	btn.custom_minimum_size=Vector2(114,36)
	btn.pressed.connect(callable_)
	parent.add_child(btn)
	return btn

func close() -> void:
	hide()
	village.refresh()

func open_page(which: String) -> void:
	page=which
	show()
	draw_page()

func pick_house(i: int) -> void:
	house=i
	draw_page()

func draw_page() -> void:
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()
	scroll.scroll_vertical=0
	var s: Dictionary=village.state
	subhead.text="%s     •     Popularity %d / 100     •     Crown %dc     •     %d grain" % [Manor.date(s),s.manor.approval,s.treasury,s.grain]
	match page:
		"Council":
			if Manor.available(s):
				var i: int=s.manor.case
				var entry: Array=Manor.CASES[i]
				line(content,entry[0],26)
				line(content,entry[1])
				for j in 2:
					var opt: Array=entry[j+2]
					var cost: String="No payment" if opt[1]=="" else "%d %s from %s" % [opt[2],"grain" if opt[1]=="grain" else "copper",{"treasury":"the crown","grain":"crown stores","reed":"the Reeds","purse":"the Alders"}[opt[1]]]
					var btn:=action(content,opt[0],ruling.bind(i,j))
					btn.disabled=opt[1]!="" and s.get(opt[1],0)<opt[2]
					line(content,"%s · Popularity %+d. %s" % [cost,opt[3],Manor.EFFECTS[opt[4]]],16)
			elif s.manor.case>=Manor.CASES.size(): line(content,"All seven cases have been heard. Your rulings are recorded in the chronicle.",22)
			else: line(content,"Next hearing on village day %d." % (s.manor.founded+1+s.manor.case*2),22)
			line(content,"At 65 popularity, households contribute 12 grain at each change of season.",16)
			if not s.manor.flags.is_empty(): line(content,"Last ruling · "+str(Manor.EFFECTS[s.manor.flags.back()]),16)
		"Families":
			var row:=HBoxContainer.new()
			content.add_child(row)
			for i in Manor.HOUSES.size(): action(row,Manor.HOUSES[i],pick_house.bind(i))
			line(content,Manor.HOUSES[house]+" family",26)
			for id in Manor.FAMILY[house]:
				var held: Array[String]=[]
				for i in 2:
					if s.manor.owners[i]==id: held.append(Manor.ESTATES[i])
				line(content,str(Manor.PEOPLE[id][0])+(" · deceased" if id in s.manor.dead else ""),21)
				line(content,str(Manor.PEOPLE[id][1])+(" · Holds "+", ".join(held) if not held.is_empty() else ""),16)
		"Deeds":
			for i in 2:
				line(content,Manor.ESTATES[i],24)
				line(content,"Owner · "+Manor.owner(s,i)+"     |     "+s.manor.last_income[i])
				if i==0: line(content,"Apples earn 2c each, or 4c with a press. Hugh named his son Oren as heir.",16)
				else: line(content,"Honey earns 3c per jar. An heirless sale costs the buyer 60c and returns 6c to the treasury.",16)
			line(content,"Estate settlement",21)
			line(content,"%dc held by Vale’s estate. Public works and the Alder barn retain their separate ownership." % s.manor.estate_cash,16)
		"Chronicle":
			line(content,"Village chronicle",26)
			for i in range(s.manor.entries.size()-1,-1,-1): line(content,s.manor.entries[i],17)

func ruling(index: int,choice: int) -> void:
	if Manor.decide(village.state,index,choice):
		village.refresh(village.state.manor.entries.back())
	draw_page()
