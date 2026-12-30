extends Node

class_name  Clock

@export var StartingDay : int = 10
@export var StartingMonth : int = 4
@export var StartingYear : int = 6129
@export var StartingHour : int = 6
@export var StartingMin : float = 0

static var CurrentDay : int = 10
static var CurrentMonth : int = 4
static var CurrentYear : int = 6129
static var currentHour : int = 6
static var currentMin : float = 0

static var Instance : Clock

#----------------------------------------------------
static func GetInstance() -> Clock:
	return Instance

#----------------------------------------------------
func _ready() -> void:
	CurrentDay = StartingDay
	CurrentMonth = StartingMonth
	CurrentYear = StartingYear
	currentHour = StartingHour
	currentMin = StartingMin
	
	Instance = self

#----------------------------------------------------
func Update(delta: float) -> void:
	currentMin += (delta * 10)
	if (currentMin >= 60):
		currentHour += 1
		if (currentHour >= 24):
			currentHour = 0
			CurrentDay += 1
			
			if (CurrentDay > GetDaysInMonth(CurrentMonth)):
				CurrentDay = 1
				CurrentMonth += 1
				if (CurrentMonth > 12):
					CurrentMonth = 1
					CurrentYear += 1
		currentMin = 0
		
	#var rot = (360.0/60.0)*currentMin
	#$Min.rotation = deg_to_rad(rot)
	#var Hrot = (360.0/12.0)* currentHour
	#$Hour.rotation = deg_to_rad(Hrot + (rot / 12))
	#$Label2.text = CheckNumber(var_to_str(CurrentDay)) + " / " + CheckNumber(var_to_str(CurrentMonth)) + " / " + var_to_str(CurrentYear)

#----------------------------------------------------
static func MinutesToHours(mins : int, short : bool = false) -> String:
	var finalHours : int = 0
	
	while (mins >= 60):
		finalHours += 1
		mins -= 60
	
	var minString = "{0}".format([mins])
	if (mins < 9):
		minString = "0{0}".format([mins])	

	if (mins == 0):
		if (short):
			return "{0}h".format([finalHours])
		else:
			return "{0} hours".format([finalHours])
	else:
		if (short):
			return "{0}h {1}m".format([finalHours, minString])
		else:
			return "{0} hours and {1} minutes".format([finalHours, minString])

#----------------------------------------------------
static func GetDateTimeString() -> String:
	var minString = "{0}".format([roundi(currentMin)])
	if (currentMin < 9):
		minString = "0{0}".format([roundi(currentMin)])
	var hourString = "{0}".format([currentHour])
	if (currentHour < 9):
		hourString = "0{0}".format([currentHour])
		
	return "{0}/{1}/{2} {3}:{4}".format([CurrentDay, CurrentMonth, CurrentYear, hourString, minString])
	
#----------------------------------------------------
func TimePassedInMinutes() -> int:
	var DaysPassed = CurrentDay - StartingDay
	var MonthsPassed = CurrentMonth - StartingMonth
	var YearsPassed = CurrentYear - StartingYear
	var HoursPassed = currentHour - StartingHour
	var MinPassed = currentMin - StartingMin
	while YearsPassed > 0:
		MonthsPassed += 12
		YearsPassed -= 1
	while MonthsPassed > 0:
		DaysPassed += GetDaysInMonth(wrap(StartingMonth + MonthsPassed, 1, 12))
		MonthsPassed -= 1
	while DaysPassed > 0:
		HoursPassed += 24
		DaysPassed -= 1
	while HoursPassed > 0:
		MinPassed += 60
		HoursPassed -= 1
	
	return MinPassed

static func TimeAfterInMinutes(passed_minutes : int) -> int:	
	return GetTimeInMinutes() + passed_minutes

#----------------------------------------------------
static func CheckNumber(NumString : String) -> String:
	if (NumString.length() == 1):
		return "0" + NumString
	return NumString

#----------------------------------------------------
static func GetTimeInHours() -> float:
	return (CurrentDay * 24) + currentHour + (currentMin / 60)

static func GetTimeInMinutes() -> float:
	return (currentHour * 60) + currentMin
#----------------------------------------------------
static func GetHours() -> float:
	return currentHour + (currentMin / 60.0)

#----------------------------------------------------
static func GetHoursSince(time : float) -> float:
	return GetTimeInHours() - time

#----------------------------------------------------
static func GetDaysInMonth(Month : int) -> int:
	if (Month == 1):
		return 31
	if (Month == 2):
		return 28
	if (Month == 3):
		return 31
	if (Month == 4):
		return 30
	if (Month == 5):
		return 31
	if (Month == 6):
		return 30
	if (Month == 7):
		return 31
	if (Month == 8):
		return 30
	if (Month == 9):
		return 31
	if (Month == 10):
		return 30
	if (Month == 11):
		return 31
	if (Month == 12):
		return 30
	return 0

#----------------------------------------------------
func GetSaveData() -> SaveData:
	var SaveD = SaveData.new()
	SaveD.DataName = "Clock"
	
	var Data = SD_Clock.new()
	Data.CurrentDay = CurrentDay
	Data.CurrentMonth = CurrentMonth
	Data.CurrentYear = CurrentYear
	Data.currentHour = currentHour
	Data.currentMin = currentMin
	SaveD.Datas.append(Data)
	return SaveD

#----------------------------------------------------
func LoadData(Data : SaveData) -> void:
	var ClockData = Data.Datas[0] as SD_Clock
	CurrentDay = ClockData.CurrentDay
	CurrentMonth = ClockData.CurrentMonth
	CurrentYear = ClockData.CurrentYear
	currentHour = ClockData.currentHour
	currentMin = ClockData.currentMin
