extends Node
# Autoload this script as "Analytics"

const MEASUREMENT_ID := "G-KV5JWSC163"
const API_SECRET := "O_j9hxw_SO6kWk6iF62mHw"

# --- Offline Storage ---
const QUEUE_PATH = "user://analytics_queue.save"
const MAX_QUEUE_SIZE = 500 

var client_id : String = ""
var session_id : int = 0
var last_logged_session_id : int = 0 # Fixes the 1.8x session start bug
var in_session : bool = true
var last_event_time : int = 0

# --- Queue Variables ---
var events_queue : Array = []
var is_flushing : bool = false 
var flush_timer : Timer
var heartbeat_timer : Timer # Tracks duration even if app is killed

# System Info Cache
var app_version : String = ""
var os_name : String = ""
var user_agent : String = ""
var language : String = ""
var screen_res : String = ""

func _ready():
	await get_tree().process_frame
	_ensure_client_id()
	
	# 1. Initialize Timing & System Info
	last_event_time = Time.get_ticks_msec()
	app_version = ProjectSettings.get_setting("application/config/version")
	os_name = OS.get_name()
	language = OS.get_locale()
	var size = DisplayServer.screen_get_size()
	screen_res = str(size.x) + "x" + str(size.y)
	user_agent = "Mozilla/5.0 (%s; %s) Godot/%s" % [os_name, OS.get_model_name(), Engine.get_version_info().string]

	_load_queue()
	
	# Retry Timer (30s)
	flush_timer = Timer.new()
	add_child(flush_timer)
	flush_timer.wait_time = 30.0
	flush_timer.timeout.connect(_flush_queue)
	flush_timer.start()

	# Heartbeat Timer (60s) - Fixes session duration data loss
	heartbeat_timer = Timer.new()
	add_child(heartbeat_timer)
	heartbeat_timer.wait_time = 60.0
	heartbeat_timer.timeout.connect(_send_heartbeat)
	heartbeat_timer.start()
	
	# Start Session
	_trigger_fresh_session()
	_flush_queue()

func _trigger_fresh_session():
	session_id = int(Time.get_unix_time_from_system())
	sessionData.session_start_func()
	log_session_start()
	sessionData.sessionEndTime = Time.get_unix_time_from_system()
	increment_session_num()

func _send_heartbeat():
	if in_session:
		log_event("session_heartbeat", {"session_id": session_id})

# ---------- Session & Install Logic ----------

func get_install_day():
	var path = "user://install_day.txt"
	if FileAccess.file_exists(path):
		return int(FileAccess.open(path, FileAccess.READ).get_as_text())
	else:
		if Globals.levelNum[0] == 1:
			var day = int(Time.get_unix_time_from_system() / 86400)
			var f = FileAccess.open(path, FileAccess.WRITE)
			f.store_string(str(day))
			f.close()
			return day
		else:
			return -1

func get_session_num():
	var path = "user://session_num.txt"
	if FileAccess.file_exists(path):
		return int(FileAccess.open(path, FileAccess.READ).get_as_text())
	else:
		return 1

func increment_session_num():
	var num = get_session_num() + 1
	var f = FileAccess.open("user://session_num.txt", FileAccess.WRITE)
	if f:
		f.store_string(str(num))
		f.close()

# ---------- Public API ----------

func _notification(what):
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		in_session = false
		sessionData.sessionEndTime = Time.get_unix_time_from_system()
		_save_queue()
	elif what == NOTIFICATION_WM_WINDOW_FOCUS_IN or what == NOTIFICATION_APPLICATION_RESUMED:
		call_deferred("on_focus_in")
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		log_session_end()
		_save_queue()

func on_focus_in():
	await get_tree().process_frame
	in_session = true
	_flush_queue()
	if (Time.get_unix_time_from_system() - sessionData.sessionEndTime) > 360:
		_trigger_fresh_session()

func log_winlose_text(shown, prevTextShown, show_text, type, button_shown):
	log_event("winlose_text", {"shown":shown, "prevTextShown":prevTextShown, "show_text":show_text, "type":type, "button_shown":button_shown})

func log_screen_view(screen_name:String):
	log_event("screen_view", {"firebase_screen": screen_name, "firebase_screen_class": screen_name})

func log_tutorial_start():
	log_event("tutorial_begin", {})

func log_tutorial_complete():
	log_event("tutorial_complete", {})

func log_level_start(level_id:int, attempt:int, stage:int):
	log_event("level_start", {"level_name": "level_" + str(level_id), "attempt": attempt, "stage": stage})

func log_level_complete(level_id:int, level_time_left:float, stars:int, stage:int, attempt:int):
	log_event("level_end", {"level_name": "level_" + str(level_id), "success": true, "level_time_left": level_time_left, "stars": stars, "stage": stage, "attempt": attempt})

func log_level_fail(level_id:int, level_time_left:float, fail_reason:String, stage:int, attempt:int):
	log_event("level_end", {"level_name": "level_" + str(level_id), "success": false, "level_time_left": level_time_left, "fail_reason": fail_reason, "stage": stage , "attempt":attempt})

func log_ad_request(placement:String, ad_network:String, ad_format:String):
	log_event("ad_request", {"ad_unit_name": placement, "ad_platform": ad_network, "ad_format": ad_format})

func log_ad_load_fail(placement:String, ad_network:String, error_msg:String):
	log_event("ad_load_fail", {"ad_unit_name": placement, "ad_platform": ad_network, "error_message": error_msg})

func log_ad_impression(placement:String, ad_network:String, ad_format:String="Rewarded"):
	log_event("ad_impression", {"ad_unit_name": placement, "ad_platform": ad_network, "ad_format": ad_format})

func log_ad_closed(placement:String, ad_network:String, completed_view:bool):
	log_event("ad_close", {"ad_unit_name": placement, "ad_platform": ad_network, "completed": completed_view})

func log_ad_interstitial(ad_unit_name:String, ad_network:String):
	log_event("ad_impression", {"ad_platform": ad_network, "ad_unit_name": ad_unit_name, "ad_format": "Interstitial"})

func log_ad_load_fail_interstitial(placement:String, ad_network:String, error_msg:String):
	log_event("ad_load_fail", {"ad_unit_name": placement, "ad_platform": ad_network, "error_message": error_msg})

func log_iap_purchase(item_id:String, price:float, currency_iso:String="INR"):
	log_event("purchase", {
		"transaction_id": "tx_" + str(Time.get_unix_time_from_system()),
		"value": price,
		"currency": currency_iso,
		"items": [{ "item_id": item_id, "item_name": item_id, "price": price }]
	})

func log_iap_failed(message):
	log_event("iap_failed", {"error": message})

func log_iap_purchase_attempted(product_id):
	log_event("iap_purchase_attempt", {"product_id": product_id})

func log_iap_purchase_completed(sku):
	log_event("iap_success", {"product_id": sku, "paid_user": true })

func log_iap_purchase_pending(sku):
	log_event("iap_pending", {"product_id": sku})

func log_session_start():
	if last_logged_session_id == session_id: return
	last_logged_session_id = session_id
	log_event("session_begin", {"session_id": session_id})

func log_reminder_shown(adNumInSession, sessionTimeOver):
	log_event("reminder_shown", {"adNumInSession": adNumInSession, "sessionTimeOver": sessionTimeOver})

func log_session_end():
	log_event("session_over", {"session_id": session_id})

func log_button_pressed(buttonName:String, placement:String):
	log_event("select_content", {"content_type": "button", "item_id": buttonName, "placement": placement})

func log_button_with_data_pressed(buttonName:String, placement:String, data):
	log_event("select_content", {"content_type": "button", "item_id": buttonName, "placement": placement, "data": str(data)})

@warning_ignore("shadowed_variable_base_class")
func log_unlock(name:int, type:String, price:int):
	if price > 0:
		log_event("spend_virtual_currency", {"item_name": "unlock_" + type + "_" + str(name), "virtual_currency_name": "gold_coins", "value": price})
	else:
		log_event("unlock_achievement", {"achievement_id": "unlock_" + type + "_" + str(name)})

func log_scroll(scene:String):
	log_event("ui_scroll", {"scene": scene})

func log_coins(type:String, placement:String, source_or_sink:String, amount:int):
	var evt_name = "earn_virtual_currency"
	if source_or_sink == "sink" or source_or_sink == "spend":
		evt_name = "spend_virtual_currency"
	log_event(evt_name, {"virtual_currency_name": type, "placement": placement, "value": amount})

func log_tools(type:String, placement:String, source_or_sink:String, amount:int):
	log_event("tool_transaction", {"tool_type": type, "placement": placement, "action": source_or_sink, "amount": amount})

@warning_ignore("unused_parameter")
func log_snapshot(scene:String, theme, stage, toolNum, coinNum, levelNum, presentLevelNum, themeUnlocked, stageUnlocked, sounds:bool, music:bool, vibration:bool, paid_user=null, device_tier=null):
	log_event("snapshot", {"theme": theme, "stage": stage, "toolNum": toolNum, "coinNum": coinNum, "levelNum": levelNum, "presentLevelNum": presentLevelNum, "stageUnlocked": stageUnlocked, "themeUnlocked": themeUnlocked, "sound_enabled": sounds, "music_enabled": music,"vibration_enabled": vibration})

# ---------- Core Logging ----------

func log_event(event_name:String, params:Dictionary={}):
	if OS.has_feature("editor"): return

	params = params.duplicate(true)
	var unix_time_micros = int(Time.get_unix_time_from_system() * 1000000)
	if event_name == "session_over":
		unix_time_micros = int(sessionData.sessionEndTime * 1000000)
	
	var day_num : int = int(Time.get_unix_time_from_system() / 86400) - get_install_day()
	
	# Global Parameters
	params["client_id"] = client_id
	params["session_num"] = get_session_num()
	params["app_version_custom"] = app_version
	params["level_reached_stage_0"] = Globals.levelNum[0]
	params["level_reached_stage_3"] = Globals.levelNum[3]
	#params["level_reached_stage_4"] = Globals.levelNum[4]
	params["unlocked_stage_3"] = Globals.levelUnlocked[3]
	params["unlocked_stage_4"] = Globals.levelUnlocked[4]
	params["stage"] = Globals.LevelType
	params["theme"] = Globals.font
	params["gold_coin_num"] = Globals.coinNum[1]
	params["purple_coin_num"] = Globals.coinNum[0]
	params["timeBoost_num"] = Globals.toolNum[0]
	params["unscrew_num"] = Globals.toolNum[1]
	params["undo_num"] = Globals.toolNum[2]
	#params["device_tier_ticks"] = Engine.physics_ticks_per_second
	params["device_tier_iterations"] = ProjectSettings.get_setting("physics/2d/solver/solver_iterations")
	params["adNumInSession"] = sessionData.adNumInSession
	params["leaveReminderShow"] = sessionData.leaveReminderShown
	params["day_num"] = "unknown" if day_num > 9000 else "D" + str(day_num)
	
	# Safe Transformation to String (Prevents Type-Mismatch)
	var keys = params.keys()
	for key in keys:
		params[key + "_str"] = str(params[key])
		params.erase(key)
	
	# Engagement Time Calculation
	var current_time_msec = Time.get_ticks_msec()
	params["engagement_time_msec_str"] = str(100 if event_name == "session_begin" else (current_time_msec - last_event_time))
	last_event_time = current_time_msec

	var event_wrapper = {"name": event_name, "params": params, "timestamp_micros": unix_time_micros}
	events_queue.append(event_wrapper)
	if events_queue.size() > MAX_QUEUE_SIZE: events_queue.pop_front()
	_save_queue()
	_flush_queue()
	_send_to_gameanalytics(event_name, params)

# ---------- Network Management ----------

func _save_queue():
	var file = FileAccess.open(QUEUE_PATH, FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(events_queue))

func _load_queue():
	if FileAccess.file_exists(QUEUE_PATH):
		var file = FileAccess.open(QUEUE_PATH, FileAccess.READ)
		var json = JSON.new()
		if json.parse(file.get_as_text()) == OK:
			var data = json.get_data()
			if typeof(data) == TYPE_ARRAY: events_queue = data

func _flush_queue():
	if is_flushing or events_queue.is_empty(): return
	is_flushing = true
	_send_measurement_protocol_queued(events_queue[0])

func _send_measurement_protocol_queued(event_wrapper:Dictionary) -> void:
	var url = "https://www.google-analytics.com/mp/collect?measurement_id=%s&api_secret=%s" % [MEASUREMENT_ID, API_SECRET]
	var body = {
		"client_id": client_id,
		"timestamp_micros": event_wrapper["timestamp_micros"],
		"user_properties": {"app_version": {"value": app_version}, "operating_system": {"value": os_name}},
		"events": [{"name": event_wrapper["name"], "params": event_wrapper["params"]}]
	}
	var request_node = HTTPRequest.new()
	add_child(request_node)
	request_node.request_completed.connect(_on_mp_request_completed_queued.bind(request_node))
	request_node.request(url, ["Content-Type: application/json", "User-Agent: " + user_agent], HTTPClient.METHOD_POST, JSON.stringify(body))

@warning_ignore("unused_parameter")
func _on_mp_request_completed_queued(result, response_code, headers, body, request_node):
	if is_instance_valid(request_node): request_node.queue_free()
	if (response_code >= 200 and response_code < 300) or response_code == 400:
		if not events_queue.is_empty():
			events_queue.pop_front()
			_save_queue()
		is_flushing = false
		_flush_queue()
	else:
		is_flushing = false

func _ensure_client_id():
	var id_path = "user://client_id.txt"
	if !FileAccess.file_exists(id_path):
		client_id = "cid_" + str(Time.get_unix_time_from_system()) + "_" + str(randi())
		FileAccess.open(id_path, FileAccess.WRITE).store_string(client_id)
	else:
		client_id = FileAccess.open(id_path, FileAccess.READ).get_as_text().strip_edges()

# ---------- GameAnalytics Integration ----------

func _normalize_params(d: Dictionary) -> Dictionary:
	var out := {}
	for k in d.keys():
		var v = d[k]
		out[k] = v if typeof(v) in [TYPE_NIL, TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING] else str(v)
	return out

@warning_ignore("shadowed_variable_base_class")
func _send_to_gameanalytics(name:String, params:Dictionary) -> void:
	var ga = null
	if Engine.has_singleton("GameAnalytics"): ga = Engine.get_singleton("GameAnalytics")
	elif Engine.has_singleton("GameAnalyticsGD"): ga = Engine.get_singleton("GameAnalyticsGD")
	if !ga: return
	
	var safe = _normalize_params(params)
	if name in ["level_start", "level_complete", "level_fail"]:
		var status = "start"
		if name == "level_complete": status = "complete"
		elif name == "level_fail": status = "fail"
		ga.call("add_progression_event", status, str(safe.get("stage_str", "")), str(safe.get("level_name_str", "")), "")
