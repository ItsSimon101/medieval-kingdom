extends "res://craft.gd"

func create(i: int) -> ArrayMesh:
	var coat: String = ["#577286","#9a5047","#536f55"][i]
	var skin: String = ["#c59167","#c69576","#b17e60"][i]
	var body := Vector3.ZERO
	turned(body,[Vector2(.23,.36),Vector2(.26,.46),Vector2(.17,.65),Vector2(.24,.81),Vector2(.21,.91),Vector2(.12,.95)],9,coat,.72)
	turned(body,[Vector2(.19,.62),Vector2(.19,.68)],9,"#694d37",.8)
	for side in [-1,1]:
		var shoulder := Vector3(side*.2,.87,0)
		var elbow := Vector3(side*.31,.68,.035)
		var hand := Vector3(side*.29,.61,.15)
		beam(shoulder,elbow,.15,.15,coat)
		beam(elbow,hand,.105,.10,skin)
		turned(hand,[Vector2(.046,-.06),Vector2(.074,0),Vector2(.05,.06)],7,skin)
	turned(Vector3(0,.92,0),[Vector2(.10,0),Vector2(.14,.06),Vector2(.181,.15),Vector2(.169,.28),Vector2(.115,.34)],9,skin,.93)
	block(0,1.08,.157,.067,.083,.061,skin)
	for side in [-1,1]: block(side*.076,1.12,.146,.032,.019,.018,"#483b34")
	match i:
		0:
			turned(Vector3(0,1.19,0),[Vector2(.29,0),Vector2(.30,.03),Vector2(.15,.06),Vector2(.12,.19),Vector2(.07,.21)],12,"#c6a567",.95,.04)
			turned(Vector3(0,.94,.06),[Vector2(.07,0),Vector2(.13,.05),Vector2(.14,.12)],8,"#805e47",.74)
		1:
			turned(Vector3(0,1.19,-.02),[Vector2(.17,-.05),Vector2(.19,.035),Vector2(.13,.12),Vector2(.04,.14)],10,"#e7d5ac")
			tint("#e9d1a1")
			quad(Vector3(-.14,.77,.15),Vector3(-.17,.40,.2),Vector3(.17,.40,.2),Vector3(.14,.77,.15))
		2:
			turned(Vector3(0,1.16,-.03),[Vector2(.16,0),Vector2(.19,.10),Vector2(.13,.17),Vector2(.05,.20)],8,"#7f5240")
			turned(Vector3(0,1.04,-.17),[Vector2(.075,-.12),Vector2(.12,0),Vector2(.06,.1)],8,"#78503d")
			beam(Vector3(-.16,.85,.13),Vector3(.16,.61,.14),.073,.04,"#b39563")
	return mesh()
