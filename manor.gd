extends RefCounted

const HOUSES := ["Alder", "Reed", "Moss", "Vale"]
const PURSES := ["purse", "reed", "moss"]
const SEASONS := ["Late summer", "Autumn", "Winter", "Spring"]
const ORCHARD := Vector3(-11.15,0,-1.45)
const HIVES := Vector3(.1,0,-5.8)
const ESTATES := ["Old orchard", "Vale apiary"]
const PEOPLE := {
	"hugh": ["Hugh Alder", "Father of Oren · orchard keeper"],
	"oren": ["Oren Alder", "Son of Hugh · married to Mara · farmer"],
	"mara": ["Mara Alder", "Married to Oren · manages the farmhouse"],
	"edith": ["Edith Reed", "Mother of Finn · market keeper"],
	"finn": ["Finn Reed", "Son of Edith · market apprentice"],
	"ada": ["Ada Moss", "Older sister of Wren · woodcutter"],
	"wren": ["Wren Moss", "Younger sibling of Ada · carpenter"],
	"lysa": ["Lysa Vale", "Widowed · no surviving relatives · beekeeper"]
}
const ACCOUNTS := {"hugh":"hugh_cash","lysa":"vale_cash","oren":"purse","edith":"reed","ada":"moss"}
const HEADS := ["oren","edith","ada"]
const FAMILY := [["hugh","oren","mara"],["edith","finn"],["ada","wren"],["lysa"]]
# Each pair gives players a concrete allocation decision. Keys in the cost column
# refer to existing village accounts, so one coin cannot fund two rulings.
const CASES := [
	["Edith’s market charter","Edith can bring outside buyers to a weekly market. Someone has to pay for the stalls.",
	["Fund the charter","treasury",24,4,"fair"],["Let Edith finance it","reed",12,1,"private_fair"]],
	["Tools for Wren","Wren can fit another load onto the timber cart if the village buys a better axle.",
	["Commission the axle","treasury",18,3,"axle"],["Keep the old cart","",0,-1,"old_cart"]],
	["The bread petition","Mara asks to set aside grain for neighbours before the cold months.",
	["Open the granary","grain",45,7,"bread"],["Issue food money","treasury",16,4,"food_money"]],
	["An orchard press","Oren could turn part of the apple crop into cider. The family asks for help with the equipment.",
	["Buy the press","treasury",30,3,"press"],["Ask the Alders to invest","purse",24,0,"family_press"]],
	["Winter fuel","Ada offers firewood for cold households. The crown can buy it or ask the woodcutters to cover part of the cost.",
	["Pay the woodcutters","treasury",20,5,"fuel"],["Share the cost","treasury",8,-2,"fuel_share"]],
	["Shelter for the hives","Wind cuts through the apiary. Wren offers to repair its winter shelter.",
	["Hire Wren","treasury",18,4,"shelter"],["Leave the hives dormant","",0,-2,"dormant"]],
	["A common supper","Edith offers to host a supper in the square. A full table would use some of the crown’s winter stores.",
	["Lay a full table","grain",60,8,"supper"],["Hold a smaller supper","grain",15,2,"small_supper"]]
]
const EFFECTS := {
	"fair":"Pennants mark the market. Each seventh day earns the Reeds 14c and the treasury 6c.",
	"private_fair":"Edith owns the fair. Each seventh day earns the Reeds 20c.",
	"axle":"Ada carries two extra timber per day.", "old_cart":"Timber deliveries continue at their current capacity.",
	"bread":"Mara distributes 45 grain. The village remembers the relief.",
	"food_money":"The three working households share 16c for provisions.",
	"press":"The crown-owned press adds 2c per apple sold.", "family_press":"The family press adds 2c per apple sold.",
	"fuel":"The Moss family receives 20c for firewood.", "fuel_share":"The Moss family receives 8c and supplies the balance in labour.",
	"shelter":"Wren earns 18c. The apiary can supply two jars on winter days.", "dormant":"The apiary closes for winter.",
	"supper":"A village supper fills the market square.","small_supper":"The neighbours share a modest supper."
}

static func ensure(s: Dictionary) -> void:
	if s.has("manor"): return
	s.manor = {"founded":s.day,"owners":["hugh","lysa"],"dead":[],"hugh_cash":0,"vale_cash":0,"estate_cash":0,
		"approval":50,"case":0,"flags":[],"apples":0,"honey":0,"entries":[],"last_income":["Awaiting the first crop.","Awaiting the first harvest."]}
	record(s,"The manor roll opens. Hugh holds the orchard and Lysa holds the apiary.")

static func age(s: Dictionary) -> int: return s.day-s.manor.founded
static func season(s: Dictionary) -> int: return floori(age(s)/7.0)%4
static func date(s: Dictionary) -> String:
	return "%s · year %d · day %d" % [SEASONS[season(s)],1+floori(age(s)/28.0),1+age(s)%7]

static func record(s: Dictionary,words: String) -> void:
	var line := "Day %d   %s" % [s.day+1,words]
	s.manor.entries.append(line)

static func has(s: Dictionary,flag: String) -> bool: return flag in s.manor.flags

static func credit(s: Dictionary,person: String,amount: int) -> void:
	var account: String = ACCOUNTS[person]
	if s.has(account): s[account] += amount
	else: s.manor[account] += amount

static func owner(s: Dictionary,index: int) -> String:
	var id: String = s.manor.owners[index]
	return "Awaiting a buyer" if id=="" else str(PEOPLE[id][0])

static func dawn(s: Dictionary) -> void:
	var n := age(s)
	if n%7==0:
		record(s,"%s begins." % SEASONS[season(s)])
	if n==7:
		s.manor.dead.append("hugh")
		s.manor.owners[0]="oren"
		s.purse+=s.manor.hugh_cash
		record(s,"Hugh Alder died. Oren inherited the orchard and %dc in savings." % s.manor.hugh_cash)
		s.manor.hugh_cash=0
	if n==14:
		s.manor.dead.append("lysa")
		s.manor.owners[1]=""
		s.manor.estate_cash+=s.manor.vale_cash
		s.manor.vale_cash=0
		record(s,"Lysa Vale died without an heir. The apiary is offered for 60c.")
	if s.manor.owners[1]=="":
		var buyer := -1
		for i in PURSES.size():
			if s[PURSES[i]]>=60 and (buyer<0 or s[PURSES[i]]>s[PURSES[buyer]]): buyer=i
		if buyer>=0:
			s[PURSES[buyer]]-=60
			s.manor.estate_cash+=54
			s.treasury+=6
			s.manor.owners[1]=HEADS[buyer]
			record(s,"%s bought the apiary for 60c. The estate received 54c and the crown received 6c tax." % owner(s,1))
	if n%7==0 and s.manor.approval>=65:
		s.grain+=12
		record(s,"Village households contributed 12 grain to the common stores in thanks for your rulings.")
	if n%7==0 and (has(s,"fair") or has(s,"private_fair")):
		var levy := 6 if has(s,"fair") else 0
		s.reed+=20-levy
		s.treasury+=levy
		record(s,"Fair day. The Reeds earned %dc and the crown collected %dc." % [20-levy,levy])

static func harvest(s: Dictionary) -> void:
	s.manor.apples=[3,6,0,1][season(s)]
	s.manor.honey=[4,2,0,3][season(s)] if s.manor.owners[1]!="" else 0
	if season(s)==2 and has(s,"shelter") and s.manor.owners[1]!="": s.manor.honey=2

static func sell(s: Dictionary) -> void:
	var apple_price := 4 if has(s,"press") or has(s,"family_press") else 2
	for i in 2:
		var qty: int = s.manor.apples if i==0 else s.manor.honey
		var amount := qty*(apple_price if i==0 else 3)
		if amount>0: credit(s,s.manor.owners[i],amount)
		s.manor.last_income[i]="Day %d · %d %s sold for %dc." % [s.day+1,qty,"apples" if i==0 else "jars",amount]
	s.manor.apples=0
	s.manor.honey=0

static func available(s: Dictionary) -> bool:
	return s.manor.case<CASES.size() and age(s)>=s.manor.case*2

static func decide(s: Dictionary,index: int,choice: int) -> bool:
	if not available(s) or s.manor.case!=index or choice not in [0,1]: return false
	var opt: Array = CASES[index][choice+2]
	if opt[1]!="":
		if s[opt[1]]<opt[2]: return false
		s[opt[1]]-=opt[2]
	var flag: String=opt[4]
	match flag:
		"food_money":
			s.purse+=6
			s.reed+=5
			s.moss+=5
		"fuel","shelter": s.moss+=opt[2]
		"fuel_share": s.moss+=8
	s.manor.flags.append(flag)
	s.manor.approval=clampi(s.manor.approval+int(opt[3]),0,100)
	s.manor.case+=1
	record(s,"%s — %s. %s" % [CASES[index][0],opt[0],EFFECTS[flag]])
	return true
