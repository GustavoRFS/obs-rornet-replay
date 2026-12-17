obs = obslua

local VIDEO_SOURCE_NAME = "Cortes Rornet - Video Surpresa"
local HOTKEY_ID = nil
local video_path = ""
local active_scene_source = nil
local active_video_source = nil
local active_video_item = nil
local timer_running = false

local function default_video_path()
	local path = script_path()
	local dir = path:match("^(.*[/\\])") or ""
	return dir .. "video.mp4"
end

function script_description()
	return "Salva o replay buffer do OBS e, com 10% de chance, exibe video.mp4 por 1 segundo. Configure o replay buffer do OBS para 30 segundos."
end

function script_defaults(settings)
	obs.obs_data_set_default_string(settings, "video_path", default_video_path())
end

function script_properties()
	local props = obs.obs_properties_create()
	obs.obs_properties_add_path(
		props,
		"video_path",
		"Arquivo de vídeo surpresa",
		obs.OBS_PATH_FILE,
		"Vídeos (*.mp4);;Todos os arquivos (*.*)",
		video_path ~= "" and video_path or default_video_path()
	)
	return props
end

function script_update(settings)
	video_path = obs.obs_data_get_string(settings, "video_path")
end

local function release_playback_refs()
	if active_video_item ~= nil then
		obs.obs_sceneitem_release(active_video_item)
		active_video_item = nil
	end
	if active_video_source ~= nil then
		obs.obs_source_release(active_video_source)
		active_video_source = nil
	end
	if active_scene_source ~= nil then
		obs.obs_source_release(active_scene_source)
		active_scene_source = nil
	end
end

local function stop_surprise_video()
	if active_video_item ~= nil then
		obs.obs_sceneitem_set_visible(active_video_item, false)
	end
	if active_video_source ~= nil then
		obs.obs_source_media_stop(active_video_source)
	end
	release_playback_refs()
	timer_running = false
	obs.remove_current_callback()
end

local function find_video_item(scene)
	local items = obs.obs_scene_enum_items(scene)
	if items == nil then
		return nil
	end

	local found = nil
	for _, item in ipairs(items) do
		local item_source = obs.obs_sceneitem_get_source(item)
		if item_source ~= nil then
			local same_source = obs.obs_source_get_name(item_source) == VIDEO_SOURCE_NAME
			if same_source then
				found = item
				obs.obs_sceneitem_addref(found)
				break
			end
		end
	end
	obs.sceneitem_list_release(items)
	return found
end

local function play_surprise_video()
	local file = video_path ~= "" and io.open(video_path, "rb") or nil
	if file == nil then
		obs.script_log(obs.LOG_WARNING, "video.mp4 não encontrado. Selecione o arquivo nas propriedades do script.")
		return
	end
	file:close()

	if timer_running then
		obs.timer_remove(stop_surprise_video)
		if active_video_item ~= nil then
			obs.obs_sceneitem_set_visible(active_video_item, false)
		end
		if active_video_source ~= nil then
			obs.obs_source_media_stop(active_video_source)
		end
		release_playback_refs()
		timer_running = false
	end

	local scene_source = obs.obs_frontend_get_current_scene()
	if scene_source == nil then
		obs.script_log(obs.LOG_WARNING, "Não há cena ativa para exibir o vídeo surpresa.")
		return
	end

	local scene = obs.obs_scene_from_source(scene_source)
	if scene == nil then
		obs.obs_source_release(scene_source)
		obs.script_log(obs.LOG_WARNING, "Não foi possível obter a cena ativa do OBS.")
		return
	end

	local source = obs.obs_get_source_by_name(VIDEO_SOURCE_NAME)
	if source == nil then
		local settings = obs.obs_data_create()
		obs.obs_data_set_string(settings, "local_file", video_path)
		obs.obs_data_set_bool(settings, "is_local_file", true)
		obs.obs_data_set_bool(settings, "looping", false)
		obs.obs_data_set_bool(settings, "restart_on_activate", true)
		obs.obs_data_set_bool(settings, "close_when_inactive", false)
		source = obs.obs_source_create("ffmpeg_source", VIDEO_SOURCE_NAME, settings, nil)
		obs.obs_data_release(settings)
	else
		local settings = obs.obs_source_get_settings(source)
		obs.obs_data_set_string(settings, "local_file", video_path)
		obs.obs_data_set_bool(settings, "is_local_file", true)
		obs.obs_data_set_bool(settings, "looping", false)
		obs.obs_data_set_bool(settings, "restart_on_activate", true)
		obs.obs_data_set_bool(settings, "close_when_inactive", false)
		obs.obs_source_update(source, settings)
		obs.obs_data_release(settings)
	end

	if source == nil then
		obs.obs_source_release(scene_source)
		obs.script_log(obs.LOG_ERROR, "Não foi possível criar a fonte de mídia para video.mp4.")
		return
	end

	local item = find_video_item(scene)
	if item == nil then
		item = obs.obs_scene_add(scene, source)
	end
	if item == nil then
		obs.obs_source_release(source)
		obs.obs_source_release(scene_source)
		obs.script_log(obs.LOG_ERROR, "Não foi possível adicionar o vídeo à cena ativa.")
		return
	end

	-- Ajusta a fonte para preencher a tela da transmissão.
	local bounds = obs.vec2()
	bounds.x = obs.obs_source_get_width(scene_source)
	bounds.y = obs.obs_source_get_height(scene_source)
	if bounds.x > 0 and bounds.y > 0 then
		obs.obs_sceneitem_set_bounds_type(item, obs.OBS_BOUNDS_STRETCH)
		obs.obs_sceneitem_set_bounds(item, bounds)
		local pos = obs.vec2()
		pos.x = 0
		pos.y = 0
		obs.obs_sceneitem_set_pos(item, pos)
	end
	obs.obs_sceneitem_set_order(item, obs.OBS_ORDER_MOVE_TOP)
	obs.obs_sceneitem_set_visible(item, false)
	obs.obs_source_media_stop(source)
	obs.obs_source_media_restart(source)
	obs.obs_sceneitem_set_visible(item, true)

	-- Mantém referências até o timer ocultar e parar o vídeo.
	active_scene_source = scene_source
	active_video_source = source
	active_video_item = item
	if timer_running then
		obs.timer_remove(stop_surprise_video)
	end
	timer_running = true
	obs.timer_add(stop_surprise_video, 1000)
end

local function replay_hotkey(pressed)
	if not pressed then
		return
	end

	if not obs.obs_frontend_replay_buffer_active() then
		obs.script_log(obs.LOG_WARNING, "Replay Buffer está desligado. Ative-o no OBS antes de usar o atalho.")
		return
	end

	obs.obs_frontend_replay_buffer_save()
	if math.random(1, 100) <= 10 then
		play_surprise_video()
	end
end

function script_load(settings)
	math.randomseed(os.time() + math.floor(os.clock() * 1000000))
	HOTKEY_ID = obs.obs_hotkey_register_frontend(
		"cortes_rornet.save_replay_and_roll_video",
		"Cortes Rornet: salvar replay e sortear vídeo",
		replay_hotkey
	)
	local hotkey = obs.obs_data_get_array(settings, "cortes_rornet_hotkey")
	obs.obs_hotkey_load(HOTKEY_ID, hotkey)
	obs.obs_data_array_release(hotkey)
end

function script_save(settings)
	if HOTKEY_ID ~= nil then
		local hotkey = obs.obs_hotkey_save(HOTKEY_ID)
		obs.obs_data_set_array(settings, "cortes_rornet_hotkey", hotkey)
		obs.obs_data_array_release(hotkey)
	end
end

function script_unload()
	if timer_running then
		obs.timer_remove(stop_surprise_video)
		timer_running = false
	end
	if active_video_source ~= nil then
		obs.obs_sceneitem_set_visible(active_video_item, false)
		obs.obs_source_media_stop(active_video_source)
	end
	release_playback_refs()
	if HOTKEY_ID ~= nil then
		obs.obs_hotkey_unregister(HOTKEY_ID)
		HOTKEY_ID = nil
	end
end
