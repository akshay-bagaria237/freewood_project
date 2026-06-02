extends Node

var show_daily_reward=false
var show_free_chest=false
var show_new_mode=false
var show_new_theme=false
var show_first_free_mode=false
var show_tool_rewards=false
var text_shown_on_previous_win=false
var adNumInSession:int=0
var leaveReminderShown=false
var sessionStartTime=Time.get_unix_time_from_system()
var sessionEndTime=Time.get_unix_time_from_system()
var mode_texture=preload("res://photos/screens/unlockStages.png")
var theme_texture=preload("res://photos/screens/unlockThemes.png")
var daily_reward_texture=preload("res://photos/screens/dailyRewardsLogo.png")
var chest_texture=preload("res://photos/screens/freeChestSmall.png")
var stagePrices=[0,2500,0,0,1000,0]
var themePrices=[0,500,1500,800,1200,200,3000,2000]

func show_text_on_win():
	print("text_shown_on_previous_win",text_shown_on_previous_win)
	var show_text=""
	var show_button_name=""
	var show_button_texture=null
	var show_button=false
	
	print(find_available_stage())
	print(find_available_theme())
	var level=Globals.levelNum[Globals.LevelType]
	if level<=12 and Globals.LevelType==0:
		if (level in [5,8,10,11]) :
			show_text="Unlock SPLIT PLAY : (" +str(level)+"/12)"
	elif show_daily_reward:
		show_text="Daily Rewards available"
		show_button_texture=daily_reward_texture
		show_button_name="Daily\nRewards"
		show_button=true
		show_daily_reward=false
	elif show_free_chest:
		show_text="Free Chest ready" 
		show_button_texture=chest_texture
		show_button_name="Chest"
		show_button=true
		show_free_chest=false
	elif text_shown_on_previous_win:
		Analytics.log_winlose_text(false,true,"","",false)
		text_shown_on_previous_win=false
		pass
	elif show_new_mode and level>10:
		var stage_num=find_available_stage()
		if stage_num!=0:
			show_text=Globals.stageNames[stage_num]+" mode available" #also show small mode button in corner 
			show_button_texture=mode_texture
			show_button_name="Mode"
			show_button=true
			show_new_mode=false
		else:
			show_new_mode=false
			show_text="Try a different mode?"
			show_button_texture=mode_texture
			show_button_name="Mode"
			show_button=true
	elif show_new_theme:
		var theme_num=find_available_theme()
		if theme_num!=0:
			show_text=Globals.themeNames[theme_num]+" theme available" #also show small mode button in corner
			show_button_texture=theme_texture
			show_button_name="Theme"
			show_button=true 
			show_new_theme=false
		else:
			show_new_theme=false
			show_button_texture=theme_texture
			show_button_name="Theme"
			show_button=true 
			show_text="Try a different theme?"
	elif level%5==1 and level>10:
		var stage_num=find_available_stage()
		if stage_num==0:
			var lowestStagePrice=999999
			var lowestStage=0
			for i in len(stagePrices):
				if stagePrices[i]<lowestStagePrice and !Globals.levelUnlocked[i] and stagePrices[i]!=0 :
					lowestStagePrice=stagePrices[i]
					lowestStage=i
			if lowestStage!=0 :
				if Globals.coinNum[1]/lowestStagePrice>0.75:
					show_text=Globals.stageNames[lowestStage]+": gold coins (" + str(Globals.coinNum[10])+"/"+str(stagePrices[lowestStage])+")"
					show_button_texture=mode_texture
					show_button_name="Mode"
					show_button=true
				else:
					show_text="Switch mode for fresh feel"
					show_button_texture=mode_texture
					show_button_name="Mode"
					show_button=true
			else:
				show_text="Switch mode for fresh feel"
				show_button_texture=mode_texture
				show_button_name="Mode"
				show_button=true
		else:
			show_text=Globals.stageNames[stage_num]+" mode available" 
			show_button_texture=mode_texture
			show_button_name="Mode"
			show_button=true
			show_new_mode=false
	elif level%5==3:
		var theme_num=find_available_theme()
		if theme_num==0:
			var lowestThemePrice=999999
			var lowestTheme=0
			for i in len(themePrices):
				if themePrices[i]<lowestThemePrice and !Globals.fontUnlocked[i] and themePrices[i]!=0 :
					lowestThemePrice=themePrices[i]
					lowestTheme=i
			if lowestTheme!=0:
				if Globals.coinNum[1]/lowestThemePrice>0.75 :
					show_text=Globals.themeNames[lowestTheme]+": gold coins (" + str(Globals.coinNum[10])+"/"+str(themePrices[lowestTheme])+")"
					show_button_texture=theme_texture
					show_button_name="Theme"
					show_button=true 
				else:
					show_text="Choose how the game looks"
					show_button_texture=theme_texture
					show_button_name="Theme"
					show_button=true
			else:
				show_text="Choose how the game looks"
				show_button_texture=theme_texture
				show_button_name="Theme"
				show_button=true
		else:
			show_text=Globals.themeNames[theme_num]+" theme available" #also show small mode button in corner 
			show_button_texture=theme_texture
			show_button_name="Theme"
			show_button=true 
			show_new_theme=false
	elif level%5==4:
		show_text="Try a different mode?"
		show_button_texture=mode_texture
		show_button_name="Mode"
		show_button=true
		
	print("show_text",show_text)
	if show_text=="":
		Analytics.log_winlose_text(false,false,"","",false)
		text_shown_on_previous_win=false
	else:
		Analytics.log_winlose_text(true,false,show_text,show_button_name,show_button)
		text_shown_on_previous_win=true
	if $"/root/GameArea/winLose/forWin":
		$"/root/GameArea/winLose/forWin/motivationText".text=show_text
		$"/root/GameArea/winLose/forWin/extraButton".texture_normal=show_button_texture
		$"/root/GameArea/winLose/forWin/extraButton/Label".text=show_button_name
		$"/root/GameArea/winLose/forWin/extraButton".visible=show_button
	

func session_start_func():
	await get_tree().process_frame
	print("session_start_func ",Globals.collected,Globals.chestCollected)
	show_new_mode = false
	show_new_theme = false
	show_daily_reward = false
	show_free_chest = false
	
	for i in len(stagePrices):
		if stagePrices[i]<Globals.coinNum[1] and !Globals.levelUnlocked[i] and stagePrices[i]!=0 :
			show_new_mode=true
	for i in len(themePrices):
		if themePrices[i]<Globals.coinNum[1] and !Globals.fontUnlocked[i] and themePrices[i]!=0:
			show_new_theme=true
	
	sessionStartTime=Time.get_unix_time_from_system()
	adNumInSession=0
	leaveReminderShown=false
	
	if !Globals.collected and (Globals.LevelType!=0 or Globals.levelNum[0]>5):
		show_daily_reward=true
	if !Globals.chestCollected and (Globals.LevelType!=0 or Globals.levelNum[0]>5):
		show_free_chest=true

func find_available_stage():
	var stage_num=0
	for i in len(stagePrices):
		if stagePrices[i]<Globals.coinNum[1] and !Globals.levelUnlocked[i] and stagePrices[i]!=0 :
			stage_num=i
	return stage_num

func find_available_theme():
	var theme_num=0
	for i in len(themePrices):
		if themePrices[i]<Globals.coinNum[1] and !Globals.fontUnlocked[i] and themePrices[i]!=0 :
			theme_num=i
	return theme_num
