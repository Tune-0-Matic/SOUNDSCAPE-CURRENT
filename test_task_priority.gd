extends SceneTree
## BUG-006: with a big library, a double-clicked track never started and the window then froze.
## After a scan, long background jobs (the metadata refresh and the spectral key queue, one pass
## over every track each) sit on WorkerThreadPool's LOW-priority threads -- 2 of 8 at Godot's
## default 0.3 ratio -- and anything else submitted at low priority queues behind them for
## minutes. This holds every low-priority thread with such jobs, then checks:
##   1. AudioEngine.load_on still delivers track_ready within LIMIT seconds
##   2. player.gd's config save still finishes within LIMIT seconds; it is polled, never waited
##      on, so a save stuck in the queue fails this test instead of hanging it
## The player scene is instantiated but never enters the tree (no _ready), and the config goes
## to user://task_priority_test, so no real library.cfg is touched.
## Exit codes: 0 PASS, 1 FAIL.
##   godot --headless --path . --script res://test_task_priority.gd

const DIR := "user://task_priority_test"
const LIMIT := 3.0

func _initialize() -> void:
	var dir := ProjectSettings.globalize_path(DIR)
	DirAccess.make_dir_recursive_absolute(dir)
	var ok := true

	# a one-second WAV to load; Godot writes it, so no ffmpeg is needed
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 44100
	var pcm := PackedByteArray()
	pcm.resize(44100 * 2)
	wav.data = pcm
	var wav_path := dir.path_join("silence.wav")
	wav.save_to_wav(wav_path)

	# every low-priority thread busy (more jobs than threads, so the extra ones queue too)
	var stop := [false]
	var busy: Array[int] = []
	for k in OS.get_processor_count():
		busy.append(WorkerThreadPool.add_task(func() -> void:
			while not stop[0]:
				OS.delay_msec(10)))
	await create_timer(0.3).timeout

	# 1. a track load still lands
	var engine := AudioEngine.new()
	root.add_child(engine)
	var got := []
	engine.track_ready.connect(func(path: String, _s: AudioStream, _m: Dictionary, _d: int) -> void:
		got.append(path))
	var t0 := Time.get_ticks_msec()
	engine.load_on(0, wav_path)
	while got.is_empty() and Time.get_ticks_msec() - t0 < LIMIT * 1000.0:
		await process_frame
	var loaded: bool = got == [wav_path]
	ok = ok and loaded
	print("1. load_on with the low-priority threads busy: track_ready %s after %d ms (limit %.0f s): %s" % [
		"arrived" if loaded else "NOT arrived", Time.get_ticks_msec() - t0, LIMIT, loaded])

	# 2. a config save still finishes
	var player: Node = load("res://player.tscn").instantiate()   # never enters the tree: no _ready
	player._cfg = DIR.path_join("library.cfg")
	var cfg := ConfigFile.new()
	cfg.set_value("library", "sort", 1)
	var t1 := Time.get_ticks_msec()
	player._write_cfg_async(cfg)
	var task: int = player._cfg_task
	while not WorkerThreadPool.is_task_completed(task) and Time.get_ticks_msec() - t1 < LIMIT * 1000.0:
		await process_frame
	var saved: bool = WorkerThreadPool.is_task_completed(task) and FileAccess.file_exists(dir.path_join("library.cfg"))
	ok = ok and saved
	print("2. config save with the low-priority threads busy: %s after %d ms (limit %.0f s): %s" % [
		"written" if saved else "NOT written", Time.get_ticks_msec() - t1, LIMIT, saved])

	# the busy jobs end now, so a save or load still queued gets a thread; join both before
	# freeing anything they point at
	stop[0] = true
	for id in busy:
		WorkerThreadPool.wait_for_task_completion(id)
	WorkerThreadPool.wait_for_task_completion(task)
	engine.shutdown()
	await process_frame   # a load that finished during shutdown() has a deferred _deliver queued
	engine.free()
	player.free()
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	DirAccess.remove_absolute(dir)
	print("RESULT ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
