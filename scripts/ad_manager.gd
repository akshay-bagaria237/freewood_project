extends Node

# --- SIGNALS ---
signal gold_coin_rewarded
signal purple_coin_rewarded
signal undo_rewarded
signal unscrew_rewarded
signal addTime_rewarded
signal daily_bonus_doubled
signal chest_doubled
signal ad_hole_rewarded
signal ad_undo_in_game_rewarded
signal ad_unscrew_in_game_rewarded
signal ad_addTime_in_game_rewarded
signal ad_addTime_on_timeout_rewarded
signal ad_unscrew_on_no_hole_timeout_rewarded

signal interstitial_closed

# --- CONFIGURATION ---
const INTERSTITIAL_ID = "ca-app-pub-7620588058829862/4723972665"

var AD_CONFIG = {
	"daily_bonus": "ca-app-pub-7620588058829862/6280178676",
	"chest": "ca-app-pub-7620588058829862/6280178676",
	"undo_rewards": "ca-app-pub-7620588058829862/6280178676",
	"unscrew_rewards": "ca-app-pub-7620588058829862/6280178676",
	"addTime_rewards": "ca-app-pub-7620588058829862/6280178676",
	"gold_coin_rewards": "ca-app-pub-7620588058829862/6280178676",
	"purple_coin_rewards": "ca-app-pub-7620588058829862/6280178676",
	"ad_addTime_on_timeout": "ca-app-pub-7620588058829862/6280178676",
	"ad_unscrew_on_no_hole_timeout": "ca-app-pub-7620588058829862/6280178676",
	"ad_hole": "ca-app-pub-7620588058829862/6280178676",
	"ad_undo_in_game": "ca-app-pub-7620588058829862/6280178676",
	"ad_unscrew_in_game": "ca-app-pub-7620588058829862/6280178676",
	"ad_addTime_in_game": "ca-app-pub-7620588058829862/6280178676"
}

# --- INTERNAL VARIABLES ---
var adHoleNum = -1
var noAds = false
var loaded_ads = {} # Map: Unit_ID -> Ad Object
var loading_in_progress = {}
var ads_loading_started := false

var pending_reward_type = ""
var retry_attempts = {}
var app_is_stable = true

var _ad_view : AdView
var _interstitial_ad : InterstitialAd

# Store callbacks to prevent garbage collection
var active_callbacks = []
var timeOfPrevAd

func _ready():
	timeOfPrevAd = Time.get_unix_time_from_system()
	print(timeOfPrevAd)
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_init_ads_when_safe")

var ads_initialized := false
var adsTween=create_tween()

func _init_ads_when_safe():
	while not app_is_stable:
		await get_tree().process_frame
	
	adsTween=create_tween()
	
	await adsTween.tween_interval(15).finished
	
	await get_tree().process_frame

	if ads_initialized:
		return
	ads_initialized = true
	
	if not app_is_stable:
		return
	
	MobileAds.initialize()

	# Do NOT block here
	call_deferred("_start_loading_ads")

func _start_loading_ads():
	if ads_loading_started:
		return
	ads_loading_started=true
	print("Starting to load ads...")
	_load_interstitial()
	for key in AD_CONFIG.keys():
		var id = AD_CONFIG[key]
		_load_specific_ad(id)

func _exit_tree():
	app_is_stable = false
	if _ad_view:
		_ad_view.destroy()
		_ad_view = null
	if _interstitial_ad:
		_interstitial_ad.destroy()
	for key in loaded_ads:
		if loaded_ads[key]: loaded_ads[key].destroy()

# --- REWARDED VIDEO LOGIC (THREAD SAFE) ---

func _load_specific_ad(unit_id):
	if !app_is_stable: return
	if loaded_ads.has(unit_id): return
	if loading_in_progress.has(unit_id): return
		
	# Mark as busy
	loading_in_progress[unit_id] = true

	var callback = RewardedAdLoadCallback.new()
	active_callbacks.append(callback)

	# SUCCESS CALLBACK
	callback.on_ad_loaded = func(ad_object : RewardedAd):
		# CRITICAL FIX: Move logic to main thread
		call_deferred("_on_rewarded_loaded_safe", unit_id, ad_object, callback)

	# FAILURE CALLBACK
	callback.on_ad_failed_to_load = func(error : LoadAdError):
		# CRITICAL FIX: Move logic to main thread
		print("Failed to load ID ", unit_id, ": ", error.message)
		call_deferred("_on_rewarded_failed_safe", unit_id, callback)

	RewardedAdLoader.new().load(unit_id, AdRequest.new(), callback)

# SAFE: Runs on Main Thread
func _on_rewarded_loaded_safe(unit_id, ad_object, callback):
	print("Rewarded Ad Loaded (Safe) for ID: ", unit_id)
	
	active_callbacks.erase(callback)
	loading_in_progress.erase(unit_id)
	retry_attempts.erase(unit_id)
	
	loaded_ads[unit_id] = ad_object
	ad_object.full_screen_content_callback = _create_rewarded_callback(unit_id)

# SAFE: Runs on Main Thread
func _on_rewarded_failed_safe(unit_id, callback):
	active_callbacks.erase(callback)
	loading_in_progress.erase(unit_id) # Unmark so we can retry

	# Retry Logic with Tween (Safe now because we are on Main Thread)
	var current_count = retry_attempts.get(unit_id, 0)
	var retryTime = min(pow(2, current_count), 60)
	retry_attempts[unit_id] = current_count + 1

	var retry = create_tween()
	retry.tween_interval(retryTime)
	retry.tween_callback(func(): _load_specific_ad(unit_id))

func show_rewarded(reward_type):
	pending_reward_type = reward_type
	var unit_id = AD_CONFIG[reward_type]
	
	if loaded_ads.has(unit_id):
		var ad = loaded_ads[unit_id]
		Analytics.log_ad_request(reward_type, "AdMob", "Rewarded")
		
		var listener = OnUserEarnedRewardListener.new()
		@warning_ignore("unused_parameter")
		listener.on_user_earned_reward = func(item : RewardedItem):
			# CRITICAL FIX: Defer the reward granting
			call_deferred("_give_reward", pending_reward_type)
			
		ad.show(listener)
	else:
		print("Ad not ready for ID: ", unit_id)
		_handle_ad_failure(reward_type)
		_load_specific_ad(unit_id)

func _create_rewarded_callback(unit_id) -> FullScreenContentCallback:
	var callback = FullScreenContentCallback.new()
	
	callback.on_ad_showed_full_screen_content = func():
		# CRITICAL FIX: Defer UI/Audio changes
		call_deferred("_safe_on_ad_showed")

	callback.on_ad_dismissed_full_screen_content = func():
		# CRITICAL FIX: Defer cleanup and reload
		call_deferred("_safe_on_rewarded_dismissed", unit_id)
		
	@warning_ignore("unused_parameter")
	callback.on_ad_failed_to_show_full_screen_content = func(err):
		# CRITICAL FIX: Defer cleanup and reload
		call_deferred("_safe_on_rewarded_dismissed", unit_id)
		
	return callback

# SAFE: Helper for Showing
func _safe_on_ad_showed():
	get_tree().paused = true
	_mute_all_audio(true)

# SAFE: Helper for Dismissing/Failing to show
func _safe_on_rewarded_dismissed(unit_id):
	get_tree().paused = false
	_mute_all_audio(false)
	Analytics.log_ad_closed(pending_reward_type, "AdMob", true)
	
	if loaded_ads.has(unit_id):
		loaded_ads[unit_id].destroy()
		loaded_ads.erase(unit_id)
	_load_specific_ad(unit_id)

var last_reward_time = 0

func _give_reward(type):
	var now = Time.get_ticks_msec()
	if now - last_reward_time < 1000: return
	last_reward_time = now
	
	print("Granting Reward: ", type)
	Vibration.vibrate(250)
	$"/root/GlobalSounds/afterReceivingSound".play()
	
	match type:
		"gold_coin_rewards": emit_signal("gold_coin_rewarded")
		"purple_coin_rewards": emit_signal("purple_coin_rewarded")
		"undo_rewards": emit_signal("undo_rewarded")
		"unscrew_rewards": emit_signal("unscrew_rewarded")
		"addTime_rewards": emit_signal("addTime_rewarded")
		"daily_bonus": emit_signal("daily_bonus_doubled")
		"chest": emit_signal("chest_doubled")
		"ad_hole": emit_signal("ad_hole_rewarded")
		"ad_undo_in_game": emit_signal("ad_undo_in_game_rewarded")
		"ad_unscrew_in_game": emit_signal("ad_unscrew_in_game_rewarded")
		"ad_addTime_in_game": emit_signal("ad_addTime_in_game_rewarded")
		"ad_addTime_on_timeout": emit_signal("ad_addTime_on_timeout_rewarded")
		"ad_unscrew_on_no_hole_timeout": emit_signal("ad_unscrew_on_no_hole_timeout_rewarded")

# --- INTERSTITIAL LOGIC (THREAD SAFE) ---

func _load_interstitial():
	if !app_is_stable:
		get_tree().create_timer(2.0).timeout.connect(_load_interstitial)
		return
	
	if _interstitial_ad:
		_interstitial_ad.destroy()
		_interstitial_ad = null
		
	var callback = InterstitialAdLoadCallback.new()
	active_callbacks.append(callback)
	
	# SUCCESS
	callback.on_ad_loaded = func(ad : InterstitialAd):
		# CRITICAL FIX: Defer
		call_deferred("_safe_on_interstitial_loaded", ad, callback)
	
	# FAILURE
	callback.on_ad_failed_to_load = func(error: LoadAdError):
		print("Interstitial Failed: " + error.message)
		# CRITICAL FIX: Defer
		call_deferred("_safe_on_interstitial_failed", callback)
	
	InterstitialAdLoader.new().load(INTERSTITIAL_ID, AdRequest.new(), callback)

# SAFE: Runs on Main Thread
func _safe_on_interstitial_loaded(ad, callback):
	print("Interstitial Loaded (Safe)")
	_interstitial_ad = ad
	active_callbacks.erase(callback)
	retry_attempts.erase("interstitial")
	
	var cb = FullScreenContentCallback.new()
	
	cb.on_ad_showed_full_screen_content = func():
		call_deferred("_safe_on_ad_showed") # Reusing the helper from Rewarded
		
	cb.on_ad_dismissed_full_screen_content = func():
		call_deferred("_safe_on_interstitial_closed")
		sessionData.adNumInSession+=1
		Analytics.log_event("interstitialSeen",{"adNumInSession":sessionData.adNumInSession})
		
	@warning_ignore("unused_parameter")
	cb.on_ad_failed_to_show_full_screen_content = func(err):
		call_deferred("_safe_on_interstitial_closed")
		
	_interstitial_ad.full_screen_content_callback = cb

# SAFE: Runs on Main Thread
func _safe_on_interstitial_failed(callback):
	active_callbacks.erase(callback)
	
	var current_count = retry_attempts.get("interstitial", 0)
	var retryTime = min(pow(2, current_count), 60)
	retry_attempts["interstitial"] = current_count + 1
	
	var retry = create_tween()
	retry.tween_interval(retryTime)
	retry.tween_callback(func(): _load_interstitial())

# SAFE: Runs on Main Thread
func _safe_on_interstitial_closed():
	get_tree().paused = false
	_mute_all_audio(false)
	_interstitial_ad=null
	emit_signal("interstitial_closed")
	_load_interstitial()

func show_interstitial():
	if noAds:
		emit_signal("interstitial_closed")
		return
	
	if _interstitial_ad:
		Analytics.log_ad_interstitial("betweenScenes", "AdMob")
		_interstitial_ad.show()
	else:
		_interstitial_ad=null
		# CRITICAL FIX: Ensure signal is deferred even here, just in case
		call_deferred("emit_signal", "interstitial_closed")
		
		if is_device_connected():
			Analytics.log_ad_load_fail_interstitial("betweenScenes", "AdMob", "no_fill")
		else:
			Analytics.log_ad_load_fail_interstitial("betweenScenes", "AdMob", "no_internet")
		
		_load_interstitial()


# --- HELPERS ---

func _mute_all_audio(mute: bool):
	AudioServer.set_bus_mute(0, mute)
	if AudioServer.bus_count > 1: AudioServer.set_bus_mute(1, mute)
	if AudioServer.bus_count > 2: AudioServer.set_bus_mute(2, mute)

func _handle_ad_failure(reward_type):
	var tutorial_node
	var label
	if get_node_or_null("/root/GameArea") != null:
		tutorial_node = $"/root/GameArea/forTutorial"
		label = $"/root/GameArea/forTutorial/label"
	elif get_node_or_null("/root/beforeGame") != null:
		tutorial_node = $"/root/beforeGame/dailyRewards/forAdsDenied"
		label = $"/root/beforeGame/dailyRewards/forAdsDenied/label"
	else:
		return
		
	if tutorial_node:
		tutorial_node.visible = true
		tutorial_node.modulate = Color(1,1,1,1)
		tutorial_node.self_modulate.a = 1
		
		if is_device_connected():
			label.text = "No ads available\nTry again later!"
			Analytics.log_ad_load_fail(reward_type, "AdMob", "no_fill")
		else:
			label.text = "No internet connection"
			Analytics.log_ad_load_fail(reward_type, "AdMob", "no_internet")

		$"/root/GlobalSounds/invalid".volume_db = 24 + Globals.increase_in_sound_volume
		$"/root/GlobalSounds/invalid".play()

		var tween = create_tween().bind_node(tutorial_node)
		tween.set_parallel(true)
		tween.set_ease(Tween.EASE_IN)
		tween.set_trans(Tween.TRANS_SINE)
		tween.tween_property(tutorial_node, "modulate", Color(1,1,1,0), 2)
		tween.tween_callback(func():
			if tutorial_node:
				tutorial_node.visible = false).set_delay(2)

func is_device_connected() -> bool:
	var ip_list = IP.get_local_addresses()
	for ip in ip_list:
		if ip == "127.0.0.1" or ip == "::1" or ip == "0:0:0:0:0:0:0:1":
			continue
		if ip.begins_with("169.254."):
			continue
		return true
	return false

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		get_tree().paused = false
		AudioServer.set_bus_mute(0, false)
		
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		get_tree().paused = true
		AudioServer.set_bus_mute(0, true)
		if AudioServer.bus_count > 1: AudioServer.set_bus_mute(1, true)
		if AudioServer.bus_count > 2: AudioServer.set_bus_mute(2, true)
		app_is_stable=false
		
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		# IMPORTANT: wait for GL to be ready
		call_deferred("on_focus_in")
		call_deferred("_start_loading_ads")

func on_focus_in():
	await get_tree().process_frame
	get_tree().paused = false
	
	AudioServer.set_bus_mute(0, false)
	if AudioServer.bus_count > 1: AudioServer.set_bus_mute(1, false)
	if AudioServer.bus_count > 2: AudioServer.set_bus_mute(2, false)
	app_is_stable=true
	
