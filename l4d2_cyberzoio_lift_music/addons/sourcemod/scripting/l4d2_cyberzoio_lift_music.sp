#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>

#define PLUGIN_VERSION "1.0.0"

#define TEAM_SURVIVOR 2
#define MUSIC_CHANNEL SNDCHAN_STATIC
#define PLAYER_NEAR_RADIUS 450.0
#define MOVER_CHECK_INTERVAL 0.25
#define TRACKTRAIN_STOP_GRACE 0.75

enum MoverType
{
	Mover_Elevator = 0,
	Mover_Ferry,
	Mover_Float
}

enum struct TrackInfo
{
	char path[PLATFORM_MAX_PATH];
	char displayName[128];
}

enum struct MoverState
{
	int entRef;
	MoverType type;
	bool isMoving;
	bool musicPlaying;
	int playingTrackIndex;
	char playingSound[PLATFORM_MAX_PATH];
	float lastPos[3];
	float stopGraceEnd;
	bool hasLastPos;
}

public Plugin myinfo =
{
	name        = "[L4D2] CyberZoio Lift Music",
	author      = "CyberZoio",
	description = "Toca musicas personalizadas de forma aleatoria nos elevadores e balsas do L4D2.",
	version     = PLUGIN_VERSION,
	url         = ""
};

// ============================================================================
// ConVars (l4d2_cz_lm_*)
// ============================================================================
ConVar g_cvEnable;
ConVar g_cvElevators;
ConVar g_cvFerries;
ConVar g_cvFloats;
ConVar g_cvVolume;
ConVar g_cvSpatial;
ConVar g_cvSoundLevel;
ConVar g_cvMaxDistance;
ConVar g_cvRequirePlayer;
ConVar g_cvStopOnArrival;
ConVar g_cvNoRepeat;
ConVar g_cvAnnounce;
ConVar g_cvDownloadTable;
ConVar g_cvConfigFile;

// ============================================================================
// Global State
// ============================================================================
ArrayList g_aTracks = null;
ArrayList g_aShuffleBag = null;
ArrayList g_aMovers = null;

Handle g_hMonitorTimer = null;
int g_iLastTrackIndex = -1;
bool g_bMapActive = false;

char g_sTestSound[PLATFORM_MAX_PATH];
bool g_bTestPlaying = false;

// ============================================================================
// Plugin Lifecycle
// ============================================================================
public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	if (GetEngineVersion() != Engine_Left4Dead2)
	{
		strcopy(error, err_max, "Este plugin suporta apenas Left 4 Dead 2.");
		return APLRes_SilentFailure;
	}
	return APLRes_Success;
}

public void OnPluginStart()
{
	CreateConVar("l4d2_cz_lm_version", PLUGIN_VERSION, "Versao do plugin CyberZoio Lift Music.", FCVAR_NOTIFY | FCVAR_DONTRECORD);

	g_cvEnable        = CreateConVar("l4d2_cz_lm_enable",          "1",   "Ativa ou desativa o plugin (0 = Desativado, 1 = Ativado).", FCVAR_NOTIFY, true, 0.0, true, 1.0);
	g_cvElevators     = CreateConVar("l4d2_cz_lm_elevators",       "1",   "Tocar musicas nos elevadores e plataformas (0 = Nao, 1 = Sim).", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvFerries       = CreateConVar("l4d2_cz_lm_ferries",         "1",   "Tocar musicas nas balsas / ferry (0 = Nao, 1 = Sim).", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvFloats        = CreateConVar("l4d2_cz_lm_floats",          "0",   "Tocar musicas tambem no carro alegorico de The Parish c5m4 (0 = Nao, 1 = Sim).", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvVolume        = CreateConVar("l4d2_cz_lm_volume",          "0.8", "Volume das musicas (0.0 a 1.0).", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvSpatial       = CreateConVar("l4d2_cz_lm_spatial",         "1",   "Modo de audio (1 = 3D saindo do elevador/balsa, 0 = 2D direto para os jogadores).", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvSoundLevel    = CreateConVar("l4d2_cz_lm_sound_level",     "85",  "Alcance do som em modo 3D (60 = curto, 85 = padrao, 120 = muito alto).", FCVAR_NONE, true, 50.0, true, 140.0);
	g_cvMaxDistance   = CreateConVar("l4d2_cz_lm_max_distance",    "0.0", "Distancia maxima em modo 2D para ouvir a musica (0.0 = todos os jogadores ouvem).", FCVAR_NONE, true, 0.0);
	g_cvRequirePlayer = CreateConVar("l4d2_cz_lm_require_player",  "0",   "So tocar quando houver um sobrevivente vivo proximo ao elevador/balsa (0 = Sempre, 1 = Exigir jogador proximo).", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvStopOnArrival = CreateConVar("l4d2_cz_lm_stop_on_arrival", "1",   "Parar a musica quando o elevador ou balsa chegar ao destino (0 = Deixar terminar, 1 = Parar).", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvNoRepeat      = CreateConVar("l4d2_cz_lm_no_repeat",       "1",   "Evitar repetir musicas ate que toda a playlist tenha tocado (0 = Aleatorio puro, 1 = Shuffle sem repeticao).", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvAnnounce      = CreateConVar("l4d2_cz_lm_announce",        "1",   "Anunciar o nome da musica (0 = Nao, 1 = Chat, 2 = Hint Text).", FCVAR_NONE, true, 0.0, true, 2.0);
	g_cvDownloadTable = CreateConVar("l4d2_cz_lm_download_table",  "1",   "Adicionar automaticamente as musicas customizadas na tabela de downloads / FastDL (0 = Nao, 1 = Sim).", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvConfigFile    = CreateConVar("l4d2_cz_lm_config_file",     "l4d2_cyberzoio_lift_music.txt", "Nome do arquivo de lista de musicas dentro de addons/sourcemod/configs/.", FCVAR_NONE);

	AutoExecConfig(true, "l4d2_cyberzoio_lift_music");

	g_cvEnable.AddChangeHook(OnEnableChanged);

	g_aTracks     = new ArrayList(sizeof(TrackInfo));
	g_aShuffleBag = new ArrayList();
	g_aMovers     = new ArrayList(sizeof(MoverState));

	HookEvent("round_start",    Event_RoundStart,    EventHookMode_PostNoCopy);
	HookEvent("round_end",      Event_StopAllMusic,  EventHookMode_PostNoCopy);
	HookEvent("mission_lost",   Event_StopAllMusic,  EventHookMode_PostNoCopy);
	HookEvent("map_transition", Event_StopAllMusic,  EventHookMode_PostNoCopy);
	HookEvent("finale_win",     Event_StopAllMusic,  EventHookMode_PostNoCopy);

	RegAdminCmd("sm_lm_reload", Cmd_Reload, ADMFLAG_CONFIG,  "Recarrega a lista de musicas do arquivo de configuracao.");
	RegAdminCmd("sm_lm_list",   Cmd_List,   ADMFLAG_GENERIC, "Lista as musicas carregadas e os elevadores/balsas detectados no mapa.");
	RegAdminCmd("sm_lm_test",   Cmd_Test,   ADMFLAG_GENERIC, "Testa uma musica aleatoria ou pelo numero (ex: sm_lm_test 1).");
	RegAdminCmd("sm_lm_stop",   Cmd_Stop,   ADMFLAG_GENERIC, "Para imediatamente todas as musicas de elevador/balsa em reproducao.");
}

public void OnPluginEnd()
{
	StopAllActiveMusic();
	StopMonitorTimer();
}

public void OnConfigsExecuted()
{
	LoadMusicConfig(true);
}

public void OnMapStart()
{
	g_bMapActive = true;
	g_bTestPlaying = false;
	g_sTestSound[0] = '\0';

	ClearMovers();
	LoadMusicConfig(true);

	CreateTimer(1.5, Timer_ScanMapMovers, _, TIMER_FLAG_NO_MAPCHANGE);
}

public void OnMapEnd()
{
	g_bMapActive = false;
	StopAllActiveMusic();
	StopMonitorTimer();
	ClearMovers();
}

public void OnEnableChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	if (!g_cvEnable.BoolValue)
	{
		StopAllActiveMusic();
	}
}

public void Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
	StopAllActiveMusic();
	ClearMovers();
	CreateTimer(1.0, Timer_ScanMapMovers, _, TIMER_FLAG_NO_MAPCHANGE);
}

public void Event_StopAllMusic(Event event, const char[] name, bool dontBroadcast)
{
	StopAllActiveMusic();
}

public void OnEntityCreated(int entity, const char[] classname)
{
	if (!g_bMapActive || entity <= MaxClients)
	{
		return;
	}

	if (StrEqual(classname, "func_elevator", false) || StrEqual(classname, "func_tracktrain", false))
	{
		RequestFrame(Frame_CheckCreatedEntity, EntIndexToEntRef(entity));
	}
}

public void Frame_CheckCreatedEntity(int entRef)
{
	if (!g_bMapActive)
	{
		return;
	}

	int entity = EntRefToEntIndex(entRef);
	if (entity == INVALID_ENT_REFERENCE || !IsValidEntity(entity))
	{
		return;
	}

	TryRegisterMover(entity);
}

// ============================================================================
// Configuration Loading (addons/sourcemod/configs/<file>.txt)
// ============================================================================
void LoadMusicConfig(bool precacheAndDownload)
{
	g_aTracks.Clear();
	g_aShuffleBag.Clear();
	g_iLastTrackIndex = -1;

	char fileName[PLATFORM_MAX_PATH];
	g_cvConfigFile.GetString(fileName, sizeof(fileName));
	TrimString(fileName);

	if (fileName[0] == '\0')
	{
		strcopy(fileName, sizeof(fileName), "l4d2_cyberzoio_lift_music.txt");
	}

	char configPath[PLATFORM_MAX_PATH];
	BuildPath(Path_SM, configPath, sizeof(configPath), "configs/%s", fileName);

	if (!FileExists(configPath))
	{
		CreateDefaultConfigFile(configPath);
		LogMessage("[LiftMusic] Arquivo de configuracao nao encontrado. Criado modelo em: %s", configPath);
		return;
	}

	File file = OpenFile(configPath, "r");
	if (file == null)
	{
		LogError("[LiftMusic] Nao foi possivel abrir o arquivo de configuracao: %s", configPath);
		return;
	}

	char line[512];
	while (!file.EndOfFile() && file.ReadLine(line, sizeof(line)))
	{
		TrimString(line);

		if (line[0] == '\0' || line[0] == '#' || line[0] == ';' || (line[0] == '/' && line[1] == '/'))
		{
			continue;
		}

		// Ignora comentarios inline com //
		int commentPos = StrContains(line, "//");
		if (commentPos != -1)
		{
			line[commentPos] = '\0';
			TrimString(line);
			if (line[0] == '\0')
			{
				continue;
			}
		}

		TrackInfo track;
		char rawPath[PLATFORM_MAX_PATH];
		char rawName[128];
		rawName[0] = '\0';

		int pipePos = FindCharInString(line, '|');
		if (pipePos != -1)
		{
			line[pipePos] = '\0';
			strcopy(rawPath, sizeof(rawPath), line);
			strcopy(rawName, sizeof(rawName), line[pipePos + 1]);
			TrimString(rawPath);
			TrimString(rawName);
		}
		else
		{
			strcopy(rawPath, sizeof(rawPath), line);
			TrimString(rawPath);
		}

		StripQuotes(rawPath);
		StripQuotes(rawName);
		NormalizeSoundPath(rawPath, track.path, sizeof(track.path));

		if (track.path[0] == '\0')
		{
			continue;
		}

		if (rawName[0] != '\0')
		{
			strcopy(track.displayName, sizeof(track.displayName), rawName);
		}
		else
		{
			ExtractFriendlyTrackName(track.path, track.displayName, sizeof(track.displayName));
		}

		if (precacheAndDownload && g_bMapActive)
		{
			PrepareTrackAsset(track.path);
		}

		g_aTracks.PushArray(track);
	}

	delete file;

	RebuildShuffleBag();
	LogMessage("[LiftMusic] %d musica(s) carregada(s) de %s.", g_aTracks.Length, configPath);
}

void CreateDefaultConfigFile(const char[] configPath)
{
	File file = OpenFile(configPath, "w");
	if (file == null)
	{
		return;
	}

	file.WriteLine("// ============================================================================");
	file.WriteLine("// [L4D2] CyberZoio Lift Music - Lista de Musicas");
	file.WriteLine("// ============================================================================");
	file.WriteLine("// Coloque UMA musica por linha (caminho relativo a pasta sound/ do servidor).");
	file.WriteLine("// Linhas com //, # ou ; sao ignoradas.");
	file.WriteLine("//");
	file.WriteLine("// Formato:");
	file.WriteLine("//   caminho/da/musica.mp3");
	file.WriteLine("//   caminho/da/musica.mp3 | Nome Amigavel da Musica");
	file.WriteLine("//");
	file.WriteLine("// Dica: Tanto faz colocar \"sound/\" na frente ou nao, o plugin ajusta sozinho.");
	file.WriteLine("// Recomendado: arquivos MP3 ou WAV em 44100 Hz (padrao do motor Source/L4D2).");
	file.WriteLine("// ============================================================================");
	file.WriteLine("");
	file.WriteLine("// Exemplos de musicas personalizadas (remova o // para ativar):");
	file.WriteLine("// cyberzoio/lift_music/elevador_01.mp3 | Garota de Ipanema (Elevador)");
	file.WriteLine("// cyberzoio/lift_music/elevador_02.mp3 | Musica de Espera Classica");
	file.WriteLine("// cyberzoio/lift_music/balsa_01.wav    | Tema da Balsa");
	file.WriteLine("");
	file.WriteLine("// Exemplos usando musicas nativas do proprio L4D2 (para testar sem baixar arquivos):");
	file.WriteLine("// music/flu/jukebox/all_i_want_for_xmas.wav | Midnight Riders - All I Want For Xmas");
	file.WriteLine("// music/flu/jukebox/re_your_brains.wav      | Jonathan Coulton - Re: Your Brains");
	file.WriteLine("// music/flu/jukebox/still_alive.wav         | Portal - Still Alive");
	file.WriteLine("// music/flu/jukebox/saints_will_never_come.wav | Midnight Riders - The Saints Will Never Come");

	delete file;
}

void NormalizeSoundPath(const char[] input, char[] output, int maxlen)
{
	strcopy(output, maxlen, input);
	ReplaceString(output, maxlen, "\\", "/");

	while (output[0] == '/')
	{
		strcopy(output, maxlen, output[1]);
	}

	if (StrContains(output, "sound/", false) == 0)
	{
		strcopy(output, maxlen, output[6]);
	}

	while (output[0] == '/')
	{
		strcopy(output, maxlen, output[1]);
	}

	TrimString(output);
}

void ExtractFriendlyTrackName(const char[] soundPath, char[] output, int maxlen)
{
	int lastSlash = FindCharInString(soundPath, '/', true);
	if (lastSlash != -1)
	{
		strcopy(output, maxlen, soundPath[lastSlash + 1]);
	}
	else
	{
		strcopy(output, maxlen, soundPath);
	}

	int lastDot = FindCharInString(output, '.', true);
	if (lastDot != -1)
	{
		output[lastDot] = '\0';
	}

	ReplaceString(output, maxlen, "_", " ");
	TrimString(output);
}

void PrepareTrackAsset(const char[] soundPath)
{
	PrecacheSound(soundPath, true);

	if (g_cvDownloadTable.BoolValue)
	{
		char fullDiskPath[PLATFORM_MAX_PATH];
		Format(fullDiskPath, sizeof(fullDiskPath), "sound/%s", soundPath);
		if (FileExists(fullDiskPath))
		{
			AddFileToDownloadsTable(fullDiskPath);
		}
	}
}

// ============================================================================
// Random Selection (Shuffle Bag)
// ============================================================================
void RebuildShuffleBag()
{
	g_aShuffleBag.Clear();
	int count = g_aTracks.Length;

	for (int i = 0; i < count; i++)
	{
		g_aShuffleBag.Push(i);
	}

	// Fisher-Yates shuffle
	for (int i = count - 1; i > 0; i--)
	{
		int j = GetRandomInt(0, i);
		g_aShuffleBag.SwapAt(i, j);
	}

	// Evita repetir imediatamente a ultima musica tocada ao reiniciar o saco
	if (count > 1 && g_aShuffleBag.Length > 1 && g_aShuffleBag.Get(0) == g_iLastTrackIndex)
	{
		int swapIdx = GetRandomInt(1, g_aShuffleBag.Length - 1);
		g_aShuffleBag.SwapAt(0, swapIdx);
	}
}

int PickRandomTrack()
{
	int count = g_aTracks.Length;
	if (count <= 0)
	{
		return -1;
	}

	if (count == 1)
	{
		g_iLastTrackIndex = 0;
		return 0;
	}

	int chosen = -1;

	if (g_cvNoRepeat.BoolValue)
	{
		if (g_aShuffleBag.Length == 0)
		{
			RebuildShuffleBag();
		}

		chosen = g_aShuffleBag.Get(0);
		g_aShuffleBag.Erase(0);
	}
	else
	{
		chosen = GetRandomInt(0, count - 1);
	}

	g_iLastTrackIndex = chosen;
	return chosen;
}

// ============================================================================
// Elevator & Ferry Discovery
// ============================================================================
public Action Timer_ScanMapMovers(Handle timer)
{
	if (!g_bMapActive)
	{
		return Plugin_Stop;
	}

	ScanMapMovers();
	return Plugin_Stop;
}

void ScanMapMovers()
{
	int ent = -1;
	while ((ent = FindEntityByClassname(ent, "func_elevator")) != -1)
	{
		TryRegisterMover(ent);
	}

	ent = -1;
	while ((ent = FindEntityByClassname(ent, "func_tracktrain")) != -1)
	{
		TryRegisterMover(ent);
	}

	if (g_aMovers.Length > 0)
	{
		StartMonitorTimer();
	}
	else
	{
		StopMonitorTimer();
	}
}

bool TryRegisterMover(int entity)
{
	if (!IsValidEntity(entity))
	{
		return false;
	}

	int entRef = EntIndexToEntRef(entity);
	for (int i = 0; i < g_aMovers.Length; i++)
	{
		MoverState existing;
		g_aMovers.GetArray(i, existing);
		if (existing.entRef == entRef)
		{
			return false;
		}
	}

	char classname[64];
	char targetname[128];
	GetEntityClassname(entity, classname, sizeof(classname));
	GetEntPropString(entity, Prop_Data, "m_iName", targetname, sizeof(targetname));

	MoverType moverType;
	if (!ClassifyMoverEntity(entity, classname, targetname, moverType))
	{
		return false;
	}

	MoverState state;
	state.entRef = entRef;
	state.type = moverType;
	state.isMoving = false;
	state.musicPlaying = false;
	state.playingTrackIndex = -1;
	state.playingSound[0] = '\0';
	state.stopGraceEnd = 0.0;
	state.hasLastPos = false;

	if (HasEntProp(entity, Prop_Send, "m_vecOrigin"))
	{
		GetEntPropVector(entity, Prop_Send, "m_vecOrigin", state.lastPos);
		state.hasLastPos = true;
	}

	g_aMovers.PushArray(state);
	StartMonitorTimer();
	return true;
}

bool ClassifyMoverEntity(int entity, const char[] classname, const char[] targetname, MoverType &moverType)
{
	if (StrEqual(classname, "func_elevator", false))
	{
		// Ignora pontes levadicas / pontes que descem (c5m5_bridge, c6m1, c6m3, c7m3)
		if (StrContains(targetname, "bridge", false) != -1)
		{
			return false;
		}

		// Ignora func_elevator dummy sem curso de movimento (ex: c5m2_park)
		if (HasEntProp(entity, Prop_Data, "m_topFloorPosition") && HasEntProp(entity, Prop_Data, "m_bottomFloorPosition"))
		{
			float topPos[3], bottomPos[3];
			GetEntPropVector(entity, Prop_Data, "m_topFloorPosition", topPos);
			GetEntPropVector(entity, Prop_Data, "m_bottomFloorPosition", bottomPos);
			if (GetVectorDistance(topPos, bottomPos) < 16.0)
			{
				return false;
			}
		}

		moverType = Mover_Elevator;
		return true;
	}

	if (StrEqual(classname, "func_tracktrain", false))
	{
		if (targetname[0] == '\0')
		{
			return false;
		}

		// Filtra entidades decorativas / cutscenes / portas / helicopteros
		if (StrContains(targetname, "heli", false) != -1
			|| StrContains(targetname, "chopper", false) != -1
			|| StrContains(targetname, "camera", false) != -1
			|| StrContains(targetname, "cam_", false) != -1
			|| StrContains(targetname, "door", false) != -1
			|| StrContains(targetname, "gate", false) != -1
			|| StrContains(targetname, "forklift", false) != -1)
		{
			return false;
		}

		// Balsas (c3m1_plankcountry ferry_tram e mapas custom)
		if (StrContains(targetname, "ferry", false) != -1
			|| StrContains(targetname, "balsa", false) != -1
			|| StrContains(targetname, "tram", false) != -1
			|| StrContains(targetname, "gondola", false) != -1
			|| StrContains(targetname, "cablecar", false) != -1)
		{
			moverType = Mover_Ferry;
			return true;
		}

		// Elevadores/lifts feitos com func_tracktrain em mapas custom
		if (StrContains(targetname, "elevator", false) != -1
			|| StrContains(targetname, "lift", false) != -1)
		{
			moverType = Mover_Elevator;
			return true;
		}

		// Carro alegorico de The Parish (c5m4_quarter float_tracktrain)
		if (StrContains(targetname, "float_tracktrain", false) != -1
			|| StrContains(targetname, "parade_float", false) != -1)
		{
			moverType = Mover_Float;
			return true;
		}
	}

	return false;
}

bool IsMoverTypeEnabled(MoverType type)
{
	switch (type)
	{
		case Mover_Elevator: return g_cvElevators.BoolValue;
		case Mover_Ferry:    return g_cvFerries.BoolValue;
		case Mover_Float:    return g_cvFloats.BoolValue;
	}
	return false;
}

// ============================================================================
// Movement Monitoring
// ============================================================================
void StartMonitorTimer()
{
	if (g_hMonitorTimer == null && g_bMapActive)
	{
		g_hMonitorTimer = CreateTimer(MOVER_CHECK_INTERVAL, Timer_MonitorMovers, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
	}
}

void StopMonitorTimer()
{
	if (g_hMonitorTimer != null)
	{
		delete g_hMonitorTimer;
		g_hMonitorTimer = null;
	}
}

public Action Timer_MonitorMovers(Handle timer)
{
	if (!g_bMapActive || g_aMovers.Length == 0)
	{
		g_hMonitorTimer = null;
		return Plugin_Stop;
	}

	if (!g_cvEnable.BoolValue)
	{
		return Plugin_Continue;
	}

	float now = GetGameTime();

	for (int i = g_aMovers.Length - 1; i >= 0; i--)
	{
		MoverState state;
		g_aMovers.GetArray(i, state);

		int entity = EntRefToEntIndex(state.entRef);
		if (entity == INVALID_ENT_REFERENCE || !IsValidEntity(entity))
		{
			if (state.musicPlaying)
			{
				StopMoverMusic(state);
			}
			g_aMovers.Erase(i);
			continue;
		}

		bool movingNow = CheckEntityMoving(entity, state, now);

		if (movingNow)
		{
			state.isMoving = true;

			if (!state.musicPlaying && IsMoverTypeEnabled(state.type) && g_aTracks.Length > 0)
			{
				if (!g_cvRequirePlayer.BoolValue || HasNearbyLivingSurvivor(entity, PLAYER_NEAR_RADIUS))
				{
					StartMoverMusic(entity, state);
				}
			}
		}
		else
		{
			if (state.isMoving)
			{
				state.isMoving = false;

				if (state.musicPlaying && g_cvStopOnArrival.BoolValue)
				{
					StopMoverMusic(state);
				}
				else if (state.musicPlaying && !g_cvStopOnArrival.BoolValue)
				{
					// Marca como pronta para nova musica na proxima viagem
					state.musicPlaying = false;
					state.playingTrackIndex = -1;
					state.playingSound[0] = '\0';
				}
			}
		}

		g_aMovers.SetArray(i, state);
	}

	if (g_aMovers.Length == 0)
	{
		g_hMonitorTimer = null;
		return Plugin_Stop;
	}

	return Plugin_Continue;
}

bool CheckEntityMoving(int entity, MoverState state, float now)
{
	char classname[64];
	GetEntityClassname(entity, classname, sizeof(classname));

	if (StrEqual(classname, "func_elevator", false))
	{
		if (HasEntProp(entity, Prop_Send, "m_isMoving"))
		{
			return (GetEntProp(entity, Prop_Send, "m_isMoving") != 0);
		}
	}

	// Para func_tracktrain (e fallback): verifica deslocamento e velocidade
	bool instantMoving = false;
	float curPos[3];

	if (HasEntProp(entity, Prop_Send, "m_vecOrigin"))
	{
		GetEntPropVector(entity, Prop_Send, "m_vecOrigin", curPos);
		if (state.hasLastPos)
		{
			if (GetVectorDistance(curPos, state.lastPos) > 0.75)
			{
				instantMoving = true;
			}
		}
		state.lastPos[0] = curPos[0];
		state.lastPos[1] = curPos[1];
		state.lastPos[2] = curPos[2];
		state.hasLastPos = true;
	}

	if (!instantMoving && HasEntProp(entity, Prop_Data, "m_vecVelocity"))
	{
		float vel[3];
		GetEntPropVector(entity, Prop_Data, "m_vecVelocity", vel);
		if (GetVectorLength(vel) > 1.5)
		{
			instantMoving = true;
		}
	}

	if (instantMoving)
	{
		state.stopGraceEnd = now + TRACKTRAIN_STOP_GRACE;
		return true;
	}

	return (state.isMoving && now < state.stopGraceEnd);
}

bool HasNearbyLivingSurvivor(int entity, float maxDist)
{
	float entPos[3];
	GetEntityWorldPosition(entity, entPos);

	float playerPos[3];
	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsClientInGame(client) || GetClientTeam(client) != TEAM_SURVIVOR || !IsPlayerAlive(client))
		{
			continue;
		}

		GetClientAbsOrigin(client, playerPos);
		if (GetVectorDistance(entPos, playerPos) <= maxDist)
		{
			return true;
		}
	}

	return false;
}

void GetEntityWorldPosition(int entity, float pos[3])
{
	if (HasEntProp(entity, Prop_Send, "m_vecOrigin"))
	{
		GetEntPropVector(entity, Prop_Send, "m_vecOrigin", pos);
	}
	else
	{
		pos[0] = 0.0;
		pos[1] = 0.0;
		pos[2] = 0.0;
	}
}

// ============================================================================
// Audio Playback & Stop
// ============================================================================
void StartMoverMusic(int entity, MoverState state)
{
	int trackIndex = PickRandomTrack();
	if (trackIndex == -1)
	{
		return;
	}

	TrackInfo track;
	g_aTracks.GetArray(trackIndex, track);

	PrecacheSound(track.path, true);

	float volume = g_cvVolume.FloatValue;
	if (volume <= 0.0)
	{
		return;
	}

	if (g_cvSpatial.BoolValue)
	{
		int soundLevel = g_cvSoundLevel.IntValue;
		EmitSoundToAll(track.path, entity, MUSIC_CHANNEL, soundLevel, SND_NOFLAGS, volume);
	}
	else
	{
		float maxDist = g_cvMaxDistance.FloatValue;
		float entPos[3];
		if (maxDist > 0.0)
		{
			GetEntityWorldPosition(entity, entPos);
		}

		float playerPos[3];
		for (int client = 1; client <= MaxClients; client++)
		{
			if (!IsClientInGame(client) || IsFakeClient(client))
			{
				continue;
			}

			if (maxDist > 0.0)
			{
				GetClientAbsOrigin(client, playerPos);
				if (GetVectorDistance(entPos, playerPos) > maxDist)
				{
					continue;
				}
			}

			EmitSoundToClient(client, track.path, SOUND_FROM_PLAYER, MUSIC_CHANNEL, SNDLEVEL_NONE, SND_NOFLAGS, volume);
		}
	}

	state.musicPlaying = true;
	state.playingTrackIndex = trackIndex;
	strcopy(state.playingSound, sizeof(state.playingSound), track.path);

	AnnounceTrack(track.displayName, state.type);
}

void StopMoverMusic(MoverState state)
{
	if (!state.musicPlaying || state.playingSound[0] == '\0')
	{
		state.musicPlaying = false;
		state.playingTrackIndex = -1;
		state.playingSound[0] = '\0';
		return;
	}

	int entity = EntRefToEntIndex(state.entRef);
	if (entity != INVALID_ENT_REFERENCE && IsValidEntity(entity))
	{
		StopSound(entity, MUSIC_CHANNEL, state.playingSound);
	}

	for (int client = 1; client <= MaxClients; client++)
	{
		if (IsClientInGame(client) && !IsFakeClient(client))
		{
			StopSound(client, MUSIC_CHANNEL, state.playingSound);
		}
	}

	state.musicPlaying = false;
	state.playingTrackIndex = -1;
	state.playingSound[0] = '\0';
}

void StopAllActiveMusic()
{
	if (g_aMovers != null)
	{
		for (int i = 0; i < g_aMovers.Length; i++)
		{
			MoverState state;
			g_aMovers.GetArray(i, state);
			if (state.musicPlaying)
			{
				StopMoverMusic(state);
				g_aMovers.SetArray(i, state);
			}
		}
	}

	if (g_bTestPlaying && g_sTestSound[0] != '\0')
	{
		for (int client = 1; client <= MaxClients; client++)
		{
			if (IsClientInGame(client) && !IsFakeClient(client))
			{
				StopSound(client, MUSIC_CHANNEL, g_sTestSound);
			}
		}
		g_bTestPlaying = false;
		g_sTestSound[0] = '\0';
	}
}

void ClearMovers()
{
	if (g_aMovers != null)
	{
		g_aMovers.Clear();
	}
}

void AnnounceTrack(const char[] displayName, MoverType type)
{
	int mode = g_cvAnnounce.IntValue;
	if (mode <= 0)
	{
		return;
	}

	char locationLabel[32];
	switch (type)
	{
		case Mover_Ferry: strcopy(locationLabel, sizeof(locationLabel), "Balsa");
		case Mover_Float: strcopy(locationLabel, sizeof(locationLabel), "Plataforma");
		default:          strcopy(locationLabel, sizeof(locationLabel), "Elevador");
	}

	if (mode == 1)
	{
		PrintToChatAll("\x04[Lift Music]\x01 %s tocando: \x05%s", locationLabel, displayName);
	}
	else if (mode == 2)
	{
		PrintHintTextToAll("[Lift Music] %s tocando: %s", locationLabel, displayName);
	}
}

// ============================================================================
// Admin Commands
// ============================================================================
public Action Cmd_Reload(int client, int args)
{
	StopAllActiveMusic();
	LoadMusicConfig(true);
	ReplyToCommand(client, "[Lift Music] Configuracao recarregada: %d musica(s) disponivel(is).", g_aTracks.Length);
	return Plugin_Handled;
}

public Action Cmd_List(int client, int args)
{
	ReplyToCommand(client, "=== [L4D2] CyberZoio Lift Music v%s ===", PLUGIN_VERSION);
	ReplyToCommand(client, "Musicas carregadas: %d", g_aTracks.Length);

	for (int i = 0; i < g_aTracks.Length; i++)
	{
		TrackInfo track;
		g_aTracks.GetArray(i, track);
		ReplyToCommand(client, "  [%d] %s (%s)", i + 1, track.displayName, track.path);
	}

	ReplyToCommand(client, "Elevadores/Balsas detectados neste mapa: %d", g_aMovers.Length);
	for (int i = 0; i < g_aMovers.Length; i++)
	{
		MoverState state;
		g_aMovers.GetArray(i, state);
		int entity = EntRefToEntIndex(state.entRef);

		char cls[64], tname[128];
		cls[0] = '\0';
		tname[0] = '\0';
		if (entity != INVALID_ENT_REFERENCE && IsValidEntity(entity))
		{
			GetEntityClassname(entity, cls, sizeof(cls));
			GetEntPropString(entity, Prop_Data, "m_iName", tname, sizeof(tname));
		}

		char typeStr[16];
		switch (state.type)
		{
			case Mover_Ferry: strcopy(typeStr, sizeof(typeStr), "Balsa");
			case Mover_Float: strcopy(typeStr, sizeof(typeStr), "Carro");
			default:          strcopy(typeStr, sizeof(typeStr), "Elevador");
		}

		ReplyToCommand(client, "  [%d] Tipo: %s | Classe: %s | Nome: %s | Movendo: %s",
			i + 1, typeStr, cls, (tname[0] != '\0') ? tname : "(sem nome)", state.isMoving ? "Sim" : "Nao");
	}

	return Plugin_Handled;
}

public Action Cmd_Test(int client, int args)
{
	if (g_aTracks.Length == 0)
	{
		ReplyToCommand(client, "[Lift Music] Nenhuma musica carregada. Verifique o arquivo em addons/sourcemod/configs/.");
		return Plugin_Handled;
	}

	StopAllActiveMusic();

	int trackIndex = -1;
	if (args >= 1)
	{
		char arg[16];
		GetCmdArg(1, arg, sizeof(arg));
		int num = StringToInt(arg);
		if (num >= 1 && num <= g_aTracks.Length)
		{
			trackIndex = num - 1;
		}
		else
		{
			ReplyToCommand(client, "[Lift Music] Indice invalido. Use de 1 a %d.", g_aTracks.Length);
			return Plugin_Handled;
		}
	}
	else
	{
		trackIndex = PickRandomTrack();
	}

	TrackInfo track;
	g_aTracks.GetArray(trackIndex, track);

	PrecacheSound(track.path, true);

	float volume = g_cvVolume.FloatValue;
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i) && !IsFakeClient(i))
		{
			EmitSoundToClient(i, track.path, SOUND_FROM_PLAYER, MUSIC_CHANNEL, SNDLEVEL_NONE, SND_NOFLAGS, volume);
		}
	}

	strcopy(g_sTestSound, sizeof(g_sTestSound), track.path);
	g_bTestPlaying = true;

	ReplyToCommand(client, "[Lift Music] Testando [%d]: %s (%s). Use sm_lm_stop para parar.", trackIndex + 1, track.displayName, track.path);
	return Plugin_Handled;
}

public Action Cmd_Stop(int client, int args)
{
	StopAllActiveMusic();
	ReplyToCommand(client, "[Lift Music] Todas as musicas de elevador/balsa foram paradas.");
	return Plugin_Handled;
}
