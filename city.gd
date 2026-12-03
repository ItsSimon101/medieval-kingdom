extends RefCounted

const Homes := preload("res://homes.gd")
const Layout := preload("res://city_layout.gd")
const JOBS := ["Grower","Baker","Woodcutter","Mason","Smith","Weaver"]
const GOODS := ["grain","bread","timber","stone","tools","cloth"]
const YIELD := [7,6,6,4,4,5]
const PRICE := [1,2,2,2,3,2]
const FIRST := ["Elsa","Mikkel","Rowan","Nora","Tomas","Willow","Iris","Jory","Alma","Bran","Anna","Silas","Otto","Inga","Robin","Freja","Hugo","Liv","Leif","Astrid","Eske","Sigrid","Tove","Nils","Vera","Ansel","Mira","Runa","Asta","Bo","Ida"]
const LAST := ["Lind","Ash","Brook","Thorne","Birch","Elm","Wick","Dale","Storm","Flint","Fenn","Pike","Frost","Holt","Vale","Beck","Hart","Lund","Pond","Marsh","Oak","Birke","Fox","Glen"]
const LOTS := 78
const PLOT_FEE := 30
const TAX := 4

static func plot(index: int) -> Vector3:
	return Layout.plot(index)

static func shop(job: int) -> Vector3:
	return Layout.SHOP_POINTS[job]
static func age(c: Dictionary,p: Dictionary) -> int: return floori((c.day-p.born)/2.0)
static func resident(c: Dictionary,id: int) -> Dictionary: return c.people[id]
static func title(c: Dictionary) -> String: return ["Village","Market town","Borough","City"][c.rank]
static func log_event(c: Dictionary,words: String) -> void:
	c.news.push_front("Day %d · %s" % [c.day+1,words])
	if c.news.size()>80: c.news.pop_back()

static func add(c: Dictionary,surname: String,years: int,home: int,parents: Array) -> Dictionary:
	var id: int=c.people.size()
	var person := {"id":id,"name":FIRST[(id*13+floori(id/31.0))%FIRST.size()]+" "+surname,"surname":surname,
		"born":c.day-years*2,"parents":parents,"children":[],"spouse":-1,"home":home,"job":-1,"cash":0,"alive":true,
		"last_birth":-999,"life":69+(id*11+3)%23,"decision":"Growing up at home.","last_pay":0,"career_day":-99}
	c.people.append(person)
	c.living.append(id)
	for parent in parents: c.people[parent].children.append(id)
	return person

static func ensure(s: Dictionary) -> void:
	if s.has("city"):
		ensure_ward(s.city)
		if not s.city.has("trainees"): place_apprentices(s.city)
		return
	var c := {"day":int(s.day),"people":[],"living":[],"lots":[],"stock":[46,75,47,38,24,34],"jobs":[0,0,0,0,0,0],
		"market":5200,"news":[],"rank":0,"births":0,"deaths":0,"built":0,"exports":0,"imported":0}
	s.city=c
	ensure_ward(c)
	for i in LOTS: c.lots.append({"owner":-1,"built":false})
	# The bridge opens onto an established settlement with families at different life stages.
	for i in 24:
		var lot := 18+i
		var year := 64 if i==0 else 34+(i*7)%21
		var a:=add(c,LAST[i],year,lot,[])
		var b:=add(c,LAST[i],year-2,lot,[])
		a.spouse=b.id
		b.spouse=a.id
		a.cash=25+i%8
		b.cash=18+i%11
		c.lots[lot]={"owner":a.id,"built":true}
		var child:=add(c,LAST[i],6+(i*7)%12,lot,[a.id,b.id])
		child.cash=6+i%8
	for id in c.living:
		var p: Dictionary=c.people[id]
		if age(c,p)>=18:
			choose(c,p,true)
			p.career_day=c.day-5
	place_apprentices(c)
	log_event(c,"The Eastbank census opens with 24 households and 72 residents.")

static func target(c: Dictionary,j: int) -> float:
	var n: int=c.living.size()
	return [n*1.3,n*1.65,n*.68,n*.48,n*.42,n*.62][j]

const TRAINING_SHIFTS := 3

static func shifts(p: Dictionary,j: int) -> int:
	return p.get("lessons",{}).get(j,0)

static func trade_score(c: Dictionary,p: Dictionary,j: int) -> float:
	var ideal:=target(c,j)
	var workers: int=c.jobs[j]-(1 if p.job==j else 0)
	var need: float=(ideal-c.stock[j]-workers*YIELD[j]*.85)/ideal
	var aptitude: float=((int(p.id)*11+j*7+int(p.id)*j)%17)/90.0
	return need+aptitude+mini(shifts(p,j),TRAINING_SHIFTS)*.055

static func place_apprentices(c: Dictionary) -> void:
	var previous: Dictionary=c.get("trainees",{})
	var available: Dictionary={}
	var teens: Array=[]
	for id in c.living:
		var p: Dictionary=c.people[id]
		var years:=age(c,p)
		if years>=13 and years<18: teens.append(id)
		elif years>=24 and p.job>=0 and c.day-p.career_day>=3: available[id]=true
	var assigned: Dictionary={}
	for id in teens:
		var mentor: int=previous.get(id,-1)
		if available.has(mentor) and c.people[mentor].job==c.people[id].get("training_trade",-1):
			assigned[id]=mentor
			available.erase(mentor)
	for id in teens:
		if assigned.has(id):continue
		var p: Dictionary=c.people[id]
		var best:=-1
		var highest:=-INF
		for mentor in available:
			var master: Dictionary=c.people[mentor]
			var score:=trade_score(c,p,master.job)-plot(p.home).distance_to(plot(master.home))*.002
			if mentor in p.parents:score+=.045
			if score>highest:
				best=mentor
				highest=score
		if best>=0:
			assigned[id]=best
			available.erase(best)
			p.training_trade=c.people[best].job
			p.last_mentor=best
			log_event(c,"%s joined %s to learn the %s trade." % [p.name,c.people[best].name,JOBS[p.training_trade].to_lower()])
	c.trainees=assigned

static func choose(c: Dictionary,p: Dictionary,force: bool) -> void:
	var old: int=p.job
	if not force and c.day-p.career_day<5: return
	var best:=-1
	var highest:=-INF
	var current:=-INF
	for j in JOBS.size():
		var score:=trade_score(c,p,j)
		if j==old: current=score
		if score>highest:
			highest=score
			best=j
	if best!=old and (force or highest-current>.30):
		if old>=0: c.jobs[old]-=1
		p.job=best
		c.jobs[best]+=1
		p.career_day=c.day
		p.decision="Chose %s work: %d %s in stock against a target of %d." % [JOBS[best].to_lower(),c.stock[best],GOODS[best],ceili(target(c,best))]
		if shifts(p,best)>=TRAINING_SHIFTS: p.decision+=" Completed apprenticeship in this trade."
		if old>=0 or not force: log_event(c,p.name+" · "+p.decision)

static func work(c: Dictionary) -> void:
	var active: Array=c.living
	# Rotate first access to market orders and raw materials.
	for i in active.size():
		var p: Dictionary=c.people[active[(i+c.day*7)%active.size()]]
		var j: int=p.job
		p.last_pay=0
		if j<0: continue
		var daily_limit: int=YIELD[j]+(1 if shifts(p,j)>=TRAINING_SHIFTS else 0)
		var qty:=mini(daily_limit,maxi(0,ceili(target(c,j)*1.5)-int(c.stock[j])))
		qty=mini(qty,floori(float(c.market)/PRICE[j]))
		if j==1: qty=mini(qty,int(c.stock[0])*2)
		if j==4: qty=mini(qty,int(c.stock[2])*2)
		if qty<=0: continue
		if j==1: c.stock[0]-=ceili(qty*.5)
		if j==4: c.stock[2]-=ceili(qty*.5)
		c.stock[j]+=qty
		p.last_pay=qty*PRICE[j]
		p.cash+=p.last_pay
		c.market-=p.last_pay

	for id in c.trainees:
		var master: Dictionary=c.people[c.trainees[id]]
		if master.last_pay<=0:continue
		var teen: Dictionary=c.people[id]
		var j: int=master.job
		if not teen.has("lessons"):teen.lessons={}
		teen.lessons[j]=shifts(teen,j)+1
		master.last_pay-=1
		master.cash-=1
		teen.last_pay=1
		teen.cash+=1
		if shifts(teen,j)==TRAINING_SHIFTS:
			log_event(c,"%s completed three workshop shifts with %s in the %s trade." % [teen.name,master.name,JOBS[j].to_lower()])

static func market_close(s: Dictionary) -> void:
	var c: Dictionary=s.city
	c.ward.missed=0
	c.ward.served=0
	for id in c.living:
		var person: Dictionary=c.people[id]
		var payer:=person
		if person.job<0:
			var owner: int=c.lots[person.home].owner
			if owner>=0: payer=c.people[owner]
			for parent in person.parents:
				var guardian: Dictionary=c.people[parent]
				if guardian.alive and guardian.home==person.home and guardian.cash>payer.cash: payer=guardian
		for j in [1,4,5]:
			if j!=1 and (c.day+id)%(5 if j==4 else 4)!=0: continue
			# Bread and tools carry the cost of the grain and timber bought by the exchange.
			var retail: int=PRICE[j]+(1 if j in [1,4] else 0)
			if payer.cash>=retail and c.stock[j]>0:
				payer.cash-=retail
				c.market+=retail
				c.stock[j]-=1
			elif j==1:
				if c.ward.open and c.stock[0]>=1:
					c.stock[0]-=1
					c.ward.served+=1
					c.ward.total_served+=1
				else:
					c.ward.missed+=1
	c.ward.last_market=c.day
	c.exports=0
	for j in JOBS.size():
		var lots:=mini(4+c.rank*3,maxi(0,int(c.stock[j])-ceili(target(c,j)*.62)))
		c.stock[j]-=lots
		c.exports+=lots*(PRICE[j]+1)
	c.market+=c.exports
	c.imported=mini(6,mini(maxi(0,int(s.reserve)-20),mini(c.market,maxi(0,ceili(target(c,0))-int(c.stock[0])))))
	s.reserve-=c.imported
	s.purse+=c.imported
	c.stock[0]+=c.imported
	c.market-=c.imported

static func inheritance(s: Dictionary,p: Dictionary) -> void:
	var c: Dictionary=s.city
	p.alive=false
	p.died=c.day
	c.living.erase(p.id)
	c.deaths+=1
	if p.job>=0: c.jobs[p.job]-=1
	var heir:=-1
	for id in p.children:
		if c.people[id].alive:
			heir=id
			break
	if heir<0 and p.spouse>=0 and c.people[p.spouse].alive: heir=p.spouse
	if heir<0:
		for id in p.parents:
			if c.people[id].alive: heir=id; break
	if heir<0:
		for parent in p.parents:
			for sibling in c.people[parent].children:
				if c.people[sibling].alive: heir=sibling; break
			if heir>=0: break
	for lot in c.lots:
		if lot.owner==p.id: lot.owner=heir
	if heir>=0:
		c.people[heir].cash+=p.cash
		p.cash=0
	log_event(c,p.name+" died. "+("Their estate passed to "+c.people[heir].name+"." if heir>=0 else "Unclaimed property is available for purchase."))

static func has_deed(c: Dictionary,id: int) -> bool:
	for lot in c.lots:
		if lot.owner==id:return true
	return false

static func sale_plot(c: Dictionary,p: Dictionary,occupied: Dictionary,grant: int) -> int:
	if not p.alive or p.job<0 or has_deed(c,p.id): return -1
	if p.spouse>=0 and has_deed(c,p.spouse): return -1
	var best:=-1
	var distance:=INF
	for i in LOTS:
		var lot: Dictionary=c.lots[i]
		if lot.owner>=0:
			if not lot.built or c.people[lot.owner].home==i: continue
		if lot.built and occupied.has(i): continue
		var cost:=PLOT_FEE+TAX+(10 if lot.built else 0)
		if p.cash+grant<cost+4:continue
		if not lot.built and (c.stock[2]<3 or c.stock[3]<2):continue
		var score:=plot(i).distance_to(plot(p.home))*.55+plot(i).distance_to(shop(p.job))*.45
		if score<distance: best=i; distance=score
	return best

static func buy(s: Dictionary,p: Dictionary,occupied: Dictionary,grant:=0) -> bool:
	var c: Dictionary=s.city
	var best:=sale_plot(c,p,occupied,grant)
	if best<0 or s.treasury<grant:return false
	var lot: Dictionary=c.lots[best]
	var price:=PLOT_FEE+(10 if lot.built else 0)
	s.treasury-=grant
	p.cash-=price+TAX-grant
	if lot.owner>=0: c.people[lot.owner].cash+=price
	else: c.market+=price
	s.treasury+=TAX
	if not lot.built:
		c.stock[2]-=3
		c.stock[3]-=2
		c.built+=1
	lot.built=true
	lot.owner=p.id
	occupied[best]=true
	p.home=best
	if p.spouse>=0 and c.people[p.spouse].alive: c.people[p.spouse].home=best
	for id in p.children:
		if c.people[id].alive and age(c,c.people[id])<18: c.people[id].home=best
	log_event(c,"%s bought plot %d near work and family. Land payment %dc; crown tax %dc." % [p.name,best+1,price,TAX])
	return true

static func kin(c: Dictionary,p: Dictionary) -> Array:
	var ids: Array=[p.id]
	for parent in p.parents:
		ids.append(parent)
		ids.append_array(c.people[parent].parents)
	return ids

static func families(c: Dictionary) -> void:
	var singles: Array=[]
	for id in c.living:
		var p: Dictionary=c.people[id]
		if age(c,p)<18 or age(c,p)>48 or p.spouse>=0: continue
		if has_deed(c,id): singles.push_front(id)
		else: singles.append(id)
	while singles.size()>1:
		var id: int=singles.pop_front()
		var p: Dictionary=c.people[id]
		var ancestry:=kin(c,p)
		for other in singles:
			var q: Dictionary=c.people[other]
			if absi(age(c,q)-age(c,p))>13:continue
			if kin(c,q).any(func(k): return k in ancestry):continue
			p.spouse=other
			q.spouse=id
			if has_deed(c,other): p.home=q.home
			else: q.home=p.home
			singles.erase(other)
			log_event(c,p.name+" and "+q.name+" formed a household.")
			break
	for id in c.living.duplicate():
		var p: Dictionary=c.people[id]
		if p.spouse<0 or id>p.spouse: continue
		var q: Dictionary=c.people[p.spouse]
		if not q.alive:continue
		if c.living.filter(func(k):return c.people[k].home==p.home).size()>=capacity(c,p.home):continue
		if mini(age(c,p),age(c,q))<19 or maxi(age(c,p),age(c,q))>49:continue
		if p.children.size()>=3 or c.day-p.last_birth<8 or (id+c.day)%7!=0:continue
		if p.cash+q.cash<12 or c.stock[1]<4:continue
		var baby:=add(c,p.surname,0,p.home,[id,q.id])
		p.last_birth=c.day
		q.last_birth=c.day
		log_event(c,"%s was born to %s and %s." % [baby.name,p.name,q.name])
		c.births+=1

static func dawn(s: Dictionary) -> void:
	var c: Dictionary=s.city
	c.day=s.day
	for id in c.living.duplicate():
		var p: Dictionary=c.people[id]
		if age(c,p)>=p.life: inheritance(s,p)
	for id in c.living:
		var p: Dictionary=c.people[id]
		if age(c,p)>=18: choose(c,p,false)
	place_apprentices(c)
	families(c)
	ward_dawn(c)
	if not c.ward.open and c.ward.pledged==OVEN_COST: commission_oven(s)
	var occupied: Dictionary={}
	for id in c.living: occupied[c.people[id].home]=true
	for id in c.living: buy(s,c.people[id],occupied)
	var buildings:=0
	for lot in c.lots:
		if lot.built: buildings+=1
	var rank:=3 if buildings>=52 else (2 if buildings>=36 else (1 if buildings>=26 else 0))
	if rank>c.rank:
		c.rank=rank
		log_event(c,"Eastbank is now a "+title(c).to_lower()+". Visiting merchants take larger orders.")

const OVEN_COST := 96
const LAND_GRANT := 18

static func ensure_ward(c: Dictionary) -> void:
	if not c.has("ward"):
		c.ward={"pledged":0,"open":false,"missed":0,"served":0,"total_served":0,"last_market":-1,"last_grant":-7,"annexes":{}}

static func capacity(c: Dictionary,home: int) -> int:
	return Homes.ROOM[Homes.stage(c,home)]

static func occupancy(c: Dictionary) -> Dictionary:
	var counts: Dictionary={}
	for id in c.living:
		var home: int=c.people[id].home
		counts[home]=counts.get(home,0)+1
	return counts

static func commission_oven(s: Dictionary) -> bool:
	var c: Dictionary=s.city
	var balance: int=OVEN_COST-c.ward.pledged
	if c.ward.open or s.treasury<balance or c.stock[2]<6 or c.stock[3]<4:return false
	s.treasury-=balance
	c.market+=OVEN_COST
	c.stock[2]-=6
	c.stock[3]-=4
	c.ward.open=true
	log_event(c,"The common bakehouse opened beside the workshops. Neighbours raised %dc and the crown paid %dc." % [c.ward.pledged,balance])
	return true

static func ward_dawn(c: Dictionary) -> void:
	var counts:=occupancy(c)
	for home in counts:
		var stage:=Homes.stage(c,home)
		if stage>=Homes.COST.size() or counts[home]<Homes.CROWD[stage]:continue
		var lot: Dictionary=c.lots[home]
		if c.day-lot.get("renovated",c.ward.annexes.get(home,-7))<7:continue
		var owner: int=lot.owner
		if owner<0 or c.people[owner].home!=home:continue
		var p: Dictionary=c.people[owner]
		var price: int=Homes.COST[stage]
		if p.cash<price+54 or c.stock[2]<Homes.TIMBER[stage] or c.stock[3]<Homes.MASONRY[stage]:continue
		p.cash-=price
		c.market+=price
		c.stock[2]-=Homes.TIMBER[stage]
		c.stock[3]-=Homes.MASONRY[stage]
		lot.stage=stage+1
		lot.renovated=c.day
		if stage==0:c.ward.annexes[home]=c.day
		log_event(c,"%s paid %dc to enlarge home %d · %s." % [p.name,price,home+1,Homes.LEVELS[stage+1]])
	if c.ward.open or c.ward.last_market<0 or c.ward.missed==0:return
	for id in c.living:
		var p: Dictionary=c.people[id]
		if p.cash<48 or p.job<0 or (id+c.day)%4!=0:continue
		var gift:=mini(2,OVEN_COST-int(c.ward.pledged))
		p.cash-=gift
		c.ward.pledged+=gift
		if c.ward.pledged==OVEN_COST:break

static func applicant(c: Dictionary) -> int:
	if c.day-c.ward.last_grant<7:return -1
	var counts:=occupancy(c)
	var best:=-1
	var crowd:=0
	for id in c.living:
		var p: Dictionary=c.people[id]
		if p.parents.is_empty() or p.cash<20 or p.cash>=48:continue
		if counts[p.home]<=crowd or sale_plot(c,p,counts,LAND_GRANT)<0:continue
		if sale_plot(c,p,counts,0)>=0:continue
		best=id
		crowd=counts[p.home]
	return best

static func grant_land(s: Dictionary,id: int) -> bool:
	var c: Dictionary=s.city
	if id<0 or id!=applicant(c):return false
	var p: Dictionary=c.people[id]
	if not buy(s,p,occupancy(c),LAND_GRANT):return false
	c.ward.last_grant=c.day
	log_event(c,"%s received an 18c crown grant toward home %d." % [p.name,p.home+1])
	return true
