#define PLUGIN_VERSION "2.0"

#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>

#define TAG					"\x03[\x05xMas\x03]\x04 "
#define MUSIC				"music/flu/jukebox/all_i_want_for_xmas.wav"
#define SNOW_SPRITE_MODEL	"materials/sprites/laserbeam.vmt"

#define SOLID_BBOX			2
#define FSOLID_NOT_SOLID	4

#define MAX_SNOW_TILES		25
#define SNOW_GRID_MIN		3
#define SNOW_GRID_MAX		5
#define SNOW_TILE_TARGET	2048.0
#define SNOW_TILE_OVERLAP	16.0
#define SNOW_WORLD_PADDING	64.0

ConVar g_cvMessages;
ConVar g_cvTimer;
ConVar g_cvSendTo;
ConVar g_cvSnow;
ConVar g_cvSnowFix;
ConVar g_cvSnowRemoveBlockers;
ConVar g_cvSnowDensity;
ConVar g_cvSnowMinSpeed;
ConVar g_cvSnowMaxSpeed;
ConVar g_cvSnowColor;

Handle g_hMsgTimer;
Handle g_hMusicTimer;
Handle g_hSnowDelayTimer;

int g_iSpamBlock[MAXPLAYERS + 1];
int g_iSnowEntRefs[MAX_SNOW_TILES];
int g_iSnowEntCount;

bool g_bCvarMessages = true;
float g_fCvarTimer = 300.0;
int g_iCvarSendTo = 2;
bool g_bCvarSnow = true;
bool g_bCvarSnowFix = true;
bool g_bCvarRemoveBlockers = false;
int g_iCvarDensity = 100;
float g_fCvarMinSpeed = 25.0;
float g_fCvarMaxSpeed = 45.0;
char g_sCvarColor[32] = "255 255 255";

bool g_bMusicOn;
bool g_bRoundHooked;
bool g_bMapRunning;
bool g_bLateLoad;

public Plugin myinfo =
{
	name = "[L4D & L4D2] xMas",
	author = "raziEiL [disawar1], gratters by Electr000999, Snowfall Rework",
	description = "Happy New Year and Merry Christmas! Full-map high-density snowfall.",
	version = PLUGIN_VERSION,
	url = "http://steamcommunity.com/id/raziEiL"
};

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	g_bLateLoad = late;
	return APLRes_Success;
}

public void OnPluginStart()
{
	LoadTranslations("xMas.phrases");
	LoadTranslations("common.phrases");

	CreateConVar("xmas_version", PLUGIN_VERSION, "Plugin version", FCVAR_NOTIFY | FCVAR_REPLICATED | FCVAR_DONTRECORD);

	g_cvMessages			= CreateConVar("xmas_messages",				"1",			"Enable/Disable Christmas messages from phrases (0 = Disable, 1 = Enable)", FCVAR_NOTIFY, true, 0.0, true, 1.0);
	g_cvTimer				= CreateConVar("xmas_timer",				"300",			"Show Xmas messages to everyone every x.x seconds. (0 = Disable gratters)", FCVAR_NOTIFY, true, 0.0);
	g_cvSendTo				= CreateConVar("xmas_msg",					"2",			"Max wishes messages player can send to another player on map", FCVAR_NOTIFY, true, 0.0);
	g_cvSnow				= CreateConVar("xmas_snow",					"1",			"Enable/Disable snowfall", FCVAR_NOTIFY, true, 0.0, true, 1.0);
	g_cvSnowFix				= CreateConVar("xmas_snow_fix",				"1",			"Remove map's original func_precipitation entities before spawning snow", FCVAR_NOTIFY, true, 0.0, true, 1.0);
	g_cvSnowRemoveBlockers	= CreateConVar("xmas_snow_remove_blockers",	"0",			"Remove map's func_precipitation_blocker entities (1 = also snow under prop-only roofs/tents)", FCVAR_NOTIFY, true, 0.0, true, 1.0);
	g_cvSnowDensity			= CreateConVar("xmas_snow_density",			"100",			"Snowfall spawn density (1-100, 100 = maximum native rate)", FCVAR_NOTIFY, true, 1.0, true, 100.0);
	g_cvSnowMinSpeed		= CreateConVar("xmas_snow_minspeed",		"25.0",			"Minimum snowflake falling speed", FCVAR_NOTIFY, true, 5.0, true, 200.0);
	g_cvSnowMaxSpeed		= CreateConVar("xmas_snow_maxspeed",		"45.0",			"Maximum snowflake falling speed", FCVAR_NOTIFY, true, 5.0, true, 250.0);
	g_cvSnowColor			= CreateConVar("xmas_snow_color",			"255 255 255",	"Snowflake RGB color (e.g. '255 255 255' or '220 235 255')", FCVAR_NOTIFY);

	AutoExecConfig(true, "l4d2_xMas");

	g_cvMessages.AddChangeHook(OnCVarChange);
	g_cvTimer.AddChangeHook(OnCVarChange);
	g_cvSendTo.AddChangeHook(OnCVarChange);
	g_cvSnow.AddChangeHook(OnSnowCVarChange);
	g_cvSnowFix.AddChangeHook(OnSnowCVarChange);
	g_cvSnowRemoveBlockers.AddChangeHook(OnSnowCVarChange);
	g_cvSnowDensity.AddChangeHook(OnSnowCVarChange);
	g_cvSnowMinSpeed.AddChangeHook(OnSnowCVarChange);
	g_cvSnowMaxSpeed.AddChangeHook(OnSnowCVarChange);
	g_cvSnowColor.AddChangeHook(OnSnowCVarChange);

	RegAdminCmd("sm_xmas_party", Command_XmasParty, ADMFLAG_KICK, "Turn the music louder, and congratulate all even yourself");
	RegAdminCmd("sm_xmas_snow_reload", Command_ReloadSnow, ADMFLAG_CONFIG, "Rebuild snowfall volumes on the current map");
	RegConsoleCmd("sm_xmas", Command_Xmas, "Send msg to other player with the wishes!");

	for (int i = 0; i < MAX_SNOW_TILES; i++)
	{
		g_iSnowEntRefs[i] = INVALID_ENT_REFERENCE;
	}

	if (g_bLateLoad)
	{
		g_bMapRunning = true;
		PrecacheSound(MUSIC, true);
		PrecacheModel(SNOW_SPRITE_MODEL, true);
	}
}

public void OnPluginEnd()
{
	DestroyOwnedSnowEntities();
}

public void OnMapStart()
{
	g_bMapRunning = true;
	g_bMusicOn = false;
	g_iSnowEntCount = 0;

	for (int i = 0; i < MAX_SNOW_TILES; i++)
	{
		g_iSnowEntRefs[i] = INVALID_ENT_REFERENCE;
	}

	PrecacheSound(MUSIC, true);
	PrecacheModel(SNOW_SPRITE_MODEL, true);

	for (int i = 1; i <= MaxClients; i++)
	{
		g_iSpamBlock[i] = 0;
	}
}

public void OnMapEnd()
{
	g_bMapRunning = false;
	g_bMusicOn = false;
	g_iSnowEntCount = 0;

	delete g_hMusicTimer;
	delete g_hSnowDelayTimer;
}

public void OnConfigsExecuted()
{
	GetCVars();
	UpdateRoundHook();
	SetupMsgTimer();

	if (g_bMapRunning && g_bCvarSnow && g_iSnowEntCount == 0)
	{
		ScheduleSnowRebuild(0.3);
	}
}

public void XM_ev_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
	if (g_bCvarSnow)
	{
		ScheduleSnowRebuild(0.3);
	}
}

public Action Command_ReloadSnow(int client, int args)
{
	if (!g_bCvarSnow)
	{
		ReplyToCommand(client, "%sSnowfall is currently disabled (xmas_snow 0).", TAG);
		return Plugin_Handled;
	}

	ScheduleSnowRebuild(0.1);
	ReplyToCommand(client, "%sRebuilding snowfall grid across the map...", TAG);
	return Plugin_Handled;
}

void ScheduleSnowRebuild(float delay)
{
	delete g_hSnowDelayTimer;

	// Remove old entities FIRST, then wait a brief delay before spawning new ones.
	// In L4D2's client code, CClient_Precipitation::~CClient_Precipitation() calls
	// SnowFallManagerDestroy(), which wipes the global CSnowFallManager singleton.
	// Separating destroy and create prevents a race that would wipe out the new snow.
	ClearExistingPrecipitation();

	if (g_bCvarSnow)
	{
		g_hSnowDelayTimer = CreateTimer(delay, XM_t_CreateSnowFall, _, TIMER_FLAG_NO_MAPCHANGE);
	}
}

void ClearExistingPrecipitation()
{
	if (g_bCvarSnowFix)
	{
		int iEnt = -1;
		while ((iEnt = FindEntityByClassname(iEnt, "func_precipitation")) != INVALID_ENT_REFERENCE)
		{
			AcceptEntityInput(iEnt, "Kill");
		}
	}
	else
	{
		DestroyOwnedSnowEntities();
	}

	if (g_bCvarRemoveBlockers)
	{
		int iBlocker = -1;
		while ((iBlocker = FindEntityByClassname(iBlocker, "func_precipitation_blocker")) != INVALID_ENT_REFERENCE)
		{
			AcceptEntityInput(iBlocker, "Kill");
		}
	}

	g_iSnowEntCount = 0;
	for (int i = 0; i < MAX_SNOW_TILES; i++)
	{
		g_iSnowEntRefs[i] = INVALID_ENT_REFERENCE;
	}
}

void DestroyOwnedSnowEntities()
{
	for (int i = 0; i < g_iSnowEntCount; i++)
	{
		int iEnt = EntRefToEntIndex(g_iSnowEntRefs[i]);
		if (iEnt != INVALID_ENT_REFERENCE && IsValidEntity(iEnt))
		{
			AcceptEntityInput(iEnt, "Kill");
		}
		g_iSnowEntRefs[i] = INVALID_ENT_REFERENCE;
	}
	g_iSnowEntCount = 0;
}

public Action XM_t_CreateSnowFall(Handle timer)
{
	g_hSnowDelayTimer = null;

	if (!g_bCvarSnow || !g_bMapRunning)
	{
		return Plugin_Stop;
	}

	PrecacheModel(SNOW_SPRITE_MODEL, true);

	float vWorldMins[3], vWorldMaxs[3];
	GetEntPropVector(0, Prop_Data, "m_WorldMins", vWorldMins);
	GetEntPropVector(0, Prop_Data, "m_WorldMaxs", vWorldMaxs);

	float fMinX = vWorldMins[0] - SNOW_WORLD_PADDING;
	float fMaxX = vWorldMaxs[0] + SNOW_WORLD_PADDING;
	float fMinY = vWorldMins[1] - SNOW_WORLD_PADDING;
	float fMaxY = vWorldMaxs[1] + SNOW_WORLD_PADDING;
	float fMinZ = vWorldMins[2] - SNOW_WORLD_PADDING;
	float fMaxZ = vWorldMaxs[2] + SNOW_WORLD_PADDING;

	float fSizeX = fMaxX - fMinX;
	float fSizeY = fMaxY - fMinY;
	float fSizeZ = fMaxZ - fMinZ;

	if (fSizeX < 128.0) fSizeX = 128.0;
	if (fSizeY < 128.0) fSizeY = 128.0;
	if (fSizeZ < 128.0) fSizeZ = 128.0;

	// Subdivide the map into a 3x3..5x5 grid (9..25 tiles, under client MAX_SNOW_LIST=32).
	// Why a grid instead of 1 giant box?
	// 1. Each tile uses a sprite model (mod_sprite) + SOLID_BBOX + FSOLID_NOT_SOLID so
	//    CSnowFallManager::StandingInSnowVolume() hits via ClipRayToBBox (startsolid=true),
	//    enabling SNOWFALL_AROUND_PLAYER (full 500 particles/sec around the player)
	//    instead of wasting >99% of spawns across the entire map.
	// 2. Distant tiles along the player's view are outside r_SnowInsideRadius (256u),
	//    causing CSnowFallManager::FindSnowVolumes() to set m_bRayParticles=true,
	//    which activates CreateSnowParticlesRay() to fill the distant scenery up to 8192u!
	int iGridX = RoundToCeil(fSizeX / SNOW_TILE_TARGET);
	int iGridY = RoundToCeil(fSizeY / SNOW_TILE_TARGET);

	if (iGridX < SNOW_GRID_MIN) iGridX = SNOW_GRID_MIN;
	else if (iGridX > SNOW_GRID_MAX) iGridX = SNOW_GRID_MAX;

	if (iGridY < SNOW_GRID_MIN) iGridY = SNOW_GRID_MIN;
	else if (iGridY > SNOW_GRID_MAX) iGridY = SNOW_GRID_MAX;

	float fTileW = fSizeX / float(iGridX);
	float fTileD = fSizeY / float(iGridY);

	char sDensity[12];
	IntToString(g_iCvarDensity, sDensity, sizeof(sDensity));

	float fMinSpeed = g_fCvarMinSpeed;
	float fMaxSpeed = g_fCvarMaxSpeed;
	if (fMaxSpeed < fMinSpeed)
	{
		float fTmp = fMinSpeed;
		fMinSpeed = fMaxSpeed;
		fMaxSpeed = fTmp;
	}

	// IMPORTANT (verified in L4D2 c_baseentity.h & c_effects.cpp):
	// C_BaseEntity::WorldAlignMins()/WorldAlignMaxs() return raw m_vecMins/m_vecMaxs
	// WITHOUT adding GetAbsOrigin()! Therefore, func_precipitation MUST stay at origin
	// (0, 0, 0) while m_vecMins/m_vecMaxs hold the tile's WORLD-SPACE coordinates.
	// At origin (0,0,0), WorldAlignMins/Maxs, ClipRayToBBox, and GetRenderBounds all
	// agree identically in world space!
	float vZero[3] = { 0.0, 0.0, 0.0 };
	float vTileMins[3], vTileMaxs[3];
	vTileMins[2] = fMinZ;
	vTileMaxs[2] = fMaxZ;

	g_iSnowEntCount = 0;

	for (int ix = 0; ix < iGridX; ix++)
	{
		vTileMins[0] = fMinX + float(ix) * fTileW - SNOW_TILE_OVERLAP;
		vTileMaxs[0] = fMinX + float(ix + 1) * fTileW + SNOW_TILE_OVERLAP;

		for (int iy = 0; iy < iGridY; iy++)
		{
			if (g_iSnowEntCount >= MAX_SNOW_TILES)
			{
				break;
			}

			vTileMins[1] = fMinY + float(iy) * fTileD - SNOW_TILE_OVERLAP;
			vTileMaxs[1] = fMinY + float(iy + 1) * fTileD + SNOW_TILE_OVERLAP;

			int iEnt = CreateSnowTile(vZero, vZero, vTileMins, vTileMaxs, sDensity, fMinSpeed, fMaxSpeed);
			if (iEnt != -1)
			{
				g_iSnowEntRefs[g_iSnowEntCount++] = EntIndexToEntRef(iEnt);
			}
		}
	}

	return Plugin_Stop;
}

int CreateSnowTile(const float vCenter[3], const float vAngles[3], const float vLocalMins[3], const float vLocalMaxs[3], const char[] sDensity, float fMinSpeed, float fMaxSpeed)
{
	int iEnt = CreateEntityByName("func_precipitation");
	if (iEnt == -1)
	{
		return -1;
	}

	DispatchKeyValue(iEnt, "model", SNOW_SPRITE_MODEL);
	DispatchKeyValue(iEnt, "preciptype", "3");
	DispatchKeyValue(iEnt, "renderamt", sDensity);
	DispatchKeyValue(iEnt, "rendercolor", g_sCvarColor);
	DispatchKeyValueFloat(iEnt, "minSpeed", fMinSpeed);
	DispatchKeyValueFloat(iEnt, "maxSpeed", fMaxSpeed);

	DispatchSpawn(iEnt);
	ActivateEntity(iEnt);

	// Set SOLID_BBOX + FSOLID_NOT_SOLID AFTER DispatchSpawn (Spawn resets solid & bounds).
	// FSOLID_NOT_SOLID prevents all gameplay/physics collision while still allowing
	// CSnowFallManager::StandingInSnowVolume() -> ClipRayToBBox() to detect the player inside.
	SetEntProp(iEnt, Prop_Send, "m_nSolidType", SOLID_BBOX);
	SetEntProp(iEnt, Prop_Send, "m_usSolidFlags", FSOLID_NOT_SOLID);
	SetEntPropVector(iEnt, Prop_Send, "m_vecMins", vLocalMins);
	SetEntPropVector(iEnt, Prop_Send, "m_vecMaxs", vLocalMaxs);

	TeleportEntity(iEnt, vCenter, vAngles, NULL_VECTOR);

	// Ensure all snow tiles are always transmitted to all clients regardless of PVS.
	int iFlags = GetEdictFlags(iEnt);
	iFlags = (iFlags & ~FL_EDICT_PVSCHECK) | FL_EDICT_ALWAYS;
	SetEdictFlags(iEnt, iFlags);

	return iEnt;
}

public Action Command_XmasParty(int client, int args)
{
	if (client > 0)
	{
		if (!g_bMusicOn)
		{
			g_bMusicOn = true;
			EmitSoundToAll(MUSIC);
			delete g_hMusicTimer;
			g_hMusicTimer = CreateTimer(220.0, XM_t_DontLoopSound, _, TIMER_FLAG_NO_MAPCHANGE);
			if (g_bCvarMessages)
			{
				PrintToChatAll("%s%t", TAG, "xMas Enable");

				for (int i = 1; i <= MaxClients; i++)
				{
					if (IsClientInGame(i) && !IsFakeClient(i))
					{
						PrintToChat(i, "%s%N\x01, %t", TAG, i, "xMas Msg");
					}
				}
			}
		}
		else
		{
			StopMidnightTrack();
		}
	}
	return Plugin_Handled;
}

void StopMidnightTrack()
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i) && !IsFakeClient(i))
		{
			StopSound(i, SNDCHAN_AUTO, MUSIC);
		}
	}

	if (g_bCvarMessages)
	{
		PrintToChatAll("%s%t", TAG, "xMas Disable");
	}
	delete g_hMusicTimer;
	g_bMusicOn = false;
}

public Action XM_t_DontLoopSound(Handle timer)
{
	g_hMusicTimer = null;
	StopMidnightTrack();
	return Plugin_Stop;
}

public Action Command_Xmas(int client, int args)
{
	if (!g_bCvarMessages)
	{
		return Plugin_Handled;
	}

	if (client > 0)
	{
		if (g_iSpamBlock[client] >= g_iCvarSendTo)
		{
			PrintToChat(client, "%s%t", TAG, "xMas Limit");
			return Plugin_Handled;
		}

		if (args != 2)
		{
			ReplyToCommand(client, "%s%t", TAG, "zMas Help");
			return Plugin_Handled;
		}

		char sArg[MAX_NAME_LENGTH], sArg2[128];
		GetCmdArg(1, sArg, sizeof(sArg));
		GetCmdArg(2, sArg2, sizeof(sArg2));

		char sTargetName[MAX_TARGET_LENGTH];
		int iPlayersList[MAXPLAYERS + 1];
		bool bTnIsMl;
		int iPlayersCount = ProcessTargetString(sArg, 0, iPlayersList, sizeof(iPlayersList), COMMAND_FILTER_NO_BOTS, sTargetName, sizeof(sTargetName), bTnIsMl);

		if (iPlayersCount > 0)
		{
			for (int i = 0; i < iPlayersCount; i++)
			{
				int iTarget = iPlayersList[i];
				if (!IsFakeClient(iTarget))
				{
					PrintToChatAll("%s %N \x01- %s! by \x04%N", TAG, iTarget, sArg2, client);
					PrintHintTextToAll("%N - %s! by %N", iTarget, sArg2, client);
					PrintToChat(iTarget, "%s\x01%t", TAG, "zMas Msg", client);
				}
				else
				{
					return Plugin_Handled;
				}
			}
			g_iSpamBlock[client]++;
		}
	}
	return Plugin_Handled;
}

public Action XM_t_PrintGratters(Handle timer)
{
	if (!g_bCvarMessages)
	{
		return Plugin_Continue;
	}

	char sMsg[24];
	int iRandomVal = GetRandomInt(1, 12);

	if (iRandomVal != 12)
	{
		FormatEx(sMsg, sizeof(sMsg), "xMas%d", iRandomVal);

		if (iRandomVal > 2)
		{
			PrintHintTextToAll("%t", sMsg);
		}
		else
		{
			PrintHintTextToAll("%t", sMsg, GetCurrentYear() + 1);
		}
	}
	else
	{
		int iClients[MAXPLAYERS + 1];
		int iCount = 0;

		for (int i = 1; i <= MaxClients; i++)
		{
			if (IsClientInGame(i) && !IsFakeClient(i))
			{
				iClients[iCount++] = i;
			}
		}

		if (iCount < 2)
		{
			return Plugin_Continue;
		}

		int iFirst = iClients[GetRandomInt(0, iCount - 1)];
		int iSecond = iFirst;
		while (iSecond == iFirst)
		{
			iSecond = iClients[GetRandomInt(0, iCount - 1)];
		}

		char sNames[96];
		FormatEx(sNames, sizeof(sNames), "%N, %N\n", iFirst, iSecond);

		iRandomVal = GetRandomInt(3, 8);
		if (iRandomVal == 8)
		{
			iRandomVal = 12;
		}

		FormatEx(sMsg, sizeof(sMsg), "xMas%d", iRandomVal);
		PrintHintTextToAll("%s%t", sNames, sMsg);
	}

	return Plugin_Continue;
}

int GetCurrentYear()
{
	char sYear[16];
	FormatTime(sYear, sizeof(sYear), "%Y", GetTime());
	return StringToInt(sYear);
}

public void OnCVarChange(ConVar convar, const char[] oldValue, const char[] newValue)
{
	GetCVars();
	SetupMsgTimer();
}

public void OnSnowCVarChange(ConVar convar, const char[] oldValue, const char[] newValue)
{
	GetCVars();
	UpdateRoundHook();

	if (g_bMapRunning)
	{
		ScheduleSnowRebuild(0.2);
	}
}

void SetupMsgTimer()
{
	delete g_hMsgTimer;

	if (g_bCvarMessages && g_fCvarTimer > 0.0)
	{
		g_hMsgTimer = CreateTimer(g_fCvarTimer, XM_t_PrintGratters, _, TIMER_REPEAT);
	}
}

void GetCVars()
{
	g_bCvarMessages			= g_cvMessages.BoolValue;
	g_fCvarTimer			= g_cvTimer.FloatValue;
	g_iCvarSendTo			= g_cvSendTo.IntValue;
	g_bCvarSnow				= g_cvSnow.BoolValue;
	g_bCvarSnowFix			= g_cvSnowFix.BoolValue;
	g_bCvarRemoveBlockers	= g_cvSnowRemoveBlockers.BoolValue;
	g_iCvarDensity			= g_cvSnowDensity.IntValue;
	g_fCvarMinSpeed			= g_cvSnowMinSpeed.FloatValue;
	g_fCvarMaxSpeed			= g_cvSnowMaxSpeed.FloatValue;
	g_cvSnowColor.GetString(g_sCvarColor, sizeof(g_sCvarColor));
}

void UpdateRoundHook()
{
	if (g_bCvarSnow && !g_bRoundHooked)
	{
		HookEvent("round_start", XM_ev_RoundStart, EventHookMode_PostNoCopy);
		g_bRoundHooked = true;
	}
	else if (!g_bCvarSnow && g_bRoundHooked)
	{
		UnhookEvent("round_start", XM_ev_RoundStart, EventHookMode_PostNoCopy);
		g_bRoundHooked = false;
	}
}
