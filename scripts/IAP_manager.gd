extends Node

# --- PRELOADS ---
const no_ads_texture = preload("res://photos/screens/noAdsWooden.png")
const gold_coins_1000_texture = preload("res://photos/storePhotos/128/newGoldHeap.png")
const gold_coins_2000_texture = preload("res://photos/storePhotos/128/newGoldBag.png")
const gold_coins_4000_texture = preload("res://photos/storePhotos/128/newGoldChest.png")
const gold_coins_8000_texture = preload("res://photos/storePhotos/128/newGoldChestTwo.png")
const purple_coins_100_texture = preload("res://photos/storePhotos/blueCoins.png")
const purple_coins_250_texture = preload("res://photos/storePhotos/128/purplePurse.png")
const purple_coins_500_texture = preload("res://photos/storePhotos/128/purpleChest.png")
const purple_coins_1000_texture = preload("res://photos/storePhotos/128/twoPurpleChest.png")
const no_timer_texture = preload("res://photos/screens/noTimerWooden.png")
const double_coins_texture = preload("res://photos/screens/doubleCoins.png")

# --- CONFIGURATION ---
const no_ads_id = "no_ads"
const gold_coins_1000_id = "gold_coins_1000"
const gold_coins_2000_id = "gold_coins_2000"
const gold_coins_4000_id = "gold_coins_4000"
const gold_coins_8000_id = "gold_coins_8000"
const purple_coins_100_id = "purple_coins_100"
const purple_coins_250_id = "purple_coins_250"
const purple_coins_500_id = "purple_coins_500"
const purple_coins_1000_id = "purple_coins_1000"
const no_timer_id = "no_timer"
const double_coins_id = "double_coins"

var product_types = {
	no_ads_id: "non_consumable",
	gold_coins_1000_id: "consumable",
	gold_coins_2000_id: "consumable",
	gold_coins_4000_id: "consumable",
	gold_coins_8000_id: "consumable",
	purple_coins_100_id: "consumable",
	purple_coins_250_id: "consumable",
	purple_coins_500_id: "consumable",
	purple_coins_1000_id: "consumable",
	no_timer_id: "non_consumable",
	double_coins_id: "non_consumable"
}

var product_received_text = {
	no_ads_id: "Ads removed forever!!!",
	gold_coins_1000_id: "1000 coins received!!!",
	gold_coins_2000_id: "2000 coins received!!!",
	gold_coins_4000_id: "4000 coins received!!!",
	gold_coins_8000_id: "8000 coins received!!!",
	purple_coins_100_id: "100 coins received!!!",
	purple_coins_250_id: "250 coins received!!!",
	purple_coins_500_id: "500 coins received!!!",
	purple_coins_1000_id: "1000 coins received!!!",
	no_timer_id: "no timers forever!!!",
	double_coins_id: "coins doubled forever!!!"
}

var product_received_texture = {
	no_ads_id: no_ads_texture,
	gold_coins_1000_id: gold_coins_1000_texture,
	gold_coins_2000_id: gold_coins_2000_texture,
	gold_coins_4000_id: gold_coins_4000_texture,
	gold_coins_8000_id: gold_coins_8000_texture,
	purple_coins_100_id: purple_coins_100_texture,
	purple_coins_250_id: purple_coins_250_texture,
	purple_coins_500_id: purple_coins_500_texture,
	purple_coins_1000_id: purple_coins_1000_texture,
	no_timer_id: no_timer_texture,
	double_coins_id: double_coins_texture
}

var product_prices={
	no_ads_id: 199,
	gold_coins_1000_id: 79,
	gold_coins_2000_id: 149,
	gold_coins_4000_id: 249,
	gold_coins_8000_id: 399,
	purple_coins_100_id: 99,
	purple_coins_250_id: 199,
	purple_coins_500_id: 349,
	purple_coins_1000_id: 599,
	no_timer_id: 249,
	double_coins_id: 299
}

# The Billing Object
var billing_client = null
var has_unread_success = false
var sku_selected = null

signal purchase_failed(error_message)

func _ready():
	call_deferred("_for_ready")


func _for_ready():
	billing_client = BillingClient.new()
	
	# DOC COMPLIANCE: Correct Signal Names
	billing_client.connected.connect(_on_connected)
	billing_client.connect_error.connect(_on_connect_error)
	billing_client.on_purchase_updated.connect(_on_purchases_updated) # Note: 'on_purchase_updated' per your doc
	billing_client.query_product_details_response.connect(_on_product_details_query_completed)
	billing_client.query_purchases_response.connect(_on_query_purchases_response)
	billing_client.consume_purchase_response.connect(_on_consume_purchase_response)
	billing_client.acknowledge_purchase_response.connect(_on_acknowledge_purchase_response)
	
	print("IAP: Starting Connection...")
	billing_client.start_connection()
	#else:
		#print("IAP: BillingClient class not found. Plugin enabled?")
# --- STEP 1: CONNECTION & QUERY ---

func _on_connected():
	print("IAP: Connected to Google Play")
	
	# DOC COMPLIANCE: query_product_details takes (Array, Type)
	var sku_list = product_types.keys()
	billing_client.query_product_details(sku_list, BillingClient.ProductType.INAPP)
	
	# DOC COMPLIANCE: query_purchases takes (Type)
	billing_client.query_purchases(BillingClient.ProductType.INAPP)

func _on_product_details_query_completed(query_result):
	if query_result.response_code == BillingClient.BillingResponseCode.OK:
		print("IAP: Product Details Loaded")
		# for available_product in query_result.product_details: print(available_product)
	else:
		print("IAP: Product Query Failed: ", query_result.debug_message)

func _on_connect_error(code, message):
	print("IAP: Connect Error: ", message, " Code: ", code)

# --- STEP 2: BUYING ---

func buy_product(product_id):
	if billing_client:
		print("IAP: Attempting purchase of: ", product_id)
		Analytics.log_iap_purchase_attempted(product_id)
		
		# DOC COMPLIANCE: purchase(id) returns a Dictionary
		var result = billing_client.purchase(product_id)
		
		if result.response_code != BillingClient.BillingResponseCode.OK:
			print("IAP: Purchase request failed: ", result.debug_message)
			_on_purchase_error(result.response_code, result.debug_message)

# --- STEP 3: HANDLING RESULTS ---

func _on_purchases_updated(result):
	if result.response_code == BillingClient.BillingResponseCode.OK:
		print("IAP: Purchases Updated")
		for purchase in result.purchases:
			_process_purchase(purchase)
	else:
		print("IAP: Purchase Update Error: ", result.debug_message)
		if result.response_code != 1: # 1 = User Cancelled
			_on_purchase_error(result.response_code, result.debug_message)

func _on_query_purchases_response(query_result):
	if query_result.response_code == BillingClient.BillingResponseCode.OK:
		print("IAP: Purchase Query Success")
		for purchase in query_result.purchases:
			_process_purchase(purchase)
	else:
		print("IAP: Query Purchases Failed: ", query_result.debug_message)

# --- PROCESSING ---

func _process_purchase(purchase):
	# DOC COMPLIANCE: purchase.product_ids is a PackedStringArray
	for product_id in purchase.product_ids:
		var status = purchase.purchase_state
		var token = purchase.purchase_token
		
		if status == BillingClient.PurchaseState.PURCHASED:
			# 1. APPLY LOGIC (Give Coins/Remove Ads)
			_apply_reward_logic(product_id)
			
			# 2. ACKNOWLEDGE or CONSUME
			if product_types.has(product_id) and product_types[product_id] == "consumable":
				Analytics.log_iap_purchase(product_id,product_prices[product_id],"INR")
				billing_client.consume_purchase(token)
				sku_selected = product_id # Remember for UI
			else:
				if not purchase.is_acknowledged:
					Analytics.log_iap_purchase(product_id,product_prices[product_id],"INR")
					billing_client.acknowledge_purchase(token)
					sku_selected = product_id # Remember for UI
				else:
					print("IAP: Permanent item restored: ", product_id)
					
		elif status == BillingClient.PurchaseState.PENDING:
			_handle_pending_purchase(product_id)

# --- CALLBACKS FOR CONSUME/ACKNOWLEDGE ---

func _on_consume_purchase_response(result):
	if result.response_code == BillingClient.BillingResponseCode.OK:
		print("IAP: Consume Success")
		# Now show the UI because the transaction is totally done
		if sku_selected: _show_success_ui(sku_selected)
	else:
		print("IAP: Consume Failed: ", result.debug_message)

func _on_acknowledge_purchase_response(result):
	if result.response_code == BillingClient.BillingResponseCode.OK:
		print("IAP: Acknowledge Success")
		# Now show the UI because the transaction is totally done
		if sku_selected: _show_success_ui(sku_selected)
	else:
		print("IAP: Acknowledge Failed: ", result.debug_message)

# --- LOGIC & UI HELPERS ---

func _handle_pending_purchase(sku):
	print("IAP: Pending: ", sku)
	Analytics.log_iap_purchase_pending(sku)
	sku_selected = sku
	
	if get_node_or_null("/root/store"):
		show_iap_pending_panel($"/root/store/iap_success", sku)
	elif get_node_or_null("/root/beforeGame"):
		show_iap_pending_panel($"/root/beforeGame/iap_success", sku)

func _apply_reward_logic(sku):
	if sku == no_ads_id: Globals.noAds = true
	elif sku == gold_coins_1000_id: Globals.coinNum[1] += 1000
	elif sku == gold_coins_2000_id: Globals.coinNum[1] += 2000
	elif sku == gold_coins_4000_id: Globals.coinNum[1] += 4000
	elif sku == gold_coins_8000_id: Globals.coinNum[1] += 8000
	elif sku == purple_coins_100_id: Globals.coinNum[0] += 100
	elif sku == purple_coins_250_id: Globals.coinNum[0] += 250
	elif sku == purple_coins_500_id: Globals.coinNum[0] += 500
	elif sku == purple_coins_1000_id: Globals.coinNum[0] += 1000
	elif sku == no_timer_id: Globals.noTimer = true
	elif sku == double_coins_id: Globals.coinMul = 2

func _show_success_ui(sku):
	print("IAP: Showing Success UI for ", sku)
	Analytics.log_iap_purchase_completed(sku)
	has_unread_success = true
	sku_selected = sku # Ensure it's set
	
	var ui_node = null
	if get_node_or_null("/root/store"):
		ui_node = $"/root/store/iap_success"
	elif get_node_or_null("/root/beforeGame"):
		ui_node = $"/root/beforeGame/iap_success"
		
	if ui_node:
		ui_node.get_node("Label2").text = product_received_text[sku]
		ui_node.get_node("product_image").texture = product_received_texture[sku]
		ui_node.get_node("product_image").scale = Vector2(1,1) * 128 / product_received_texture[sku].get_size().y
		Globals._panel_open_anim(ui_node)
		$"/root/GlobalSounds/winSound".play()
		Vibration.level_complete()
		Globals.emitParticles(Vector2(180,720), 600, 1200, 1.5, 0.4, 1, 80, true)

func _on_purchase_error(code, message):
	print("IAP Error: ", message, " Code: ", code)
	Analytics.log_iap_failed(message)
	
	if code != 1: # 1 is User Cancelled
		var fail_node = null
		if get_node_or_null("/root/store"):
			$"/root/store/iap_success".visible = false
			fail_node = $"/root/store/iap_failure"
		elif get_node_or_null("/root/beforeGame"):
			$"/root/beforeGame/iap_success".visible = false
			fail_node = $"/root/beforeGame/iap_failure"
		
		if fail_node:
			show_failed_text(fail_node)

	emit_signal("purchase_failed", message)

func show_iap_pending_panel(iap_pending_node, sku):
	iap_pending_node.get_node("Label").text = "Pending"
	iap_pending_node.get_node("Label2").text = "Might take some\ntime"
	iap_pending_node.get_node("claimButton").text = "OKAY"
	iap_pending_node.get_node("product_image").texture = product_received_texture[sku]
	iap_pending_node.get_node("product_image").scale = Vector2(1,1) * 128 / product_received_texture[sku].get_size().y
	Globals._panel_open_anim(iap_pending_node)
	Vibration.vibrate(70)

func show_failed_text(iap_failure_node):
	Globals._panel_open_anim(iap_failure_node)
	var tween =create_tween().bind_node(iap_failure_node)
	await tween.tween_interval(1 + Globals.openTime).finished
	if not is_instance_valid(iap_failure_node) or not iap_failure_node.is_inside_tree():
		return
	tween.tween_property(iap_failure_node, "modulate:a", 0, 2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	await tween.tween_interval(2).finished
	iap_failure_node.visible = false
	iap_failure_node.modulate.a = 1
