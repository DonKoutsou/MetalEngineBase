extends Resource
class_name CardStats

#@export var Icon : Texture
@export_file("*.png") var txFile : String
@export var CardName : String
@export var CardDescriptionOverride : String

## Energy consumption of card
@export var Energy : int

## Consume/Exhaust this card after use?
@export var OnUsed : OnUsePlacement = OnUsePlacement.NORMAL

##Modules applied once card is used
@export var OnUseModules : Array[CardModule]

##Modules applied once card is discarded
@export var OnDiscardModules : Array[CardModule]

##Modules applied once turn is finished with card left in hand
@export var OnLeftOnHandModule : CardModule

##Passive abilities
@export var Passive : Card_Passive

@export var Type : CardType

##Makes the card spawn on top of the deck at the start of the fight
@export var PutOnTop : bool = false

##If burned can't be used no more
@export var Burned : bool = false

##Block for dissallowing manual discard, mostly to be used on cand that have OnLoftOnHand effects
@export var CanManuallyDiscard : bool = true

##Weapon that this card needs to be able to be used
@export var WeapT : WeaponType

##Used for AI to easily determine if card can be used
@export var UseConditions : Array[CardUseCondition]
@export var ForceUseAtEnd : bool = false

##Allow card to be upgraded with its owner ship part
@export var AllowTier : bool = true

##IF card is provided from disposition
@export var IsDisposition : bool = false

@export var PlayAnimation : AnimatioType = AnimatioType.NONE

var EnergyReduction : int = 0
var Tier : int = 0

func CanBePlayedBy(user : BattleShipStats) -> bool:
	if (user.BlockedCardTypeTime > 0):
		return Type != user.BlockedCardType
	return true

#-------------------------------------------------------
func GetCost() -> int:
	return max(0, Energy - EnergyReduction)

#-------------------------------------------------------
func GetCardName(upper : bool = false) ->String:
	var n : String = CardName
	if (AllowTier):
		for g in Tier:
			n += "+"
	if (upper):
		n = n.to_upper()
	if (PutOnTop):
		n = "[color=#ffc315]SW[/color] " + n
	return n

#-------------------------------------------------------
func GetDescription() -> String:
	var RealTier = 1
	if (AllowTier):
		RealTier = Tier
		
	if (CardDescriptionOverride != ""):
		return CardDescriptionOverride
	var Desc = ""

	if (is_instance_valid(OnLeftOnHandModule)):
		Desc += "[color=#ffc315][[CT_ONLEFT]][/color] : "
		Desc += OnLeftOnHandModule.GetDesc(RealTier)
		Desc += "\n"
	
	if (OnUseModules.size() > 0):
		if (Desc.length() > 0):
			Desc += "\n"
		Desc += "[color=#ffc315][[CT_ONUSE]][/color] : "
		for index in OnUseModules.size():
			if (index > 0):
				Desc += "\n"
			Desc += OnUseModules[index].GetDesc(RealTier)
			
	if (OnDiscardModules.size() > 0):
		if (Desc.length() > 0):
			Desc += "\n"
		Desc += "[color=#ffc315][[CT_ONDISC]][/color] : "
		
		for index in OnDiscardModules.size():
			if (index > 0):
				Desc += "\n"
			Desc += OnDiscardModules[index].GetDesc(RealTier)
	
	if (Passive != null):
		Desc += Passive.GetDesc(RealTier)
	
	if (!CanManuallyDiscard):
		Desc += "\n[color=#ffc315]CAN'T DISCARD[/color]"
	
	if (OnUsed == OnUsePlacement.EXHAUST):
		Desc += "\n[color=#ffc315]EXHAUST[/color]"
	
	return Helper.Translate(Desc)

func GetTier() -> int :
	var RealTier = 1
	if (AllowTier):
		RealTier = Tier
	return RealTier

#-------------------------------------------------------
func GetBattleDescription(User : BattleShipStats) -> String:
	if (CardDescriptionOverride != ""):
		return CardDescriptionOverride
	
	var RealTier = 1
	if (AllowTier):
		RealTier = Tier
	
	var Desc = ""
	
	if (is_instance_valid(OnLeftOnHandModule)):
		Desc += "[color=#ffc315][[CT_ONLEFT]][/color] : "
		Desc += OnLeftOnHandModule.GetBattleDesc(User, RealTier)
		Desc += "\n"
	
	if (OnUseModules.size() > 0):
		if (Desc.length() > 0):
			Desc += "\n"
		Desc += "[color=#ffc315][[CT_ONUSE]][/color] : "
		for index in OnUseModules.size():
			if (index > 0):
				Desc += "\n"
			Desc += OnUseModules[index].GetBattleDesc(User, RealTier)
			
	if (OnDiscardModules.size() > 0):
		if (Desc.length() > 0):
			Desc += "\n"
		Desc += "[color=#ffc315][[CT_ONDISC]][/color] : "
		Desc += "\n"

		for index in OnDiscardModules.size():
			if (index > 0):
				Desc += "\n"
			Desc += OnDiscardModules[index].GetBattleDesc(User, RealTier)
	
	if (Passive != null):
		Desc += Passive.GetBattleDesc(User, RealTier)
	
	if (!CanManuallyDiscard):
		Desc += "\n[color=#ffc315]CAN'T DISCARD[/color]"
	
	if (OnUsed == OnUsePlacement.EXHAUST):
		Desc += "\n[color=#ffc315]EXHAUST[/color]"
	
	return Helper.Translate(Desc)

#-------------------------------------------------------
func ShouldConsume() -> bool:
	return OnUsed == OnUsePlacement.CONSUME

#-------------------------------------------------------
func ShouldExhaust() -> bool:
	return OnUsed == OnUsePlacement.EXHAUST

#-------------------------------------------------------
func IsSame(C : CardStats) -> bool:
	return C.GetCardName() == GetCardName() and C.IsDisposition == IsDisposition

func IsEnergyDependant() -> bool:
	return UseConditions.has(CardUseCondition.ENERGY_DEPENDANT)

#-------------------------------------------------------
static func FindTooltips(card : CardStats) -> PackedStringArray:
	var tips : PackedStringArray = []
	
	if (card.Burned):
		tips.append("TLTP_BURNED")
		return tips
	
	if (card.IsDisposition):
		tips.append("TLTP_DISPOSITION")
	
	if (card.Type == CardStats.CardType.POWER):
		tips.append("TLTP_POWER")
		tips.append_array(GetTooltipsForModule(card.Passive.Module))
	
	if (card.PutOnTop):
		tips.append("TLTP_SWIFT")
	
	for g in card.OnUseModules:
		tips.append_array(GetTooltipsForModule(g))
			
	if (card.OnUseModules.size() > 0):
		tips.append("TLTP_ONUSE")
	if (is_instance_valid(card.OnLeftOnHandModule)):
		tips.append("TLTP_ONLEFT")
	if (card.OnDiscardModules.size() > 0):
		tips.append("TLTP_ONDISC")
	if (card.UseConditions.has(CardStats.CardUseCondition.ENERGY_DEPENDANT)):
		tips.append("TLTP_ENDEP")
	
	if (card.OnUsed == OnUsePlacement.EXHAUST):
		tips.append("TLPT_EXHAUST")
	
	return tips

#-------------------------------------------------------
static func GetTooltipsForModule(mod : CardModule) -> PackedStringArray:
	var tips : PackedStringArray = []
	if (mod is DeffenceCardModule):
		if (mod.AOE):
			if (!mod.SelfUse):
				tips.append("TLTP_SELF_EXC")
			tips.append("TLTP_AOE")
	if (mod is FireExtinguishModule):
		tips.append("TLTP_FIRE")
	if (mod is OffensiveCardModule):
		if (mod.AOE):
			tips.append("TLTP_AOE")
			
		if (mod.OnSuccesfullAtackModules.size() > 0):
			if (mod.forEachHit):
				tips.append("TLTP_PERHIT")
			else:
				tips.append("TLTP_ONHIT")
		
		if (mod.OnUnSuccesfullAtackModules.size() > 0):
			if (mod.forEachMis):
				tips.append("TLTP_ONMISS")
			else:
				tips.append("TLTP_PERMISS")
			
	if (mod is CounterCardModule):
		if (mod.OnSuccesfullDeffenceModules.size() > 0):
			tips.append("TLTP_ONCOUNTER")
		if (mod.CounterType == OffensiveCardModule.AtackTypes.DIRECT_ATTACK):
			tips.append("TLTP_COUNTER_DIR")
		if (mod.CounterType == OffensiveCardModule.AtackTypes.HOMING_ATTACK):
			tips.append("TLTP_COUNTER_HOM")
		
	if (mod is DamageReductionCardModule):
		if (mod.CounterType == OffensiveCardModule.AtackTypes.ANY_ATACK):
			tips.append("TLTP_DMG_RDC_ANY")
	
	if (mod is TauntEnemyToSelfModule):
		tips.append("TLTP_TAUNT")
	
	return tips

#-------------------------------------------------------

func GetExtraCards() -> Array[CardStats]:
	var extras : Array[CardStats] = []
	
	for g in OnUseModules:
		if (g is CardInjectCardModule):
			extras.append(g.CardToInject)
	
	return extras

enum WeaponType{
	NONE,
	MG_100mm,
	ML,
	COIL,
	MG_180mm,
	DRONE_DOCK,
	FLAME_THROWER,
}

enum OnUsePlacement{
	NORMAL,
	CONSUME,
	EXHAUST,
}

enum CardType {
	OFFENSIVE,
	DEFFENSIVE,
	UTILITY,
	POWER,
}

enum CardUseCondition{
	NONE,
	NO_SOLO,
	ENERGY_DEPENDANT,
	HAS_DEBUFF,
	ENOUGH_HP,
	ENOUGH_DEF,
	ENOUGH_FP,
	ENOUGHT_SPEED,
	RESERVE_DEPENDANT,
	ENOUGH_TURNS_PASSED,
	ON_FIRE,
	NOT_LAST,
	TEAM_ENOUGH_FP,
	NO_DUPLICATES,
	DAMAGED_PARTS,
}
enum AnimatioType{
	NONE,
	EVASIVE,
}
