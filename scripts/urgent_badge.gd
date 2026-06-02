extends Node

var stagePrices=[0,2500,0,0,1000,0]
var themePrices=[0,200,500,800,1200,1500,2000,3000]
var nextStagePrice
var nextThemePrice
var nextCoinNumForStore=50
var stageBadgeShownTime
var themeBadgeShownTime
var storeBadgeShownTime
var stageUrgentNotShown=false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !FileAccess.file_exists("user://urgent_badge_data.save"):
		nextStagePrice=0
		nextThemePrice=0
		stageBadgeShownTime=Time.get_unix_time_from_system()
		themeBadgeShownTime=Time.get_unix_time_from_system()
		storeBadgeShownTime=Time.get_unix_time_from_system()
		stageUrgentNotShown=true
		save_player_data()
	else:
		load_player_data()


func save_player_data():
	var data = {
		"nextStagePrice":nextStagePrice,
		"nextThemePrice":nextThemePrice,
		"stageBadgeShownTime":stageBadgeShownTime,
		"themeBadgeShownTime":themeBadgeShownTime,
		"storeBadgeShownTime":storeBadgeShownTime,
		"stageUrgentNotShown":stageUrgentNotShown
	}
	var file = FileAccess.open("user://urgent_badge_data.save", FileAccess.WRITE)
	file.store_line(JSON.stringify(data))
	file.close()

func load_player_data():
	if FileAccess.file_exists("user://urgent_badge_data.save"):
		var file = FileAccess.open("user://urgent_badge_data.save", FileAccess.READ)
		var data = file.get_as_text()
		file.close()
		var json=JSON.new()
		@warning_ignore("unused_variable")
		var parse_data =json.parse(data)
		var read_data =json.data
		print(read_data)
		stageBadgeShownTime = read_data["stageBadgeShownTime"]
		themeBadgeShownTime = read_data["themeBadgeShownTime"]
		nextStagePrice=read_data["nextStagePrice"]
		nextThemePrice=read_data["nextThemePrice"]
		storeBadgeShownTime=read_data["storeBadgeShownTime"]
		if "stageUrgentNotShown" in read_data.keys():
			stageUrgentNotShown=read_data["stageUrgentNotShown"]

func show_badge():
	if Globals.LevelType==0 and Globals.levelNum[0]<=20:
		return
	
	var lowestStagePrice=100000
	var lowestThemePrice=100000
	for i in len(stagePrices):
		if stagePrices[i]<lowestStagePrice and !Globals.levelUnlocked[i] and stagePrices[i]!=0 :
			lowestStagePrice=stagePrices[i]
	for i in len(themePrices):
		if themePrices[i]<lowestThemePrice and !Globals.fontUnlocked[i] and themePrices[i]!=0:
			lowestThemePrice=themePrices[i]
	
	var badgeShown=false
	
	if stageUrgentNotShown:
		show_badge_stage()
		stageUrgentNotShown=false
		save_player_data()
		badgeShown=true
	
	if !Globals.collected:
		show_badge_daily_rewards()
		badgeShown=true
	
	if lowestStagePrice!=100000 and Globals.coinNum[1]>lowestStagePrice and !badgeShown:
		if nextStagePrice==lowestStagePrice:
			if Time.get_unix_time_from_system()-stageBadgeShownTime>60*60*24*2:
				show_badge_stage()
				badgeShown=true
		else:
			show_badge_stage()
			badgeShown=true
			nextStagePrice=lowestStagePrice
			save_player_data()
	
	if Globals.coinNum[0]>nextCoinNumForStore and !badgeShown and Globals.levelNum[0]>=12:
		if Time.get_unix_time_from_system()-storeBadgeShownTime>60*60*24*2:
			show_badge_store()
			badgeShown=true
	
	if lowestThemePrice!=100000 and !badgeShown and Globals.coinNum[1]>lowestThemePrice:
		if nextThemePrice==lowestThemePrice:
			if Time.get_unix_time_from_system()-themeBadgeShownTime>60*60*24*2:
				show_badge_theme(false)
				badgeShown=true
		else:
			show_badge_theme()
			nextThemePrice=lowestThemePrice
			save_player_data()
			badgeShown=true
	
			
func show_badge_stage(veryUrgent=true):
	if get_node_or_null("/root/beforeGame/buttonHBox/stage")!=null:
		$"/root/beforeGame/buttonHBox/stage".urgentVisible=true
		$"/root/beforeGame/buttonHBox/stage".veryUrgent=veryUrgent

func show_badge_theme(veryUrgent=true):
	if get_node_or_null("/root/beforeGame/buttonHBox/theme")!=null:
		$"/root/beforeGame/buttonHBox/theme".urgentVisible=true
		$"/root/beforeGame/buttonHBox/theme".veryUrgent=veryUrgent
	
func show_badge_store():
	if get_node_or_null("/root/beforeGame/Store")!=null:
		$"/root/beforeGame/Store/urgent".visible=true

func show_badge_daily_rewards():
	if get_node_or_null("/root/beforeGame/DailyRewardsLogo")!=null:
		$"/root/beforeGame/DailyRewardsLogo/urgent".visible=true
