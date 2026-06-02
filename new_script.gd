extends Node
# Autoload this script as "Analytics"

const MEASUREMENT_ID := "G-KV5JWSC163"
const API_SECRET := "O_j9hxw_SO6kWk6iF62mHw"

# --- NEW: Offline Storage Constants ---
const QUEUE_PATH = "user://analytics_queue.save"
const MAX_QUEUE_SIZE = 500 # Safety limit to prevent memory issues

var client_id : String = ""
var session_id : int = 0
var in_session : bool = true
var last_event_time : int = 0

# --- NEW: Queue Variables ---
var events_queue : Array = []
var is_flushing : bool = false # Prevents double-sending
var flush_timer : Timer

# System Info Cache
var app_version : String = ""
var os_name : String = ""
var user_agent : String = ""
var language : String = ""
var screen_res : String = ""

func _ready():
	await get_tree().process_frame
	_ensure_client_id()
	
	# 1. Initialize Session & Time
	session_id = int(Time.get_unix_time_from_system())
	last_event_time = Time.get_ticks_msec()
	
	# 2. Get System Info
	app_version = ProjectSettings.get_setting("application/config/version")
	os_name = OS.get_name()
	language = OS.get_locale()
	var size = DisplayServer.screen_get_size()
	screen_res = str(size.x) + "x" + str(size.y)
	
	user_agent = "Mozilla/5.0 (%s; %s) Godot/%s" % [os_name, OS.get_model_name(), Engine.get_version_info().string]

	# --- NEW: Load old offline events and try to send them ---
	_load_queue()
	
	# Create a timer to retry sending every 30 seconds (in case connection comes back)
	flush_timer = Timer.new()
	add_child(flush_timer)
	flush_timer.wait_time = 30.0
	flush_timer.timeout.connect(_flush_queue)
	flush_timer.start()
	
	
	sessionData.session_start_func()
	log_session_start()
	sessionData.sessionEndTime=Time.get_unix_time_from_system()
	increment_session_num()
	
	# Try sending immediately on start
	_flush_queue()

func get_install_day():
	var path = "user://install_day.txt"
	if FileAccess.file_exists(path):
		return int(FileAccess.open(path, FileAccess.READ).get_as_text())
	else:
		if Globals.LevelType==0 and Globals.levelNum[0]==1:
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
		if Globals.LevelType==0 and Globals.levelNum[0]==1:
			var session_num = 1
			var f = FileAccess.open(path, FileAccess.WRITE)
			f.store_string(str(session_num))
			f.close()
			return session_num
		else:
			return -1

func increment_session_num():
	var path = "user://session_num.txt"
	if FileAccess.file_exists(path):
		var session_num = int(FileAccess.open(path, FileAccess.READ).get_as_text())
		session_num+=1
		var f = FileAccess.open(path, FileAccess.WRITE)
		f.store_string(str(session_num))
		f.close()
	else:
		if Globals.LevelType==0 and Globals.levelNum[0]==1:
			var session_num = 1
			var f = FileAccess.open(path, FileAccess.WRITE)
			f.store_string(str(session_num))
			f.close()

# ---------- Public API ----------

func _notification(what):
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		in_session = false
		_save_queue() # Save data when user leaves
		
		call_deferred("_schedule_session_end")
		
			
	elif what == NOTIFICATION_WM_WINDOW_FOCUS_IN or what == NOTIFICATION_APPLICATION_RESUMED:
		call_deferred("on_focus_in")
			
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		log_session_end()
		_save_queue() # Critical save on exit

func on_focus_in():
	await get_tree().process_frame
	in_session = true
	_flush_queue() # Try sending data when user comes back
	
	if (Time.get_unix_time_from_system()- sessionData.sessionEndTime ) >360:
		log_session_end()
		session_id = int(Time.get_unix_time_from_system())
		last_event_time = Time.get_ticks_msec()
		sessionData.session_start_func()
		log_session_start()
		increment_session_num()

func _schedule_session_end():
	sessionData.sessionEndTime=Time.get_unix_time_from_system()
	

func log_winlose_text(shown,prevTextShown,show_text,type,button_shown):
	log_event("winlose_text", {"shown":shown,"prevTextShown":prevTextShown, "show_text": show_text, "type": type, " button_shown":button_shown})

func log_screen_view(screen_name:String):
	log_event("screen_view", {"firebase_screen": screen_name, "firebase_screen_class": screen_name})

func log_tutorial_start():
	log_event("tutorial_begin", {})

func log_tutorial_complete():
	log_event("tutorial_complete", {})

func log_level_start(level_id:int, attempt:int, stage:int):
	log_event("level_start", {"level_name": "level_" + str(level_id), "attempt": attempt, "stage": stage})

func log_level_complete(level_id:int, level_time_left:float, stars:int, stage:int,attempt:int):
	log_event("level_end", {"level_name": "level_" + str(level_id), "success": true, "level_time_left": level_time_left, "stars": stars, "stage": stage, "attempt": attempt})

func log_level_fail(level_id:int, level_time_left:float, fail_reason:String, stage:int,attempt:int):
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
	Analytics.log_event("iap_failed", {"error": message})

func log_iap_purchase_attempted(product_id):
	Analytics.log_event("iap_purchase_attempt", {"product_id": product_id})

func log_iap_purchase_completed(sku):
	Analytics.log_event("iap_success", {"product_id": sku, "paid_user": true })

func log_iap_purchase_pending(sku):
	Analytics.log_event("iap_pending", {"product_id": sku})

func log_session_start():
	log_event("session_begin",{"session_id":session_id})

func log_reminder_shown(adNumInSession,sessionTimeOver):
	log_event("reminder_shown",{"adNumInSession":adNumInSession,"sessionTimeOver":sessionTimeOver})

func log_session_end():
	log_event("session_over",{"session_id":session_id})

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
	log_event("snapshot", {"theme": theme, "stage": stage, "toolNum": toolNum, "coinNum": coinNum, "levelNum": levelNum, "presentLevelNum": presentLevelNum,\
	 "stageUnlocked": stageUnlocked, "themeUnlocked": themeUnlocked, "sound_enabled": sounds, "music_enabled": music,"vibration_enabled": vibration})

# ---------- Core Logging (HEAVILY MODIFIED) ----------

func log_event(event_name:String, params:Dictionary={}):
	if OS.has_feature("editor"):
		print("[Analytics] Skipped (Editor Mode): ", event_name)
		return

	params = params.duplicate(true)
	
	# --- NEW: Capture exact moment of event ---
	var unix_time_micros = int(Time.get_unix_time_from_system() * 1000000)
	if event_name=="session_over":
		unix_time_micros=int(sessionData.sessionEndTime*1000000)
	# --- NEW: Calculate DayNum NOW (preserves "Day 1" status even if sent on Day 3) ---
	var day_num : int = int(Time.get_unix_time_from_system() / 86400) - get_install_day()
	
	# Add Global Parameters
	params["client_id"] = client_id
	#params["language_custom"] = language
	#params["screen_resolution"] = screen_res
	params["session_num"] = get_session_num()
	params["app_version_custom"]=app_version
	#params["first_open_date"]=get_install_day()
	
	params["level_reached_stage_0"]=Globals.levelNum[0]
	params["level_reached_stage_3"]=Globals.levelNum[3]
	params["level_reached_stage_4"]=Globals.levelNum[4]
	params["unlocked_stage_3"]=Globals.levelUnlocked[3]
	params["unlocked_stage_4"]=Globals.levelUnlocked[4]
	#for i in 8:
		#params["unlocked_font_"+str(i)]=Globals.fontUnlocked[i]
		
	#params["sound"] = Globals.sounds
	#params["music"] =Globals.music
	#params["vibration"] = Globals.vibration_enabled
	#params["is_internet_on"] = Globals.is_device_connected()
	params["stage"] = Globals.LevelType
	params["theme"] = Globals.font
	params["gold_coin_num"] = Globals.coinNum[1]
	params["purple_coin_num"] = Globals.coinNum[0]
	params["timeBoost_num"] = Globals.toolNum[0]
	params["unscrew_num"] = Globals.toolNum[1]
	params["undo_num"] = Globals.toolNum[2]
	#params["no_ads"] = Globals.noAds
	#params["no_timers"] = Globals.noTimer
	params["device_tier_ticks"]=Engine.physics_ticks_per_second
	params["device_tier_iterations"]=ProjectSettings.get_setting("physics/2d/solver/solver_iterations")
	params["adNumInSession"] = sessionData.adNumInSession
	params["leaveReminderShow"]=sessionData.leaveReminderShown
	#params["approxTime"]= floori((Time.get_unix_time_from_system()-sessionData.sessionStartTime)/30)*30
	
	if day_num > 9000:
		params["day_num"] = "unknown"
	else:
		params["day_num"] = "D" + str(day_num)
	
	var new_params={}
	for key in params:
		new_params[key]=params[key]
	
	for key in new_params:
		params[key+"_str"]=str(new_params[key])
		params.erase(key)
	
	# Engagement Time Calculation
	var current_time_msec = Time.get_ticks_msec()
	var time_diff = current_time_msec - last_event_time
	last_event_time = current_time_msec
	if not params.has("engagement_time_msec"):
		params["engagement_time_msec"] = time_diff
	if event_name == "session_begin":
		params["engagement_time_msec"] = 100

	# --- NEW: QUEUE Logic ---
	# Instead of sending immediately, we wrap it and queue it.
	var event_wrapper = {
		"name": event_name,
		"params": params,
		"timestamp_micros": unix_time_micros # This is the magic key for Google
	}
	
	events_queue.append(event_wrapper)
	
	# Safety: Don't let queue grow forever (if user is offline for weeks)
	if events_queue.size() > MAX_QUEUE_SIZE:
		events_queue.pop_front() # Delete oldest
		
	_save_queue() # Save to disk immediately
	_flush_queue() # Try to send immediately

# ---------- NEW: Queue Management ----------

func _save_queue():
	var file = FileAccess.open(QUEUE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(events_queue))
		file.close()

func _load_queue():
	if FileAccess.file_exists(QUEUE_PATH):
		var file = FileAccess.open(QUEUE_PATH, FileAccess.READ)
		if file:
			var content = file.get_as_text()
			var json = JSON.new()
			if json.parse(content) == OK:
				var data = json.get_data()
				if typeof(data) == TYPE_ARRAY:
					events_queue = data
			file.close()

func _flush_queue():
	# If already sending, or queue empty, do nothing
	if is_flushing or events_queue.is_empty():
		return
		
	is_flushing = true
	var event_to_send = events_queue[0] # Peek at first event
	
	_send_measurement_protocol_queued(event_to_send)

# ---------- Measurement Protocol (MODIFIED) ----------

func _send_measurement_protocol_queued(event_wrapper:Dictionary) -> void:
	var url = "https://www.google-analytics.com/mp/collect?measurement_id=%s&api_secret=%s" % [MEASUREMENT_ID, API_SECRET]
	
	@warning_ignore("shadowed_variable_base_class")
	var name = event_wrapper["name"]
	var params = event_wrapper["params"]
	var ts = event_wrapper["timestamp_micros"] # Retrieve original time
	
	var body = {
		"client_id": client_id,
		"timestamp_micros": ts, # <--- THIS FIXES THE DATE ISSUE
		"user_properties": {
			"app_version": { "value": app_version },
			"operating_system": { "value": os_name }
		},
		"events": [{"name": name, "params": params}]
	}
	
	var json_body = JSON.stringify(body)
	
	var request_node = HTTPRequest.new()
	add_child(request_node)
	request_node.request_completed.connect(_on_mp_request_completed_queued.bind(request_node))
	
	var headers = [
		"Content-Type: application/json",
		"User-Agent: " + user_agent
	]
	
	var err = request_node.request(url, headers, HTTPClient.METHOD_POST, json_body)
	if err != OK:
		# If we can't even start the request, stop flushing
		print("[Analytics] Request Error: ", err)
		request_node.queue_free()
		is_flushing = false

@warning_ignore("unused_parameter")
func _on_mp_request_completed_queued(result, response_code, headers, body, request_node):
	if is_instance_valid(request_node):
		request_node.queue_free()
	
	# Success codes from Google (200 OK or 204 No Content)
	if response_code >= 200 and response_code < 300:
		# Success! Remove from queue
		if not events_queue.is_empty():
			events_queue.pop_front()
			_save_queue()
		
		# Reset flush flag and try sending the NEXT one immediately
		is_flushing = false
		_flush_queue()
		
	else:
		# Failure (Offline, or Server Error)
		# print("[Analytics] Flush Failed code: ", response_code)
		
		# Stop flushing. The flush_timer will try again in 30 seconds.
		# The event stays in the queue to be retried.
		is_flushing = false

# ---------- Helpers ----------

func _ensure_client_id():
	var id_path = "user://client_id.txt"
	if !FileAccess.file_exists(id_path):
		client_id = "cid_" + str(Time.get_unix_time_from_system()) + "_" + str(randi())
		var f = FileAccess.open(id_path, FileAccess.WRITE)
		if f:
			f.store_string(client_id)
			f.close()
	else:
		var f = FileAccess.open(id_path, FileAccess.READ)
		if f:
			client_id = f.get_as_text().strip_edges()
			f.close()

# ---------- GameAnalytics (Preserved) ----------
# (Kept identical to your old code as this uses a plugin)

func _normalize_params(d: Dictionary) -> Dictionary:
	if typeof(d) != TYPE_DICTIONARY:
		d = {}
	var out := {}
	for k in d.keys():
		var v = d[k]
		var t = typeof(v)
		if t in [TYPE_NIL, TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING]:
			out[k] = v
		else:
			out[k] = str(v)
	return out

@warning_ignore("shadowed_variable_base_class")
func _send_to_gameanalytics(name:String, params:Dictionary) -> void:
	var ga = null
	if Engine.has_singleton("GameAnalytics"):
		ga = Engine.get_singleton("GameAnalytics")
	elif Engine.has_singleton("GameAnalyticsGD"):
		ga = Engine.get_singleton("GameAnalyticsGD")

	if ga:
		var safe = _normalize_params(params)
		var ga_type="native" 

		if ga.has_method("add_progression_event"):
			if name == "level_start" or name == "level_complete" or name == "level_fail":
				var status = "start"
				if name == "level_complete": status = "complete"
				elif name == "level_fail": status = "fail"
				
				var prog1 = str(safe.get("stage", ""))
				var prog2 = str(safe.get("level_num", safe.get("level_id","")))
				var prog3 = ""
				if safe.has("fail_reason"): prog3 = str(safe.get("fail_reason",""))
				elif safe.has("stars"): prog3 = str(safe.get("stars",""))
				elif safe.has("attempt"): prog3 = str(safe.get("attempt",""))
				
				var score = null
				if safe.has("level_time"): score = int(safe.get("level_time"))

				if ga_type == "native":
					if score != null: ga.call("add_progression_event", status, prog1, prog2, prog3, score)
					else: ga.call("add_progression_event", status, prog1, prog2, prog3)
				else:
					var dict_payload = {"progression_status": status, "progression_01": prog1, "progression_02": prog2, "progression_03": prog3}
					if score != null: dict_payload["score"] = score
					ga.call("add_progression_event", dict_payload)
				return

		if ga.has_method("add_resource_event"):
			if name == "coins" or name == "tools" or name == "resource":
				var flow = safe.get("action", "source")
				var currency = name+":"+safe.get("type","")
				var amount = safe.get("amount", safe.get("reward_amount", 0))
				var item_type = safe.get("placement", "")
				var item_id = ""

				if ga_type == "native":
					ga.call("add_resource_event", flow, str(currency), float(amount), str(item_type), str(item_id))
				else:
					var payload := {"action": flow, "currency": currency, "amount": amount, "item_type": item_type, "item_id": item_id}
					ga.call("add_resource_event", payload)
				return

		if ga.has_method("add_business_event"):
			if name == "iap_purchase" or name == "purchase":
				var currency = safe.get("currency_iso", safe.get("currency", "USD"))
				var price = safe.get("price", 0.0)
				var amount_minor = int(float(price) * 100)
				var item_id = safe.get("item_id", "")
				if ga_type == "native":
					ga.call("add_business_event", str(currency), amount_minor, "iap", str(item_id), "store")
				else:
					var bp := {"currency_iso": currency, "price": price, "item_id": item_id}
					ga.call("add_business_event", bp)
				return
		return
