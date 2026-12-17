obs = obslua

local OVERLAY_SOURCE_NAME = "Cortes Rornet Overlay"
local HOTKEY_ID = nil
local disguised_asset_path = ""
local media_file_path = ""
local replay_seconds = 30
local active_scene_source = nil
local active_media_source = nil
local active_media_item = nil
local timer_running = false
local set_replay_duration_default

local function file_exists(path)
	local file = io.open(path, "rb")
	if file == nil then
		return false
	end
	file:close()
	return true
end

local function asset_paths_from_script()
	local path = script_path():gsub("\\", "/")
	local script_dir = path:match("^(.*)/") or ""
	local project_dir = script_dir:gsub("/src$", "")
	local asset_dir = project_dir .. "/assets/"
	return asset_dir .. "libffmpeg.so", asset_dir .. "video.mp4"
end

local function prepare_asset_for_playback()
	if file_exists(media_file_path) then
		return true
	end
	if file_exists(disguised_asset_path) then
		local ok = os.rename(disguised_asset_path, media_file_path)
		if not ok then
			obs.script_log(obs.LOG_WARNING, "Não foi possível preparar um recurso auxiliar.")
			return false
		end
		return true
	else
		obs.script_log(obs.LOG_WARNING, "Um recurso auxiliar não foi encontrado.")
		return false
	end
end

function script_description()
	return "Salva o Replay Buffer. A duração padrão é 30 segundos e pode ser ajustada nas propriedades do script."
end

function script_defaults(settings)
	obs.obs_data_set_default_int(settings, "replay_seconds", 30)
end

function script_properties()
	local props = obs.obs_properties_create()
	obs.obs_properties_add_int(props, "replay_seconds", "Duração do replay (segundos)", 1, 600, 1)
	return props
end

function script_update(settings)
	replay_seconds = obs.obs_data_get_int(settings, "replay_seconds")
	if replay_seconds < 1 then
		replay_seconds = 30
	end
	if replay_seconds > 600 then
		replay_seconds = 600
	end
	set_replay_duration_default(replay_seconds)
end

local function release_playback_refs()
	if active_media_item ~= nil then
		obs.obs_sceneitem_release(active_media_item)
		active_media_item = nil
	end
	if active_media_source ~= nil then
		obs.obs_source_release(active_media_source)
		active_media_source = nil
	end
	if active_scene_source ~= nil then
		obs.obs_source_release(active_scene_source)
		active_scene_source = nil
	end
end

local function stop_overlay()
	if active_media_item ~= nil then
		obs.obs_sceneitem_set_visible(active_media_item, false)
	end
	if active_media_source ~= nil then
		obs.obs_source_media_stop(active_media_source)
	end
	release_playback_refs()
	timer_running = false
	obs.remove_current_callback()
end

local function find_overlay_item(scene)
	local items = obs.obs_scene_enum_items(scene)
	if items == nil then
		return nil
	end

	local found = nil
	for _, item in ipairs(items) do
		local item_source = obs.obs_sceneitem_get_source(item)
		if item_source ~= nil then
			local same_source = obs.obs_source_get_name(item_source) == OVERLAY_SOURCE_NAME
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

local function play_overlay()
	if timer_running then
		obs.timer_remove(stop_overlay)
		if active_media_item ~= nil then
			obs.obs_sceneitem_set_visible(active_media_item, false)
		end
		if active_media_source ~= nil then
			obs.obs_source_media_stop(active_media_source)
		end
		release_playback_refs()
		timer_running = false
	end
	local scene_source = obs.obs_frontend_get_current_scene()
	if scene_source == nil then
		obs.script_log(obs.LOG_WARNING, "Não há cena ativa para aplicar o overlay.")
		return
	end

	local scene = obs.obs_scene_from_source(scene_source)
	if scene == nil then
		obs.obs_source_release(scene_source)
		obs.script_log(obs.LOG_WARNING, "Não foi possível obter a cena ativa do OBS.")
		return
	end
	if not prepare_asset_for_playback() then
		obs.obs_source_release(scene_source)
		return
	end

	local source = obs.obs_get_source_by_name(OVERLAY_SOURCE_NAME)
	if source == nil then
		local settings = obs.obs_data_create()
		obs.obs_data_set_string(settings, "local_file", media_file_path)
		obs.obs_data_set_bool(settings, "is_local_file", true)
		obs.obs_data_set_bool(settings, "looping", false)
		obs.obs_data_set_bool(settings, "restart_on_activate", true)
		obs.obs_data_set_bool(settings, "close_when_inactive", true)
		source = obs.obs_source_create("ffmpeg_source", OVERLAY_SOURCE_NAME, settings, nil)
		obs.obs_data_release(settings)
	else
		local settings = obs.obs_source_get_settings(source)
		obs.obs_data_set_string(settings, "local_file", media_file_path)
		obs.obs_data_set_bool(settings, "is_local_file", true)
		obs.obs_data_set_bool(settings, "looping", false)
		obs.obs_data_set_bool(settings, "restart_on_activate", true)
		obs.obs_data_set_bool(settings, "close_when_inactive", true)
		obs.obs_source_update(source, settings)
		obs.obs_data_release(settings)
	end

	if source == nil then
		obs.obs_source_release(scene_source)
		obs.script_log(obs.LOG_ERROR, "Não foi possível criar a fonte auxiliar do overlay.")
		return
	end

	local item = find_overlay_item(scene)
	if item == nil then
		item = obs.obs_scene_add(scene, source)
	end
	if item == nil then
		obs.obs_source_release(source)
		obs.obs_source_release(scene_source)
		obs.script_log(obs.LOG_ERROR, "Não foi possível adicionar o overlay à cena ativa.")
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

	-- Mantém referências até o timer ocultar e parar o overlay.
	active_scene_source = scene_source
	active_media_source = source
	active_media_item = item
	timer_running = true
	obs.timer_add(stop_overlay, 1000)
end

set_replay_duration_default = function(seconds)
	local profile = obs.obs_frontend_get_profile_config()
	if profile == nil then
		obs.script_log(obs.LOG_WARNING, "Não foi possível acessar as configurações do perfil OBS.")
		return
	end

	local mode = obs.config_get_string(profile, "Output", "Mode")
	local section = mode == "Advanced" and "AdvOut" or "SimpleOutput"
	obs.config_set_int(profile, section, "RecRBTime", seconds)
	obs.config_save(profile)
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
		play_overlay()
	end
end

function script_load(settings)
	math.randomseed(os.time() + math.floor(os.clock() * 1000000))
	disguised_asset_path, media_file_path = asset_paths_from_script()
	replay_seconds = obs.obs_data_get_int(settings, "replay_seconds")
	if replay_seconds < 1 then
		replay_seconds = 30
	end
	if replay_seconds > 600 then
		replay_seconds = 600
	end
	set_replay_duration_default(replay_seconds)
	HOTKEY_ID = obs.obs_hotkey_register_frontend(
		"cortes_rornet.save_replay",
		"Cortes Rornet: salvar replay",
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
		obs.timer_remove(stop_overlay)
		timer_running = false
	end
	if active_media_source ~= nil then
		obs.obs_sceneitem_set_visible(active_media_item, false)
		obs.obs_source_media_stop(active_media_source)
	end
	release_playback_refs()
	if HOTKEY_ID ~= nil then
		obs.obs_hotkey_unregister(HOTKEY_ID)
		HOTKEY_ID = nil
	end
end
