##Ship data container used durring card fights. Once cardfight is over, stats are returned to overworld and applied to ship
extends RefCounted

class_name BattleShipStats

var Name : String

var hullData : String
var ShipIcon : String
var col : int #Row in color pallete
var pallete : String
var cardFightIcons : Array[Texture]
var CaptainIcon : String

var Funds : int
var Convoy : bool

var Energy : int
var EnergyReserves : int

var deck : Deck
var Cards : Array[CardStats]

var ShipViz : Control
var WindPenalty : float = 0
#STATS
var Weight : float
var CurrentHull : float
var Hull : float
var Shield : float
var MaxShield : float

var shipParts : Array[BattleShipPartStats] = []

var FirePower : float
var FirePowerBuff : float = 1
var FirePowerDeBuff : float = 0
var FirePowerAttackBuff : float = 1
var FirePowerAttackDebuff : float = 0

var Speed : float
var PermaSpeedBuff : float = 1
var PermaSpeedDebuff : float = 0
var SpeedBuff : float = 1
var SpeedDeBuff : float = 0

var Def : float = 0
var DefBuff : float = 0
var DefDebuff : float = 0

#FIRE
var IsOnFire : bool
var TurnsOnFire : int

#TODO make sure to clear ref
var MandatoryTarget : BattleShipStats

var BlockedCardType : CardStats.CardType

var IsDestroyed : bool

var Friendly : bool

var FirePowerBuffTime : int = 0
var FirePowerDeBuffTime : int = 0
var FirePowerAttackBuffTime : int = 0
var FirePowerAttackDeBuffTime : int = 0
var SpeedBuffTime : int = 0
var SpeedDeBuffTime : int = 0
var DefBuffTime : int = 0
var DefDeBuffTime : int = 0
var MandatoryTargetTime : int = 0
var BlockedCardTypeTime : int = 0
var PlayAnimations : bool = true

signal EnergyChanged(energyAdded : int)
signal ReservesChanged(reservesAdded : int)
signal StatsBuffed
signal CardsBuffed
signal ShipDamaged(amm : float, shieldamm : float, Instigator : BattleShipStats)
signal ShieldChanged(NewShield : float)
signal ShipSetOnFire(Instigator : BattleShipStats)
signal PassivesCleansed()

#---------------------------------------------------
func OnCardsBuffed() -> void:
	CardsBuffed.emit()

#---------------------------------------------------
func SetBlockedCardType(type : CardStats.CardType, cardOrigin : CardStats, turns : int) -> void:
	BlockedCardType = type
	BlockedCardTypeTime = turns
	if (ShipViz != null):
		ShipViz.BlockAdded(cardOrigin)
		ShipViz.Refresh()

func GetStatText() -> String:
	var t : String = ""
	t += "[color=#{0}]HULL[/color]".format([ColorManager.GetColorForStat(CardModule.Stat.DEFENCE).to_html()])
	t+= "\n"
	t += "{0}/{1}".format([snappedf(GetCurrentHull(), 0.1), snappedf(GetMaxHull(), 0.1)])
	t+= "\n\n"
	t += "[color=#{0}]FIREPOWER[/color]".format([ColorManager.GetColorForStat(CardModule.Stat.FIREPOWER).to_html()])
	t+= "\n"
	t +=  "{0}".format([snappedf(GetFirePower(), 0.1)])
	
	if (FirePowerAttackBuff + FirePowerBuff > 2):
		t += " [color=#308a4d](+{0})[/color] ".format([snappedf(FirePowerBuff + FirePowerAttackBuff - 2.0, 0.1)])
	
	if (FirePowerAttackDebuff + FirePowerDeBuff > 0):
		t += " [color=#f35033]({0})[/color] ".format([snappedf(FirePowerDeBuff + FirePowerAttackDebuff, 0.1)])
	
	t+= "\n\n"
	
	t += "[color=#{0}]SPEED[/color]".format([ColorManager.GetColorForStat(CardModule.Stat.SPEED).to_html()])
	t+= "\n"
	t += "{0}".format([snappedf(GetSpeed(), 0.1)])
	
	var sp = GetSpeed(false)
	var effect = (sp * (SpeedBuff - SpeedDeBuff)) - sp
	var permaEffect = (sp * (PermaSpeedBuff - PermaSpeedDebuff)) - sp
	
	if (effect + permaEffect > 0):
		t += " [color=#308a4d](+{0})[/color] ".format([snappedf(effect + permaEffect, 0.1)])
	
	if (effect + permaEffect < 0):
		t += " [color=#f35033]({0})[/color] ".format([snappedf(effect + permaEffect, 0.1)])
	
	t+= "\n\n"
	
	t += "[color=#{0}]WEIGHT[/color]".format([ColorManager.GetColorForStat(CardModule.Stat.WEIGHT).to_html()])
	t+= "\n"
	t += "{0}".format([snappedf(GetWeight(), 0.1)])
	
	t+= "\n\n"
	
	t += "[color=#{0}]DEFENCE[/color]".format([ColorManager.GetColorForStat(CardModule.Stat.DEFENCE).to_html()])
	t+= "\n"
	t += "{0}".format([snappedf(GetDef(), 0.1)])
	
	if (DefBuff - DefDebuff > 0):
		t += " [color=#308a4d](+{0})[/color] ".format([snappedf(DefBuff + DefDebuff, 0.1)])
	
	if (DefBuff - DefDebuff < 0):
		t += " [color=#f35033]({0})[/color] ".format([snappedf(DefBuff + DefDebuff, 0.1)])
	
	
	
	return t.replace(".0", "")

#---------------------------------------------------
##MANDATORY TARGET
#---------------------------------------------------
func AddTemporaryRepairs(amm : float, turns : int) -> void:
	for g in shipParts:
		g.ApplyTempRepairs(amm, turns)
	
	if (ShipViz != null):
		ShipViz.Refresh()
	StatsBuffed.emit()

func SetMandatoryTarget(t : BattleShipStats, cardOrigin : CardStats, turns : int) -> void:
	MandatoryTarget = t
	MandatoryTargetTime = turns
	if (ShipViz != null):
		ShipViz.TauntAdded(cardOrigin)
		ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
func HasMandatoryTarget() -> bool:
	return MandatoryTarget != null
	
#---------------------------------------------------
func RemoveMandatoryTarget() -> void:
	MandatoryTarget = null
	MandatoryTargetTime = 0
	if (ShipViz != null):
		ShipViz.ClearTaunt()
		ShipViz.Refresh()

#---------------------------------------------------
func StripBuff(Stat : CardModule.Stat) -> void:
	if (Stat == CardModule.Stat.FIREPOWER):
		FirePowerBuff = 1
		FirePowerBuffTime = 0
		FirePowerAttackBuff = 1
		FirePowerAttackBuffTime = 0
	if (Stat == CardModule.Stat.SPEED):
		SpeedBuff = 1
		SpeedBuffTime = 0
	if (Stat == CardModule.Stat.DEFENCE):
		DefBuff = 0
		DefBuffTime = 0
	ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
func CleanseDebuffs() -> void:
	FirePowerDeBuff = 0
	SpeedDeBuff = 0
	DefDebuff = 0
	RemoveMandatoryTarget()
	ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
func CleansePassives() -> void:
	PassivesCleansed.emit()

#---------------------------------------------------
func BuffFirePower(Amm : float, Turns : int = 2) -> void:
	#buffs are usually 1.2 or 1.3 so we keep the 0.2 and add it
	FirePowerBuff += Amm - 1
	FirePowerBuffTime = Turns
	ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
func BuffNextAttack(Amm : float, AttackAmm : int = 1) -> void:
	FirePowerAttackBuff += Amm - 1
	FirePowerAttackBuffTime = AttackAmm
	ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
func DeBuffFirePower(Amm : float, Turns : int = 2) -> void:
	#buffs are usually 1.2 or 1.3 so we keep the 0.2 and add it
	FirePowerDeBuff += Amm - 1
	FirePowerDeBuffTime = Turns
	ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
func BuffSpeed(Amm : float, Turns : int = 2) -> void:
	SpeedBuff += Amm - 1
	SpeedBuffTime = Turns
	ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
func DeBuffSpeed(Amm : float, Turns : int = 2) -> void:
	#buffs are usually 1.2 or 1.3 so we keep the 0.2 and add it
	SpeedDeBuff += Amm
	SpeedDeBuffTime = Turns
	ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
func PermaBuffSpeed(Amm : float) -> void:
	PermaSpeedBuff += Amm - 1
	if (ShipViz != null):
		ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
func PermaDeBuffSpeed(Amm : float) -> void:
	PermaSpeedDebuff += Amm
	if (ShipViz != null):
		ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
func BuffDefence(Amm : float, Turns : int = 2) -> void:
	#buffs are usually 1.2 or 1.3 so we keep the 0.2 and add it
	DefBuff += Amm
	DefBuffTime = Turns
	ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
func DeBuffDefence(Amm : float, Turns : int = 2) -> void:
	#buffs are usually 1.2 or 1.3 so we keep the 0.2 and add it
	DefDebuff += Amm
	DefDeBuffTime = Turns
	ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
func CauseFire(Instigator : BattleShipStats) -> void:
	if (IsOnFire):
		TurnsOnFire += 1
	else:
		ShipSetOnFire.emit(Instigator)
		IsOnFire = true
		TurnsOnFire = 0
	ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
func CombustFire() -> void:
	IsOnFire = false
	TurnsOnFire = 0
	ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
##A ship becomes severly brunt after 3 turns causing extra damage
func IsSeverelyBurnt() -> bool:
	return TurnsOnFire > 3

#---------------------------------------------------
func GetFireDamage() -> float:
	var Dmg = 0
	if (IsOnFire):
		Dmg += 10
		if (IsSeverelyBurnt()):
			Dmg += 20
	return Dmg

#---------------------------------------------------
func SetEnergy(newEnergy : int) -> void:
	var dif = newEnergy - Energy
	Energy = newEnergy
	EnergyChanged.emit(self, dif)

#---------------------------------------------------
func SetReserves(newReserves : int) -> void:
	var dif = newReserves - EnergyReserves
	EnergyReserves = min(10, newReserves)
	ReservesChanged.emit(self, dif)

#---------------------------------------------------
##Damage function for ship. Handles fire causing, shield damage absorbtion
func DamageShip(Amm : float, direct : bool, ShouldCauseFire : bool = false, SkipShield : bool = false, Instigator : BattleShipStats = null) -> void:
	var Dmg = Amm
	var shieldDmg : float
	if (!SkipShield):
		if Shield > 0:
			var origshield = Shield
			Shield = max(0,origshield - Amm)
			ShieldChanged.emit(Shield)
			Dmg -= origshield - Shield
			shieldDmg = origshield - Shield
	#only do fire roll when shield didt absorb all the damage
	if (Dmg > 0 and Helper.TrySetFire()):
		CauseFire(Instigator)
	
	Dmg -= min(1, Amm * GetDef())
	
	var shipPartWeights : PackedFloat32Array = []
	var parts : Array[BattleShipPartStats] = shipParts.duplicate()
	for g in parts:
		shipPartWeights.append(g.GetPartCondition()) #Use condition as weight, to apply damage to the most healthy ship parts more frequently
	
	var currentHull = CurrentHull
	shipPartWeights.append(currentHull * 2) #Hull should have bigger chance to be hit
	
	var remainingDamage : float = Dmg
	
	while (remainingDamage > 0 and parts.size() > 1):
		var index = Rand.InstanceRandom.RandWeighted(shipPartWeights)
		if (index >= parts.size()):
			var damageAmm = min(min(Rand.InstanceRandom.RandFRange(5 ,20), remainingDamage), currentHull) #Damage between 5 and 20
			currentHull -= damageAmm
			shipPartWeights[index] = currentHull * 2 #Hull should have bigger chance to be hit
			CurrentHull -= damageAmm
			remainingDamage -= damageAmm
		else:
			var shipPartToDamage = parts[index]
			var damageAmm = min(min(Rand.InstanceRandom.RandFRange(5 ,20), remainingDamage), shipPartToDamage.GetPartCondition()) #Damage between 5 and 20
			#var damageAmm = min(min(Rand.InstanceRandom.RandFRange(5 ,20), remainingDamage), shipPartToDamage.GetPartCondition() + shipPartToDamage.TempRepairs)
			if (damageAmm == 0):
				parts.remove_at(index)
			else:
				if (shipPartToDamage.Damage(damageAmm)):
					parts.remove_at(index)
					#Cpt.GetCharacterInventory().RemoveItem(shipPartToDamage)
				else:
					shipPartWeights[index] -= damageAmm
				remainingDamage -= damageAmm
	
	if (remainingDamage > 0):
		CurrentHull -= remainingDamage
	
	if (ShouldCauseFire):
		CauseFire(Instigator)
		
	ShipDamaged.emit(Dmg, shieldDmg, Instigator, direct)
	ShipViz.Refresh()
	StatsBuffed.emit()

#---------------------------------------------------
func ShieldShip(Amm : float) -> void:
	Shield = min(Shield + Amm, MaxShield + GetShipPartStat(STAT_CONST.STATS.MAX_SHIELD))
	ShipViz.Refresh()
	StatsBuffed.emit()
	ShieldChanged.emit(Shield)

#---------------------------------------------------
##Called once on each ship after a turn has passed. Progressing buff/debuff durations and removing expired ones.
func UpdateBuffs() -> Array[String]:
	var ExpiredBuffs : Array[String]
	FirePowerBuffTime = max(0, FirePowerBuffTime - 1)
	FirePowerDeBuffTime = max(0, FirePowerDeBuffTime - 1)
	SpeedBuffTime = max(0, SpeedBuffTime - 1)
	SpeedDeBuffTime = max(0, SpeedDeBuffTime - 1)
	DefBuffTime = max(0, DefBuffTime - 1)
	DefDeBuffTime = max(0, DefDeBuffTime - 1)
	MandatoryTargetTime = max(0, MandatoryTargetTime - 1)
	
	
	if (FirePowerBuffTime == 0 and FirePowerBuff > 1):
		FirePowerBuff = 1
		ExpiredBuffs.append("FirePower")
	if (SpeedBuffTime == 0 and SpeedBuff > 1):
		SpeedBuff = 1
		ExpiredBuffs.append("Speed")
	if (DefBuffTime == 0 and DefBuff > 0):
		DefBuff = 0
		ExpiredBuffs.append("Def")
	if (FirePowerDeBuffTime == 0 and FirePowerDeBuff > 0):
		FirePowerDeBuff = 0
		ExpiredBuffs.append("DeFirePower")
	if (SpeedDeBuffTime == 0 and SpeedDeBuff > 0):
		SpeedDeBuff = 0
		ExpiredBuffs.append("DeSpeed")
	if (DefDeBuffTime == 0 and DefDebuff > 0):
		DefDebuff = 0
		ExpiredBuffs.append("DeDef")
	if (MandatoryTargetTime == 0 and MandatoryTarget):
		RemoveMandatoryTarget()
		ExpiredBuffs.append("Taunt")
	
	if (BlockedCardTypeTime == 1):
		ExpiredBuffs.append("Blocked {0}".format(CardStats.CardType.keys()[BlockedCardType]))
		ShipViz.ClearBlock()
	
	var partRepairExpired : bool = false
	for g in shipParts:
		partRepairExpired = g.TurnPassed()
	
	if(partRepairExpired):
		ExpiredBuffs.append("Temporary Repairs lost")
	
	BlockedCardTypeTime = max(0, BlockedCardTypeTime - 1)
	
	ShipViz.Refresh()
	StatsBuffed.emit()
	return ExpiredBuffs

#---------------------------------------------------
##Called after an attack has happened to progress buffs/debuffs tied to a specific attack ammount
func UpdateAttackBuffs() -> Array[String]:
	var ExpiredBuffs : Array[String]
	FirePowerAttackBuffTime = max(0, FirePowerAttackBuffTime - 1)
	FirePowerAttackDeBuffTime = max(0, FirePowerAttackDeBuffTime - 1)
	if (FirePowerAttackBuffTime == 0 and FirePowerAttackBuff > 1):
		FirePowerAttackBuff = 1
		ExpiredBuffs.append("FirePower")
	if (FirePowerAttackDeBuffTime == 0 and FirePowerAttackDebuff > 1):
		FirePowerAttackDebuff = 1
		ExpiredBuffs.append("DeFirePower")
	ShipViz.Refresh()
	StatsBuffed.emit()
	return ExpiredBuffs

#---------------------------------------------------
func GetStat(stat : CardModule.Stat) -> float:
	var statValue : float = 0
	match (stat):
		CardModule.Stat.FIREPOWER:
			statValue = GetFirePower()
		CardModule.Stat.SPEED:
			statValue = GetSpeed()
		CardModule.Stat.DEFENCE:
			statValue = GetDef()
		CardModule.Stat.WEIGHT:
			statValue = GetWeight()
	return statValue

func GetRemainingHullNormalised() -> float:
	var h = Hull + GetShipPartStat(STAT_CONST.STATS.HULL)
	return h / CurrentHull

#---------------------------------------------------
func GetFirePower() -> float:
	var fP = FirePower + GetShipPartStat(STAT_CONST.STATS.FIREPOWER)
	return fP * (FirePowerBuff - FirePowerDeBuff) * (FirePowerAttackBuff - FirePowerAttackDebuff)

func GetMaxShield() -> float:
	return MaxShield + GetShipPartStat(STAT_CONST.STATS.MAX_SHIELD)

func GetShipPartStat(stat : STAT_CONST.STATS) -> float:
	var statValue = 0
	for g in shipParts:
		statValue += g.GetPartCurrentValue(stat)
		
	return statValue

func GetShipPartMaxStat(stat : STAT_CONST.STATS) -> float:
	var statValue = 0
	for g in shipParts:
		statValue += g.GetPartMaxValue(stat)

	return statValue

func HasDamagedParts() -> bool:
	for g in shipParts:
		if (g.GetPartConditionNormalised() < 0.8):
			return true
	
	return false

#---------------------------------------------------
func GetSpeed(includeBuffs : bool = true) -> float:
	#(Cpt.GetStatCurrentValue(STAT_CONST.STATS.THRUST) * 1000) / Cpt.GetStatFinalValue(STAT_CONST.STATS.WEIGHT)
	var thrust = GetShipPartStat(STAT_CONST.STATS.THRUST)
	var weight = GetWeight()
	var sp = Speed + ((thrust * 1000) / weight)
	if (includeBuffs):
		return sp * (SpeedBuff - SpeedDeBuff) * (PermaSpeedBuff - PermaSpeedDebuff)
	return sp

func GetCurrentHull() -> float:
	return CurrentHull + GetShipPartStat(STAT_CONST.STATS.HULL)

func GetMaxHull() -> float:
	return Hull + GetShipPartMaxStat(STAT_CONST.STATS.HULL)

#---------------------------------------------------
func GetDef() -> float:
	return Def + (DefBuff - DefDebuff)

#---------------------------------------------------
func GetWeight() -> float:
	return Weight + GetShipPartStat(STAT_CONST.STATS.WEIGHT)

#---------------------------------------------------
func HasDebuff() -> bool:
	return DefDebuff > 0 or SpeedDeBuff > 0 or FirePowerDeBuff > 0

#---------------------------------------------------
func GetCopy() -> BattleShipStats:
	var newStats = BattleShipStats.new()
	newStats.Name = Name
	newStats.ShipIcon = ShipIcon
	newStats.col = col
	newStats.pallete = pallete
	newStats.cardFightIcons.append_array(cardFightIcons)
	newStats.CaptainIcon = CaptainIcon

	newStats.Funds = Funds
	newStats.Convoy = Convoy
	newStats.Cards = Cards.duplicate()

	#STATS
	newStats.Weight = Weight
	newStats.CurrentHull = CurrentHull
	newStats.Hull = Hull
	newStats.MaxShield = MaxShield
	for g : BattleShipPartStats in shipParts:
		newStats.shipParts.append(g.GetCopy())
	newStats.Friendly = Friendly
	return newStats
