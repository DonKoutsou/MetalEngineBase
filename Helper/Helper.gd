extends Node

class_name Helper


@export var Cog : TextureRect

static var ENEMY_DEBUG : bool = false
##Queue of files being loaded, we store them so we can signal those waiting for them that they are loaded
static var fileQueue : Dictionary[String, SignalObject]


static var PopupPlacement : Node
static var Instance : Helper

func _ready() -> void:
	Instance = self
	set_physics_process(false)
	$CanvasLayer.visible = false
	Cog.pivot_offset = Cog.size / 2

func _exit_tree() -> void:
	fileQueue.clear()

#we chack every frame if any of the files has been loaded and remove it from the queue
func _process(_delta: float) -> void:
	var keys = fileQueue.keys()
	for fileIndex in range(fileQueue.size() - 1, -1, -1):
		var file : String = keys[fileIndex]
		var Status = ResourceLoader.load_threaded_get_status(file)
		if (Status == ResourceLoader.ThreadLoadStatus.THREAD_LOAD_LOADED):
			_LoadFinished(fileQueue[file], ResourceLoader.load_threaded_get(file))
			fileQueue.erase(file)
		if (Status == ResourceLoader.ThreadLoadStatus.THREAD_LOAD_FAILED):
			_LoadFinished(fileQueue[file], null)
			fileQueue.erase(file)

func _physics_process(delta: float) -> void:
	Cog.rotation = wrap(Cog.rotation + delta, 0, PI * 4)

static func LoadThreaded(File : String) -> SignalObject:
	#In case we are already loading file, return that
	if (fileQueue.has(File)):
		return fileQueue[File]
		
	var Sign = SignalObject.new()
	
	ResourceLoader.load_threaded_request(File, "", false, ResourceLoader.CACHE_MODE_REUSE)
	
	fileQueue[File] = Sign
	
	Instance.get_node("CanvasLayer").visible = true
	Instance.set_physics_process(true)
	
	return Sign

static func Translate(text: String, context: StringName = &"") -> String:
	var regex := RegEx.new()
	regex.compile(r"\[\[([A-Za-z0-9_.:-]+)\]\]")

	var result := ""
	var last_pos := 0

	for match in regex.search_all(text):
		var start := match.get_start()
		var end := match.get_end()

		result += text.substr(last_pos, start - last_pos)

		var key := match.get_string(1)
		var translated := String(TranslationServer.translate(key, context))

		result += translated
		last_pos = end

	result += text.substr(last_pos)
	return result

static func FromMinutesToString(Minutees : float, wrap : bool = false) -> String:
	var Str : String = ""
	var Hours = 0
	var Mins = Minutees
	while Mins > 59:
		if (wrap):
			Hours = wrap(Hours + 1, 0 , 23)
		else:
			Hours += 1
		Mins -= 60
	if (Hours > 0):
		Str += "{0} hour(s) ".format([Hours])
	if (Mins > 0):
		Str += "{0} minute(s) ".format([roundi(Mins)])
	return Str

static func GetSpotByName(CityName : String) -> Node2D:
	var CorrectCity : Node2D
	for g in Instance.get_tree().get_nodes_in_group("City"):
		var cit = g as Node2D
		if (cit.GetSpotName() == CityName):
			CorrectCity = cit
			break
	return CorrectCity

static func FromMinutesToStringShort(Minutees : float, wrap : bool = false) -> String:
	var Str : String = ""
	var Hours = 0
	var Mins = Minutees
	while Mins > 59:
		if (wrap):
			Hours = wrap(Hours + 1,0, 23)
		else:
			Hours += 1
		Mins -= 60
	if (Hours > 0):
		Str += "{0} h(s) ".format([Hours])
	if (Mins > 0):
		Str += "{0} m(s) ".format([roundi(Mins)])
	return Str

static func FromMonitesToStringSimple(Minutees : float, wrap : bool = false) -> String:
	var Hours = 0
	var Mins = Minutees
	while Mins > 59:
		if (wrap):
			Hours = wrap(Hours + 1,0, 23)
		else:
			Hours += 1
		Mins -= 60

	return "{0}:{1}".format([Clock.CheckNumber(var_to_str(roundi(Hours))), Clock.CheckNumber(var_to_str(roundi(Mins)))])


static func array_to_curve(input : Array, dist : float) -> Curve2D:
	#dist determines length of controls, set dist = 0 for no smoothing
	var curve = Curve2D.new()

	#calculate first point
	var start_dir = input[0].direction_to(input[1])
	curve.add_point(input[0], - start_dir * dist, start_dir * dist)

	#calculate middle points
	for i in range(1, input.size() - 1):
		var prev : Vector2 = input[i-1]
		var dir = prev.direction_to(input[i+1])
		curve.add_point(input[i], -dir * dist, dir * dist)

	#calculate last point
	var end_dir = input[-1].direction_to(input[-2])
	curve.add_point(input[-1], - end_dir * dist, end_dir * dist)
	curve.bake_interval = 1
	return curve


static func DrawPathOnImage(image: Image,path: Array,road_width: float = 2.0,color: Color = Color.WHITE, color2 : Color = Color.GREEN ,world_offset: Vector2 = Vector2(0, 0),world_size: float = 36000.0, fadeOut : bool = false) -> void:
	if path.size() < 2:
		return

	var texture_size = image.get_size()

	var radius = maxi(1, roundi(road_width * 0.5))

	for i in range(path.size() - 1):
		var p0 = WorldToTexture(
			path[i], texture_size,
			world_offset, world_size
		)

		var p1 = WorldToTexture(
			path[i + 1], texture_size,
			world_offset, world_size
		)

		var distance = p0.distance_to(p1)
		var steps = maxi(1, ceili(distance * 2.0))

		for j in range(steps + 1):
			var t = float(j) / steps
			var pos = p0.lerp(p1, t)

			DrawWrappedCircle(
				image,
				Vector2i(pos.round()),
				radius,
				color,
				fadeOut
			)
			DrawWrappedLine(
				image,
				Vector2i(p0.round()),
				Vector2i(p1.round()),
				color2
			)

static func WorldToTexture(pos: Vector2,texture_size: Vector2i,world_offset: Vector2 = Vector2(0, 0),world_size: float = 36000.0) -> Vector2:
	var shifted_pos = pos + world_offset
	return shifted_pos / world_size * Vector2(texture_size)

static func DrawWrappedLine(image: Image,start: Vector2i,end: Vector2i,color: Color) -> void:
	var x = start.x
	var y = start.y

	var dx = absi(end.x - start.x)
	var dy = absi(end.y - start.y)

	var sx = 1 if start.x < end.x else -1
	var sy = 1 if start.y < end.y else -1

	var err = dx - dy

	while true:
		var px = posmod(x, image.get_width())
		var py = posmod(y, image.get_height())

		image.set_pixel(px, py, color)

		if x == end.x and y == end.y:
			break

		var e2 = 2 * err

		if e2 > -dy:
			err -= dy
			x += sx

		if e2 < dx:
			err += dx
			y += sy

static func DrawWrappedCircle(image: Image,center: Vector2i,radius: int,color: Color, fadeOut : bool) -> void:
	var width = image.get_width()
	var height = image.get_height()

	for y in range(-radius, radius + 1):
		for x in range(-radius, radius + 1):
			if x * x + y * y > radius * radius:
				continue

			# Wrap pixels around texture boundaries
			var px = posmod(center.x + x, width)
			var py = posmod(center.y + y, height)
			
			var col = color

			if (fadeOut):
				col.a = max(1.0 - ((abs(x) + abs(y)) / 2.0 / radius), image.get_pixel(px, py).a)
				
			image.set_pixel(px, py, col)

#called internally to notify of loading ending
func _LoadFinished(Sign : SignalObject, File : Object) -> void:
	Sign.Sign.emit(File)
	$CanvasLayer.visible = false
	set_physics_process(false)
	Sign.unreference()

static func CallLater(Call : Callable, t : float = 1) -> void:
	await Instance.get_tree().create_timer(t).timeout
	if (Call.is_valid()):
		Call.call()

static func wait(secs : float) -> Signal:
	return Instance.get_tree().create_timer(secs).timeout

static func mapvalue(val : float, minimum : float, maximum : float) -> float:
	return minimum + (maximum - minimum) * val

static func normalize_value(value: float, minimum: float, maximum: float) -> float:
	return (value - minimum) / (maximum - minimum)

static func AngleToDirection(angle: float) -> String:
	var directions = ["East", "Southeast",  "South", "Southwest", "West", "Northwest", "North","Northeast"]
	var index = int(fmod((angle + PI/8 + TAU), TAU) / (PI / 4)) % 8
	return directions[index]

static func AngleToDirectionShort(angle: float) -> String:
	var directions = ["E", "SE",  "S", "SW", "W", "NW", "N","NE"]
	var index = int(fmod((angle + PI/8 + TAU), TAU) / (PI / 4)) % 8
	return directions[index]

static func is_even(number: int) -> bool:
	return number % 2 == 0

static func mapf(value: float, in_min: float, in_max: float, out_min: float, out_max: float) -> float:
	return (value - in_min) * (out_max - out_min) / (in_max - in_min) + out_min

static func mapv2(value: Vector2,in_min: Vector2,in_max: Vector2,out_min: Vector2, out_max: Vector2) -> Vector2:
	return Vector2(mapf(value.x, in_min.x, in_max.x, out_min.x, out_max.x),mapf(value.y, in_min.y, in_max.y, out_min.y, out_max.y))

static func angle_difference_radians(angle1: float, angle2: float) -> float:

	# Calculate the difference
	var difference = angle2 - angle1

	# Adjust for wrap around
	if difference > PI:
		difference -= TAU
	elif difference < -PI:
		difference += TAU

	return difference

static func SmoothLine(L : Array, res : float = 200) -> Array[Vector2]:
	var newline : Array[Vector2]
	for pointIndex in range(0, L.size()-1):
		var currentpoint = L[pointIndex] as Vector2
		newline.append(currentpoint)
		var nextpoint = L[pointIndex + 1]
		var dist = currentpoint.distance_to(nextpoint)
		var direction = currentpoint.direction_to(nextpoint)
		if (currentpoint.y == nextpoint.y):
			continue
		for g in range(1, dist / res):
			
			var newpoint = currentpoint + (direction * (res * g))
			
			#var newdist = abs(currentpoint.y - newpoint.y)
			#var ydist = abs(currentpoint.y - nextpoint.y)
			
			#var d = newdist / ydist
			var s = smoothstep(currentpoint.y, nextpoint.y, newpoint.y)
			newpoint.y = lerp(currentpoint.y, nextpoint.y, s)
			newline.append(newpoint)
	
	newline.append(L[L.size() - 1])
	
	return newline

static func UpDownLerp(Max : float, t: float) -> float:
	# If t <= 0.5, interpolate from 0 to midpoint
	if t * 2 <= Max:
		return lerp(0.0, 1.0, t / (Max / 2))  # Scale t for the first half (0 to 1)
	else:
		# If t > 0.5, interpolate from midpoint to 0
		return lerp(1.0, 0.0, t / Max)  # Scale t for the first half (0 to 1)

static func SmoothLine2(L : Array, res : float = 200) -> Array[Vector2]:
	var newline : Array[Vector2]
	for pointIndex in range(0, L.size()-1):
		var currentpoint = L[pointIndex]
		newline.append(currentpoint)
		var nextpoint = L[pointIndex + 1]
		var dist = currentpoint.distance_to(nextpoint)
		var direction = currentpoint.direction_to(nextpoint)
		if (currentpoint.y == nextpoint.y):
			continue
		for g in range(1, dist / res ):
			
			var newpoint = currentpoint + (direction * (res * g))
			
			#var newdist = abs(currentpoint.y - newpoint.y)
			#var ydist = abs(currentpoint.y - nextpoint.y)
			
			#var d = newdist / ydist
			var s = smoothstep(currentpoint.y, nextpoint.y, newpoint.y)
			var s2 = smoothstep(currentpoint.x, nextpoint.x, newpoint.x)
			newpoint.y = lerp(currentpoint.y, nextpoint.y, s)
			newpoint.x = lerp(currentpoint.x, nextpoint.x, s2)
			newline.append(newpoint)
	
	newline.append(L[L.size() - 1])
	
	return newline

static func DistanceToDistance(Dist: float) -> String:
	if Dist > 8000:
		return "very far"
	else : if Dist > 5000:
		return "far"
	else : if Dist > 3000:
		return "close"
	else : if Dist > 1000:
		return "fairly close"

	return "very close"

static func reconstruct_path(parent: Dictionary, end_city: String) -> Array:
	var path = []
	var current_city = end_city
	while current_city != null:
		path.append(current_city)
		current_city = parent[current_city]
		
	path.reverse()  # Reverse the path to get it from start to end
	return path

static func TrySetFire() -> bool:
	randomize()
	var random_value = randf()
	return random_value < 0.2

static func fuel_used_for_distance(dist: float, FuelNow: float, FuelEff: float, Weight: float) -> float:
	var eff_eff = FuelEff - (Weight / 40.0)
	var A = pow(FuelNow * eff_eff, 0.55)
	var arg = A - dist/50.0
	if arg <= 0:
		return FuelNow # not enough fuel: use what's left 
	var FuelAfter = pow(arg, 1.0/0.55) / eff_eff
	return FuelNow - FuelAfter

static func CombineNoiseAmplitude(noiseAmplitudes: Array[float]) -> float:
	var sumSq := 0.0
	for a in noiseAmplitudes:
		var aa = max(a, 0.0)
		sumSq += aa * aa
	return sqrt(sumSq)
