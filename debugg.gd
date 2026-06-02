#extends Node
#
## Path to the node whose scale is being modified
#const TARGET_NODE_PATH := "World/Parent/MyChild" # <-- set this
#
## detection thresholds
#const SAMPLE_FRAMES := 6         # how many frames to confirm change is ongoing
#const WAIT_FRAMES_AFTER_TOGGLE := 6
#
#var _target: Node2D = null
#var _watching := false
#var _last_scale := Vector2.ONE
#var _change_count := 0
#
#func _ready():
	#if not has_node(TARGET_NODE_PATH):
		#print("[scale_finder] TARGET NODE NOT FOUND:", TARGET_NODE_PATH)
		#return
	#_target = get_node(TARGET_NODE_PATH)
	#_last_scale = _target.scale
	#_watch_for_change()
#
#func _watch_for_change():
	#_watching = true
	#set_process(true)
	#print("[scale_finder] watching", _target.get_path(), "starting scale:", _last_scale)
#
#func _process(_delta):
	#if not _watching:
		#return
	#var s = _target.scale
	#if s != _last_scale:
		#_change_count += 1
		#_last_scale = s
		## confirm it changes a few frames (avoid one-off)
		#if _change_count >= SAMPLE_FRAMES:
			#print("[scale_finder] confirmed repeated scale change. starting candidate scan...")
			#_watching = false
			#set_process(false)
			#call_deferred("_collect_and_scan_candidates")
	#else:
		#_change_count = 0
#
## collect likely candidates: AnimationPlayers, Tweens, nodes with scripts
#func _collect_and_scan_candidates():
	#var root = get_tree().get_root()
	#var candidates := []
	#_add_candidates_recursive(root, candidates)
	#print("[scale_finder] candidates found:", candidates.size())
	## run binary narrowing
	#var culprit = _binary_find(candidates)
	#if culprit.size() == 0:
		#print("[scale_finder] no single culprit found — multiple nodes may be involved.")
	#else:
		#print("[scale_finder] POSSIBLE CULPRIT(S):")
		#for c in culprit:
			#print("   -", c.get_path(), "type:", c.get_class(), "has_script:", c.get_script() != null)
	## re-enable everything (safety)
	#_enable_nodes(candidates, true)
	#print("[scale_finder] done. Inspect printed nodes / open AnimationPlayers & scripts.")
	## resume watching if you want
	## _watch_for_change()
#
#func _add_candidates_recursive(node: Node, arr: Array):
	## ignore ourselves
	#if node == self:
		#for child in node.get_children():
			#_add_candidates_recursive(child, arr)
		#return
	## pick candidates of interest
	#if node is AnimationPlayer or node is Tween or node.get_script() != null:
		#arr.append(node)
	## recurse
	#for child in node.get_children():
		#if child is Node:
			#_add_candidates_recursive(child, arr)
#
## Binary-search style elimination: disable half, test if scale still changes
#func _binary_find(nodes: Array) -> Array:
	#if nodes.size() == 0:
		#return []
	## normalize: enable all first
	#_enable_nodes(nodes, true)
	## If disabling none still stops changes, nothing to do
	#if not _does_scale_change_with(nodes):
		## maybe global system caused it; return empty
		#return []
	#return _binary_find_recursive(nodes)
#
#func _binary_find_recursive(nodes: Array) -> Array:
	#if nodes.size() <= 2:
		## final test: individually test each node
		#var results := []
		#for n in nodes:
			#_enable_nodes(nodes, true) # enable all
			#_enable_nodes([n], false)  # disable this one
			#if not _does_scale_change_with(nodes):
				#results.append(n)
			## re-enable it for next test
			#_enable_nodes([n], true)
		#return results
	## split
	#var mid = int(nodes.size() / 2)
	#var left = nodes.slice(0, mid)
	#var right = nodes.slice(mid, nodes.size())
	## test left disabled
	#_enable_nodes(nodes, true)
	#_enable_nodes(left, false)
	#if not _does_scale_change_with(nodes):
		## disabling left stopped the change => culprit in left
		#_enable_nodes(left, true)
		#return _binary_find_recursive(left)
	#else:
		## culprit in right
		#_enable_nodes(left, true) # re-enable left
		#_enable_nodes(right, false)
		#if not _does_scale_change_with(nodes):
			#_enable_nodes(right, true)
			#return _binary_find_recursive(right)
		## neither half isolated it — maybe multiple nodes required; return both halves fallback
		#_enable_nodes(nodes, true)
		#return nodes
#
## helper: enable/disable nodes (AnimationPlayer -> stop/play control, Tween -> kill, scripts -> set process_mode)
#func _enable_nodes(nodes: Array, enable: bool) -> void:
	#for n in nodes:
		## AnimationPlayer: stop when disabling, restore when enabling (we just call stop to be safe)
		#if n is AnimationPlayer:
			#if enable:
				## cannot reliably restart previous animation; we leave as-is
				#pass
			#else:
				#n.stop()
		## Tween: stop/kill the tweens when disabling
		#elif n is Tween:
			#if not enable:
				#n.kill() # stops active tweens
		## scripts: disable processing (process & physics)
		#if n.get_script() != null:
			#if enable:
				#n.set_process(true)
				#n.set_physics_process(true)
			#else:
				#n.set_process(false)
				#n.set_physics_process(false)
		## also set pause_mode so child nodes may be affected
		#if not enable:
			#n.pause_mode = Node.PAUSE_MODE_STOP
		#else:
			#n.pause_mode = Node.PAUSE_MODE_INHERIT
#
	## wait a few frames so changes take effect
	#for i in range(WAIT_FRAMES_AFTER_TOGGLE):
		#Engine.iterations_per_second # quick no-op
		#await(get_tree(), "physics_frame")
#
## helper: test whether scale still changes over SAMPLE_FRAMES with current state (called after toggles)
#func _does_scale_change_with(nodes: Array) -> bool:
	## sample a few frames
	#var last = _target.scale
	#for i in range(SAMPLE_FRAMES):
		#await(get_tree(), "physics_frame")
		#var s = _target.scale
		#if s != last:
			#return true
		#last = s
	#return false
