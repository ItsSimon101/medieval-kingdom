extends ColorRect

const Manor := preload("res://manor.gd")
const Homes := preload("res://homes.gd")
const City := preload("res://city.gd")
var citizen := -1
var offset := 0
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
	for name_ in ["Council","Families","Deeds","Chronicle","Eastbank","Ward"]:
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
		"Eastbank": census(s.city)
		"Apprentices": guild(s.city)
		"Ward": ward(s)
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

func select_person(id: int) -> void:
	citizen=id
	draw_page()

func turn_page(c: Dictionary,change: int) -> void:
	offset=clampi(offset+change,0,maxi(0,c.living.size()-1))
	draw_page()

func census(c: Dictionary) -> void:
	if citizen>=0 and citizen<c.people.size():
		var p: Dictionary=c.people[citizen]
		action(content,"Back to census",select_person.bind(-1))
		line(content,p.name,26)
		if p.alive:
			var activity:Dictionary=c.errands.people[citizen]
			var roads=village.hamlet.east.life.roads
			var place:String=roads.place(activity.place)
			line(content,("Walking to " if c.errands.clock<activity.arrives else "At ")+place+" · "+activity.reason,18)
			if activity.result!="":line(content,activity.result,16)
			action(content,"Follow resident",locate.bind(citizen))
			var stage:=Homes.stage(c,p.home)
			line(content,"%s · %s · %d residents / %d places" % [Homes.TYPES[Homes.design(p.home)],Homes.LEVELS[stage],City.occupancy(c)[p.home],City.capacity(c,p.home)],17)
			if stage<Homes.COST.size():
				line(content,"Next · %s at %d residents · %dc, %d timber and %d stone" % [Homes.LEVELS[stage+1],Homes.CROWD[stage],Homes.COST[stage],Homes.TIMBER[stage],Homes.MASONRY[stage]],16)
		var years:=City.age(c,p) if p.alive else floori((p.died-p.born)/2.0)
		line(content,"%d years · %s · Home %d · %dc saved" % [years,("Child" if p.job<0 else City.JOBS[p.job]) if p.alive else "Deceased",p.home+1,p.cash])
		line(content,p.decision if p.job>=0 or not c.trainees.has(citizen) else "Learning the %s trade." % City.JOBS[p.training_trade].to_lower())
		if p.has("last_mentor"):
			var master: Dictionary=c.people[p.last_mentor]
			action(content,("Mentor · " if c.trainees.has(citizen) else "Former mentor · ")+master.name,open_resident.bind(master.id))
		for j in City.JOBS.size():
			var count:=City.shifts(p,j)
			if count>0:line(content,"%s · %d paid shifts%s" % [City.JOBS[j],count," · trained" if count>=City.TRAINING_SHIFTS else ""],16)
		for relation in ["parents","children","spouse"]:
			var relatives: Array=([p.spouse] if p.spouse>=0 else []) if relation=="spouse" else p[relation]
			for id in relatives:
				action(content,relation.capitalize()+" · "+c.people[id].name,select_person.bind(id))
		return
	line(content,"Eastbank · "+City.title(c),26)
	line(content,"%d residents · %d children · %d of %d plots developed · %d births · %d deaths" % [c.living.size(),c.living.size()-int(c.jobs.reduce(func(a,b):return a+b,0)),24+c.built,City.LOTS,c.births,c.deaths])
	line(content,"Every two village days mark one year of a resident’s life. Adults choose a trade at 18 and can buy their own home.",16)
	action(content,"Apprentice register · %d learning" % c.trainees.size(),open_page.bind("Apprentices"))
	var jobs:=PackedStringArray()
	for i in City.JOBS.size(): jobs.append("%s %d" % [City.JOBS[i],c.jobs[i]])
	line(content,"   ·   ".join(jobs),16)
	var nav:=HBoxContainer.new()
	content.add_child(nav)
	action(nav,"Previous",turn_page.bind(c,-10)).disabled=offset==0
	action(nav,"Next",turn_page.bind(c,10)).disabled=offset+10>=c.living.size()
	for i in range(offset,mini(offset+10,c.living.size())):
		var p: Dictionary=c.people[c.living[i]]
		action(content,"%s · age %d · %s" % [p.name,City.age(c,p),"Child" if p.job<0 else City.JOBS[p.job]],select_person.bind(p.id))
	line(content,"City chronicle",23)
	for event in c.news: line(content,event,16)

func ward(s: Dictionary) -> void:
	var c: Dictionary=s.city
	var w: Dictionary=c.ward
	line(content,"Eastbank ward meeting",26)
	if w.last_market<0: line(content,"The first meal count comes in at market close.")
	else: line(content,"Last market · %d missed supper · %d ate at the common bakehouse" % [w.missed,w.served])
	line(content,"The common bakehouse",22)
	if w.open:
		line(content,"Open beside the workshops. Each resident who misses a market loaf can eat here for one grain from the exchange. Meals served so far: %d." % w.total_served)
	else:
		var price:int=City.OVEN_COST-w.pledged
		line(content,"Residents have pledged %dc of 96c. When neighbours miss supper, workers with savings contribute. The oven needs 6 timber and 4 stone." % w.pledged)
		action(content,"Pay the balance · %dc" % price,open_oven).disabled=s.treasury<price or c.stock[2]<6 or c.stock[3]<4
	line(content,"A first home",22)
	var id:=City.applicant(c)
	if id>=0:
		var p: Dictionary=c.people[id]
		line(content,"%s has %dc saved and shares home %d with %d other residents. An 18c crown grant covers the gap on a deed." % [p.name,p.cash,p.home+1,City.occupancy(c)[p.home]-1])
		action(content,"Grant 18c toward the purchase",award_land.bind(id)).disabled=s.treasury<City.LAND_GRANT
	elif c.day-w.last_grant<7:line(content,"The next land grant opens on day %d." % (w.last_grant+8))
	else:line(content,"No applicant currently needs an 18c grant to complete an available purchase.")
	line(content,"Household extensions · %d" % w.annexes.size(),22)
	line(content,"Resident owners keep 54c in savings and wait seven days between upgrades. Wings, upper floors and galleries make room for 10, 13 and 16 residents.")
	line(content,"Exchange stores",22)
	for j in City.JOBS.size():
		line(content,"%s · %d in store / %d wanted · %d workers" % [City.GOODS[j].capitalize(),c.stock[j],ceili(City.target(c,j)),c.jobs[j]],16)

func open_oven() -> void:
	if City.commission_oven(village.state):
		village.hamlet.east.bakehouse.show()
		village.refresh(village.state.city.news[0])
	draw_page()

func award_land(id: int) -> void:
	if City.grant_land(village.state,id):
		village.census_day=-1
		village.refresh(village.state.city.news[0])
	draw_page()

func open_resident(id: int) -> void:
	citizen=id
	open_page("Eastbank")

func guild(c: Dictionary) -> void:
	line(content,"Apprentice register",26)
	line(content,"From 13 to 17, residents can train with a local worker. Each productive shift earns one copper. Three shifts qualify them for higher output in that trade.",17)
	if c.trainees.is_empty():line(content,"No apprentices have a placement today.")
	for id in c.trainees:
		var teen: Dictionary=c.people[id]
		var master: Dictionary=c.people[c.trainees[id]]
		action(content,"%s · %s · %d shifts" % [teen.name,City.JOBS[master.job],City.shifts(teen,master.job)],open_resident.bind(id))
		line(content,"Learning from "+master.name,16)

func locate(id: int) -> void:
	close()
	village.hamlet.following=id
	village.hamlet.camera.size=9
	village.update_follow()
