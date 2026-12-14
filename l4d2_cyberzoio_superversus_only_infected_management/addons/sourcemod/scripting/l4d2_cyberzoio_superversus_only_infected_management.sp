#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>

// Left 4 Downtown / Left 4 DHooks forward (to scale MaxSpecials in co-op)
forward Action L4D_OnGetScriptValueInt(const char[] key, int &retVal);

// *********************************************************************************
// CONSTANTS
// *********************************************************************************
#define PLUGIN_VERSION "2.6-infected"
#define CVAR_FLAGS     FCVAR_NOTIFY

#define TEAM_SURVIVOR  2
#define TEAM_INFECTED  3

#define ZC_SMOKER      1
#define ZC_BOOMER      2
#define ZC_HUNTER      3
#define ZC_SPITTER     4
#define ZC_JOCKEY      5
#define ZC_CHARGER     6
#define ZC_L4D1_TANK   5
#define ZC_L4D2_TANK   8

static const char g_sSurvivorOnlyModes[23][] =
{
	"coop", "realism", "survival",
	"m60s", "hardcore", "l4d1coop",
	"mutation1", "mutation2", "mutation3", "mutation4",
	"mutation5", "mutation6", "mutation7", "mutation8",
	"mutation9", "mutation10", "mutation16", "mutation17", "mutation20",
	"community1", "community2", "community4", "community5"
};

static const char g_sSiNames[9][] =
{
	"none", "smoker", "boomer", "hunter", "spitter", "jockey", "charger", "witch", "tank"
};

static const char g_sL4D1Limits[4][] =
{
	"none", "z_gas_limit", "z_exploding_limit", "z_hunter_limit"
};

// Fixed order: index 5 = jockey (ZC_JOCKEY), index 6 = charger (ZC_CHARGER)
static const char g_sL4D2Limits[7][] =
{
	"none",
	"z_versus_smoker_limit",
	"z_versus_boomer_limit",
	"z_versus_hunter_limit",
	"z_versus_spitter_limit",
	"z_versus_jockey_limit",
	"z_versus_charger_limit"
};

static const char g_sCoopL4D1Limits[3][] =
{
	"z_gas_limit", "z_exploding_limit", "z_hunter_limit"
};

static const char g_sCoopL4D2Limits[6][] =
{
	"z_smoker_limit", "z_boomer_limit", "z_hunter_limit",
	"z_spitter_limit", "z_jockey_limit", "z_charger_limit"
};

// *********************************************************************************
// PLUGIN CONVARS
// *********************************************************************************
ConVar g_cvInfectedLimit;
ConVar g_cvMoreSiBotsVersus;

ConVar g_cvAutoDifficulty;
ConVar g_cvTankHpMulti;
ConVar g_cvSiHpMulti;
ConVar g_cvCiSpMulti;
ConVar g_cvSiSpMore;
ConVar g_cvSiSpMoreDelay;
ConVar g_cvITHordeTimers;

ConVar g_cvTankVersusHealth;
ConVar g_cvTankExpertHealth;
ConVar g_cvTankAdvancedHealth;
ConVar g_cvTankNormalHealth;
ConVar g_cvTankEasyHealth;

ConVar g_cvCIMobSpawnFinaleSize;
ConVar g_cvCIMobSpawnMaxSize;
ConVar g_cvCIMobSpawnMinSize;
ConVar g_cvCIMegaMobSize;
ConVar g_cvCICommonMobLimit;
ConVar g_cvCIBackgroundMobSize;

ConVar g_cvITMobSpawnMaxIntervalEasy;
ConVar g_cvITMobSpawnMaxIntervalNormal;
ConVar g_cvITMobSpawnMaxIntervalHard;
ConVar g_cvITMobSpawnMaxIntervalExpert;
ConVar g_cvITMobSpawnMinIntervalEasy;
ConVar g_cvITMobSpawnMinIntervalNormal;
ConVar g_cvITMobSpawnMinIntervalHard;
ConVar g_cvITMobSpawnMinIntervalExpert;

ConVar g_cvITMegaMobSpawnMaxInterval;
ConVar g_cvITMegaMobSpawnMinInterval;
ConVar g_cvITDirectorSpecialRespawnInterval;
ConVar g_cvITDirectorSpecialBattlefieldRespawnInterval;
ConVar g_cvITDirectorSpecialFinaleOfferLength;
ConVar g_cvITDirectorSpecialInitialSpawnDelayMax;
ConVar g_cvITDirectorSpecialInitialSpawnDelayMaxExtra;
ConVar g_cvITDirectorSpecialInitialSpawnDelayMin;
ConVar g_cvITDirectorSpecialOriginalOfferLength;

ConVar g_cvSISmokerHealth;
ConVar g_cvSIHunterHealth;
ConVar g_cvSIBoomerHealth;
ConVar g_cvSISpitterHealth;
ConVar g_cvSIChargerHealth;
ConVar g_cvSIJockeyHealth;

// *********************************************************************************
// ENGINE CONVARS (CACHED)
// *********************************************************************************
ConVar g_cvL4DInfectedLimit;
ConVar g_cvGhostDelayMax;
ConVar g_cvL4DHooks;
ConVar g_cvL4DTown;
ConVar g_cvGameType;
ConVar g_cvDifficulty;

ConVar g_cvSmokerHealth;
ConVar g_cvBoomerHealth;
ConVar g_cvHunterHealth;
ConVar g_cvSpitterHealth;
ConVar g_cvJockeyHealth;
ConVar g_cvChargerHealth;
ConVar g_cvTankHealth;
ConVar g_cvMinionLimit;

ConVar g_cvSzMobSpawnFinale;
ConVar g_cvSzMobSpawnMax;
ConVar g_cvSzMobSpawnMin;
ConVar g_cvSzMobMega;
ConVar g_cvSzMobLimit;
ConVar g_cvSzBGLimit;

ConVar g_cvIntvlMobSpawnMaxEasy;
ConVar g_cvIntvlMobSpawnMaxNormal;
ConVar g_cvIntvlMobSpawnMaxHard;
ConVar g_cvIntvlMobSpawnMaxExpert;
ConVar g_cvIntvlMobSpawnMinEasy;
ConVar g_cvIntvlMobSpawnMinNormal;
ConVar g_cvIntvlMobSpawnMinHard;
ConVar g_cvIntvlMobSpawnMinExpert;
ConVar g_cvIntvlMobMegaSpawnMax;
ConVar g_cvIntvlMobMegaSpawnMin;
ConVar g_cvDirectSpecialRespawn;
ConVar g_cvDirectSpecialFinalRespawn;
ConVar g_cvDirectSpecialFinalOffer;
ConVar g_cvDirectSpecialSpawnDelayMax;
ConVar g_cvDirectSpecialSpawnDelayMaxExtra;
ConVar g_cvDirectSpecialSpawnDelayMin;
ConVar g_cvDirectSpecialOriginalOffer;

// *********************************************************************************
// STATE
// *********************************************************************************
char g_sGameMode[32];
char g_sGameName[16];
bool g_bL4D1 = false;
bool g_bInfectedAllowed = false;
bool g_bRoundStarted = false;

Handle g_hSubDirector = null;
Handle g_hDifficultyTimer = null;

float g_fSiTimes[MAXPLAYERS + 1];
int g_iMaxSpecials = 2;

public Plugin myinfo =
{
	name        = "[L4D2] CyberZoio SuperVersus Only Infected Management",
	author      = "DDRKhat, Marcus101RR, Merudo, Foxhound27, Senip, RainyDagger, Shao, CyberZoio",
	description = "Manages Infected limits, dynamic difficulty scaling, and extra SI bot spawning for 5+ survivor servers.",
	version     = PLUGIN_VERSION,
	url         = "https://forums.alliedmods.net/showthread.php?p=2704058#post2704058"
};

// *********************************************************************************
// PLUGIN LIFECYCLE
// *********************************************************************************
public void OnPluginStart()
{
	GetGameFolderName(g_sGameName, sizeof(g_sGameName));
	g_bL4D1 = StrEqual(g_sGameName, "left4dead", false);

	CreateConVar("sm_superversus_version", PLUGIN_VERSION, "L4D Super Versus (Infected Only)", CVAR_FLAGS | FCVAR_DONTRECORD);

	g_cvL4DInfectedLimit = FindConVar("z_max_player_zombies");
	g_cvInfectedLimit = CreateConVar("l4d_infected_limit", "4", "Max amount of infected (will not affect co-op bots)", CVAR_FLAGS, true, 4.0, true, 24.0);

	if (g_cvL4DInfectedLimit != null)
	{
		g_cvL4DInfectedLimit.SetBounds(ConVarBound_Upper, true, 24.0);
		g_cvL4DInfectedLimit.AddChangeHook(OnInfectedChanged);
	}
	g_cvInfectedLimit.AddChangeHook(OnInfectedChanged);

	g_cvTankVersusHealth   = CreateConVar("tank_health_versus",   "6000.0", "Sets the default health for a tank on Versus.", CVAR_FLAGS, true, 1.0);
	g_cvTankExpertHealth   = CreateConVar("tank_health_expert",   "8000.0", "Sets the default health for a tank on Expert.", CVAR_FLAGS, true, 1.0);
	g_cvTankAdvancedHealth = CreateConVar("tank_health_advanced", "8000.0", "Sets the default health for a tank on Hard.", CVAR_FLAGS, true, 1.0);
	g_cvTankNormalHealth   = CreateConVar("tank_health_normal",   "4000.0", "Sets the default health for a tank on Normal.", CVAR_FLAGS, true, 1.0);
	g_cvTankEasyHealth     = CreateConVar("tank_health_easy",     "3000.0", "Sets the default health for a tank on Easy.", CVAR_FLAGS, true, 1.0);

	g_cvCIMobSpawnFinaleSize = CreateConVar("ci_mob_spawn_finale_size", "20.0", "Sets the finale mob size.", CVAR_FLAGS, true, 1.0);
	g_cvCIMobSpawnMaxSize    = CreateConVar("ci_mob_spawn_max_size",    "30.0", "Sets the max mob size.", CVAR_FLAGS, true, 1.0);
	g_cvCIMobSpawnMinSize    = CreateConVar("ci_mob_spawn_min_size",    "10.0", "Sets the min mob size.", CVAR_FLAGS, true, 1.0);
	g_cvCIMegaMobSize        = CreateConVar("ci_mega_mob_size",         "50.0", "Sets the mega mob size.", CVAR_FLAGS, true, 1.0);
	g_cvCICommonMobLimit     = CreateConVar("ci_common_mob_limit_size", "30.0", "Sets the max mobs able to spawn.", CVAR_FLAGS, true, 1.0);
	g_cvCIBackgroundMobSize  = CreateConVar("ci_background_mob_size",   "20.0", "Sets the mobs spawned in the background of an area.", CVAR_FLAGS, true, 1.0);

	g_cvITMobSpawnMaxIntervalEasy                  = CreateConVar("it_mob_spawn_max_interval_easy", "240.0", "Base max mob spawn interval on Easy.", CVAR_FLAGS, true, 1.0);
	g_cvITMobSpawnMaxIntervalNormal                = CreateConVar("it_mob_spawn_max_interval_normal", "180.0", "Base max mob spawn interval on Normal.", CVAR_FLAGS, true, 1.0);
	g_cvITMobSpawnMaxIntervalHard                  = CreateConVar("it_mob_spawn_max_interval_hard", "180.0", "Base max mob spawn interval on Hard.", CVAR_FLAGS, true, 1.0);
	g_cvITMobSpawnMaxIntervalExpert                = CreateConVar("it_mob_spawn_max_interval_expert", "180.0", "Base max mob spawn interval on Expert.", CVAR_FLAGS, true, 1.0);
	g_cvITMobSpawnMinIntervalEasy                  = CreateConVar("it_mob_spawn_min_interval_easy", "120.0", "Base min mob spawn interval on Easy.", CVAR_FLAGS, true, 1.0);
	g_cvITMobSpawnMinIntervalNormal                = CreateConVar("it_mob_spawn_min_interval_normal", "90.0", "Base min mob spawn interval on Normal.", CVAR_FLAGS, true, 1.0);
	g_cvITMobSpawnMinIntervalHard                  = CreateConVar("it_mob_spawn_min_interval_hard", "90.0", "Base min mob spawn interval on Hard.", CVAR_FLAGS, true, 1.0);
	g_cvITMobSpawnMinIntervalExpert                = CreateConVar("it_mob_spawn_min_interval_expert", "90.0", "Base min mob spawn interval on Expert.", CVAR_FLAGS, true, 1.0);
	g_cvITMegaMobSpawnMaxInterval                  = CreateConVar("it_mega_mob_spawn_max_interval", "900.0", "Base max mega mob spawn interval.", CVAR_FLAGS, true, 1.0);
	g_cvITMegaMobSpawnMinInterval                  = CreateConVar("it_mega_mob_spawn_min_interval", "420.0", "Base min mega mob spawn interval.", CVAR_FLAGS, true, 1.0);
	g_cvITDirectorSpecialRespawnInterval           = CreateConVar("it_director_special_respawn_interval", "45.0", "Base director special respawn interval.", CVAR_FLAGS, true, 1.0);
	g_cvITDirectorSpecialBattlefieldRespawnInterval = CreateConVar("it_director_special_battlefield_respawn_interval", "10.0", "Base director special battlefield respawn interval.", CVAR_FLAGS, true, 1.0);
	g_cvITDirectorSpecialFinaleOfferLength         = CreateConVar("it_director_special_finale_offer_length", "10.0", "Base director special finale offer length.", CVAR_FLAGS, true, 1.0);
	g_cvITDirectorSpecialInitialSpawnDelayMax      = CreateConVar("it_director_special_initial_spawn_delay_max", "60.0", "Base director special initial spawn delay max.", CVAR_FLAGS, true, 1.0);
	g_cvITDirectorSpecialInitialSpawnDelayMaxExtra = CreateConVar("it_director_special_initial_spawn_delay_max_extra", "180.0", "Base director special initial spawn delay max extra.", CVAR_FLAGS, true, 1.0);
	g_cvITDirectorSpecialInitialSpawnDelayMin      = CreateConVar("it_director_special_initial_spawn_delay_min", "30.0", "Base director special initial spawn delay min.", CVAR_FLAGS, true, 1.0);
	g_cvITDirectorSpecialOriginalOfferLength       = CreateConVar("it_director_special_original_offer_length", "30.0", "Base director special original offer length.", CVAR_FLAGS, true, 1.0);

	g_cvSISmokerHealth  = CreateConVar("si_smoker_health",  "250.0", "Base Smoker health.", CVAR_FLAGS, true, 1.0);
	g_cvSIHunterHealth  = CreateConVar("si_hunter_health",  "250.0", "Base Hunter health.", CVAR_FLAGS, true, 1.0);
	g_cvSIBoomerHealth  = CreateConVar("si_boomer_health",  "50.0",  "Base Boomer health.", CVAR_FLAGS, true, 1.0);
	g_cvSISpitterHealth = CreateConVar("si_spitter_health", "100.0", "Base Spitter health.", CVAR_FLAGS, true, 1.0);
	g_cvSIChargerHealth = CreateConVar("si_charger_health", "600.0", "Base Charger health.", CVAR_FLAGS, true, 1.0);
	g_cvSIJockeyHealth  = CreateConVar("si_jockey_health",  "325.0", "Base Jockey health.", CVAR_FLAGS, true, 1.0);

	g_cvMoreSiBotsVersus = CreateConVar("l4d_versus_si_more", "1", "If less infected players than l4d_infected_limit in versus/scavenge, spawn SI bots?", CVAR_FLAGS, true, 0.0, true, 1.0);

	g_cvAutoDifficulty = CreateConVar("director_auto_difficulty", "1",    "Enable dynamic infected difficulty scaling for 5+ survivors.", CVAR_FLAGS, true, 0.0, true, 1.0);
	g_cvTankHpMulti    = CreateConVar("director_tank_hpmulti",    "0.25", "Tank HP multiplier per extra survivor: 1 + multi * (survivors - 4). Requires director_auto_difficulty 1.", CVAR_FLAGS, true, 0.0, true, 1.0);
	g_cvSiHpMulti      = CreateConVar("director_si_hpmulti",      "0.00", "SI HP multiplier per extra survivor: 1 + multi * (survivors - 4). Requires director_auto_difficulty 1.", CVAR_FLAGS, true, 0.0, true, 1.0);
	g_cvCiSpMulti      = CreateConVar("director_ci_multi",        "0.25", "Common infected & horde multiplier per extra survivor: 1 + multi * (survivors - 4). Requires director_auto_difficulty 1.", CVAR_FLAGS, true, 0.0, true, 1.0);
	g_cvSiSpMore       = CreateConVar("director_si_more",         "1",    "In co-op, spawn 1 more SI per extra survivor? Requires director_auto_difficulty 1 and Left 4 Downtown/Left 4 DHooks.", CVAR_FLAGS, true, 0.0, true, 1.0);
	g_cvSiSpMoreDelay  = CreateConVar("director_si_more_delay",   "5",    "Delay in seconds added to z_ghost_delay_max for extra SI bots spawning in versus.", CVAR_FLAGS, true, 0.0);
	g_cvITHordeTimers  = CreateConVar("director_horde_timers",    "1",    "Choose whether director_ci_multi also scales mob/special spawn intervals.", CVAR_FLAGS, true, 0.0, true, 1.0);

	// Cache engine ConVars
	g_cvGhostDelayMax                   = FindConVar("z_ghost_delay_max");
	g_cvL4DHooks                        = FindConVar("left4dhooks_version");
	g_cvL4DTown                         = FindConVar("left4downtown_version");
	g_cvGameType                        = FindConVar("mp_gamemode");
	g_cvDifficulty                      = FindConVar("z_difficulty");
	g_cvSmokerHealth                    = FindConVar("z_gas_health");
	g_cvBoomerHealth                    = FindConVar("z_exploding_health");
	g_cvHunterHealth                    = FindConVar("z_hunter_health");
	g_cvSpitterHealth                   = FindConVar("z_spitter_health");
	g_cvJockeyHealth                    = FindConVar("z_jockey_health");
	g_cvChargerHealth                   = FindConVar("z_charger_health");
	g_cvTankHealth                      = FindConVar("z_tank_health");
	g_cvMinionLimit                     = FindConVar("z_minion_limit");
	g_cvSzMobSpawnFinale                = FindConVar("z_mob_spawn_finale_size");
	g_cvSzMobSpawnMax                   = FindConVar("z_mob_spawn_max_size");
	g_cvSzMobSpawnMin                   = FindConVar("z_mob_spawn_min_size");
	g_cvSzMobMega                       = FindConVar("z_mega_mob_size");
	g_cvSzMobLimit                      = FindConVar("z_common_limit");
	g_cvSzBGLimit                       = FindConVar("z_background_limit");
	g_cvIntvlMobSpawnMaxEasy            = FindConVar("z_mob_spawn_max_interval_easy");
	g_cvIntvlMobSpawnMaxNormal          = FindConVar("z_mob_spawn_max_interval_normal");
	g_cvIntvlMobSpawnMaxHard            = FindConVar("z_mob_spawn_max_interval_hard");
	g_cvIntvlMobSpawnMaxExpert          = FindConVar("z_mob_spawn_max_interval_expert");
	g_cvIntvlMobSpawnMinEasy            = FindConVar("z_mob_spawn_min_interval_easy");
	g_cvIntvlMobSpawnMinNormal          = FindConVar("z_mob_spawn_min_interval_normal");
	g_cvIntvlMobSpawnMinHard            = FindConVar("z_mob_spawn_min_interval_hard");
	g_cvIntvlMobSpawnMinExpert          = FindConVar("z_mob_spawn_min_interval_expert");
	g_cvIntvlMobMegaSpawnMax            = FindConVar("z_mega_mob_spawn_max_interval");
	g_cvIntvlMobMegaSpawnMin            = FindConVar("z_mega_mob_spawn_min_interval");
	g_cvDirectSpecialRespawn            = FindConVar("director_special_respawn_interval");
	g_cvDirectSpecialFinalRespawn       = FindConVar("director_special_battlefield_respawn_interval");
	g_cvDirectSpecialFinalOffer         = FindConVar("director_special_finale_offer_length");
	g_cvDirectSpecialSpawnDelayMax      = FindConVar("director_special_initial_spawn_delay_max");
	g_cvDirectSpecialSpawnDelayMaxExtra = FindConVar("director_special_initial_spawn_delay_max_extra");
	g_cvDirectSpecialSpawnDelayMin      = FindConVar("director_special_initial_spawn_delay_min");
	g_cvDirectSpecialOriginalOffer      = FindConVar("director_special_original_offer_length");

	HookEvent("player_spawn", Event_PlayerSpawn, EventHookMode_Post);
	HookEvent("player_team", Event_PlayerTeam, EventHookMode_Post);
	HookEvent("player_left_start_area", Event_PlayerLeftStartArea, EventHookMode_Post);
	HookEvent("player_left_checkpoint", Event_PlayerLeftStartArea, EventHookMode_Post);
	HookEvent("tank_spawn", Event_TankSpawn, EventHookMode_Post);
	HookEvent("round_start", Event_RoundStart, EventHookMode_PostNoCopy);
	HookEvent("round_end", Event_RoundEnd, EventHookMode_Pre);
	HookEvent("difficulty_changed", Event_Difficulty, EventHookMode_PostNoCopy);

	AutoExecConfig(true, "l4d2_cyberzoio_superversus_only_infected_management");
}

public void OnConfigsExecuted()
{
	RefreshGameMode();

	if (g_cvL4DInfectedLimit != null)
	{
		g_cvL4DInfectedLimit.IntValue = g_cvInfectedLimit.IntValue;
	}

	if (g_cvAutoDifficulty.BoolValue)
	{
		ScheduleDifficultyUpdate(2.0);
	}
}

public void OnPluginEnd()
{
	GameEnd();
}

public void OnInfectedChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	if (g_cvL4DInfectedLimit != null && g_cvL4DInfectedLimit.IntValue != g_cvInfectedLimit.IntValue)
	{
		g_cvL4DInfectedLimit.IntValue = g_cvInfectedLimit.IntValue;
	}
}

bool HasL4DT()
{
	if (g_cvL4DHooks == null)
	{
		g_cvL4DHooks = FindConVar("left4dhooks_version");
	}
	if (g_cvL4DTown == null)
	{
		g_cvL4DTown = FindConVar("left4downtown_version");
	}
	return (g_cvL4DHooks != null || g_cvL4DTown != null);
}

void RefreshGameMode()
{
	if (g_cvGameType != null)
	{
		g_cvGameType.GetString(g_sGameMode, sizeof(g_sGameMode));
	}
	else
	{
		g_sGameMode[0] = '\0';
	}
	g_bInfectedAllowed = AreInfectedAllowed();
}

public void OnMapStart()
{
	RefreshGameMode();
}

public void OnMapEnd()
{
	GameEnd();
}

public void Event_RoundEnd(Event event, const char[] name, bool dontBroadcast)
{
	GameEnd();
}

void GameEnd()
{
	delete g_hSubDirector;
	delete g_hDifficultyTimer;
	ResetSiQueue();
	g_bRoundStarted = false;
}

public void Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
	RefreshGameMode();
	ResetSiQueue();
	g_bRoundStarted = true;

	if (g_cvAutoDifficulty.BoolValue)
	{
		ScheduleDifficultyUpdate(5.0);
	}
}

// *********************************************************************************
// INFECTED SPAWN & DIFFICULTY HOOKS
// *********************************************************************************
public void Event_PlayerSpawn(Event event, const char[] name, bool dontBroadcast)
{
	int client = GetClientOfUserId(event.GetInt("userid"));
	if (!IsValidClient(client))
	{
		return;
	}

	int team = GetClientTeam(client);

	if (team == TEAM_INFECTED)
	{
		ApplyInfectedSpawnHealth(client);

		// Brief invulnerability for spawned SI bots in versus/scavenge so they don't immediately die on spawn
		if (g_bInfectedAllowed && g_cvMoreSiBotsVersus.BoolValue && IsFakeClient(client))
		{
			SetGodMode(client, 0.1);
		}

		// When an SI bot spawns, clear the oldest entry from the spawn queue
		if (IsFakeClient(client))
		{
			int oldestSi = GetOldestSi();
			if (oldestSi != -1)
			{
				g_fSiTimes[oldestSi] = 0.0;
			}
		}
	}
	else if (team == TEAM_SURVIVOR)
	{
		// Survivor count may have changed -> refresh infected difficulty scaling
		if (g_cvAutoDifficulty.BoolValue)
		{
			ScheduleDifficultyUpdate(3.0);
		}
	}
}

public void Event_PlayerTeam(Event event, const char[] name, bool dontBroadcast)
{
	if (!g_cvAutoDifficulty.BoolValue)
	{
		return;
	}

	int team = event.GetInt("team");
	int oldTeam = event.GetInt("oldteam");
	if (team == TEAM_SURVIVOR || oldTeam == TEAM_SURVIVOR)
	{
		ScheduleDifficultyUpdate(3.0);
	}
}

public void OnClientDisconnect(int client)
{
	if (g_cvAutoDifficulty.BoolValue && IsClientInGame(client) && GetClientTeam(client) == TEAM_SURVIVOR)
	{
		ScheduleDifficultyUpdate(3.0);
	}
}

public void Event_Difficulty(Event event, const char[] name, bool dontBroadcast)
{
	if (g_cvAutoDifficulty.BoolValue)
	{
		ScheduleDifficultyUpdate(2.0);
	}
}

public void Event_TankSpawn(Event event, const char[] name, bool dontBroadcast)
{
	if (g_cvAutoDifficulty.BoolValue)
	{
		CreateTimer(1.0, Timer_SetTankHp, event.GetInt("userid"), TIMER_FLAG_NO_MAPCHANGE);
	}
}

public Action Timer_SetTankHp(Handle timer, int userid)
{
	int client = GetClientOfUserId(userid);
	if (!IsValidClient(client) || !IsPlayerAlive(client) || GetClientTeam(client) != TEAM_INFECTED)
	{
		return Plugin_Stop;
	}

	int tankClass = g_bL4D1 ? ZC_L4D1_TANK : ZC_L4D2_TANK;
	if (GetClientZC(client) != tankClass)
	{
		return Plugin_Stop;
	}

	if (g_cvTankHealth != null && g_cvTankHealth.IntValue > 0)
	{
		int hp = g_cvTankHealth.IntValue;
		SetEntProp(client, Prop_Send, "m_iMaxHealth", hp);
		SetEntProp(client, Prop_Send, "m_iHealth", hp);
		SetEntityHealth(client, hp);
	}

	return Plugin_Stop;
}

void ApplyInfectedSpawnHealth(int client)
{
	if (!g_cvAutoDifficulty.BoolValue || !IsPlayerAlive(client))
	{
		return;
	}

	int hp = 0;
	int zc = GetClientZC(client);
	switch (zc)
	{
		case ZC_SMOKER:
		{
			if (g_cvSmokerHealth != null) hp = g_cvSmokerHealth.IntValue;
		}
		case ZC_BOOMER:
		{
			if (g_cvBoomerHealth != null) hp = g_cvBoomerHealth.IntValue;
		}
		case ZC_HUNTER:
		{
			if (g_cvHunterHealth != null) hp = g_cvHunterHealth.IntValue;
		}
		case ZC_SPITTER:
		{
			if (!g_bL4D1 && g_cvSpitterHealth != null) hp = g_cvSpitterHealth.IntValue;
		}
		case ZC_JOCKEY:
		{
			if (!g_bL4D1 && g_cvJockeyHealth != null) hp = g_cvJockeyHealth.IntValue;
		}
		case ZC_CHARGER:
		{
			if (!g_bL4D1 && g_cvChargerHealth != null) hp = g_cvChargerHealth.IntValue;
		}
	}

	if (hp > 0)
	{
		SetEntProp(client, Prop_Send, "m_iMaxHealth", hp);
		SetEntityHealth(client, hp);
	}
}

// *********************************************************************************
// DIRECTOR DIFFICULTY SCALING (INFECTED)
// *********************************************************************************
public Action L4D_OnGetScriptValueInt(const char[] key, int &retVal)
{
	if (!g_bInfectedAllowed && StrEqual(key, "MaxSpecials") && g_cvSiSpMore.BoolValue && g_cvAutoDifficulty.BoolValue)
	{
		retVal = g_iMaxSpecials;
		return Plugin_Handled;
	}
	return Plugin_Continue;
}

void ScheduleDifficultyUpdate(float delay)
{
	delete g_hDifficultyTimer;
	g_hDifficultyTimer = CreateTimer(delay, Timer_Difficulty);
}

public Action Timer_Difficulty(Handle timer)
{
	g_hDifficultyTimer = null;
	if (g_cvAutoDifficulty.BoolValue)
	{
		AutoDifficultyCheck();
	}
	return Plugin_Stop;
}

void AutoDifficultyCheck()
{
	int extraSurvivors = GetSurvivorCount() - 4;
	if (extraSurvivors < 0)
	{
		extraSurvivors = 0; // Never make the game easier if fewer than 4 survivors
	}

	float tankHpMulti = 1.0 + g_cvTankHpMulti.FloatValue * extraSurvivors;
	float baseTankHp = g_cvTankNormalHealth.FloatValue;

	char diffStr[16];
	if (g_cvDifficulty != null)
	{
		g_cvDifficulty.GetString(diffStr, sizeof(diffStr));
	}

	if (g_bInfectedAllowed)
	{
		baseTankHp = g_cvTankVersusHealth.FloatValue;
	}
	else if (StrEqual(diffStr, "Impossible", false))
	{
		baseTankHp = g_cvTankExpertHealth.FloatValue;
	}
	else if (StrEqual(diffStr, "Hard", false))
	{
		baseTankHp = g_cvTankAdvancedHealth.FloatValue;
	}
	else if (StrEqual(diffStr, "Normal", false))
	{
		baseTankHp = g_cvTankNormalHealth.FloatValue;
	}
	else if (StrEqual(diffStr, "Easy", false))
	{
		baseTankHp = g_cvTankEasyHealth.FloatValue;
	}

	SetConVarIntSafe(g_cvTankHealth, RoundToNearest(baseTankHp * tankHpMulti));

	float spawnMulti = 1.0 + g_cvCiSpMulti.FloatValue * extraSurvivors;
	if (spawnMulti < 0.1)
	{
		spawnMulti = 0.1;
	}

	SetConVarIntSafe(g_cvSzMobSpawnFinale, RoundFloat(g_cvCIMobSpawnFinaleSize.FloatValue * spawnMulti));
	SetConVarIntSafe(g_cvSzMobSpawnMax,    RoundFloat(g_cvCIMobSpawnMaxSize.FloatValue * spawnMulti));
	SetConVarIntSafe(g_cvSzMobSpawnMin,    RoundFloat(g_cvCIMobSpawnMinSize.FloatValue * spawnMulti));
	SetConVarIntSafe(g_cvSzMobMega,        RoundFloat(g_cvCIMegaMobSize.FloatValue * spawnMulti));
	SetConVarIntSafe(g_cvSzMobLimit,       RoundFloat(g_cvCICommonMobLimit.FloatValue * spawnMulti));
	SetConVarIntSafe(g_cvSzBGLimit,        RoundFloat(g_cvCIBackgroundMobSize.FloatValue * spawnMulti));

	if (g_cvITHordeTimers.BoolValue)
	{
		SetConVarIntSafe(g_cvIntvlMobSpawnMaxEasy,            RoundToFloor(g_cvITMobSpawnMaxIntervalEasy.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvIntvlMobSpawnMaxNormal,          RoundToFloor(g_cvITMobSpawnMaxIntervalNormal.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvIntvlMobSpawnMaxHard,            RoundToFloor(g_cvITMobSpawnMaxIntervalHard.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvIntvlMobSpawnMaxExpert,          RoundToFloor(g_cvITMobSpawnMaxIntervalExpert.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvIntvlMobSpawnMinEasy,            RoundToFloor(g_cvITMobSpawnMinIntervalEasy.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvIntvlMobSpawnMinNormal,          RoundToFloor(g_cvITMobSpawnMinIntervalNormal.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvIntvlMobSpawnMinHard,            RoundToFloor(g_cvITMobSpawnMinIntervalHard.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvIntvlMobSpawnMinExpert,          RoundToFloor(g_cvITMobSpawnMinIntervalExpert.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvIntvlMobMegaSpawnMax,            RoundToFloor(g_cvITMegaMobSpawnMaxInterval.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvIntvlMobMegaSpawnMin,            RoundToFloor(g_cvITMegaMobSpawnMinInterval.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvDirectSpecialRespawn,            RoundToFloor(g_cvITDirectorSpecialRespawnInterval.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvDirectSpecialFinalRespawn,       RoundToFloor(g_cvITDirectorSpecialBattlefieldRespawnInterval.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvDirectSpecialFinalOffer,         RoundToFloor(g_cvITDirectorSpecialFinaleOfferLength.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvDirectSpecialSpawnDelayMax,      RoundToFloor(g_cvITDirectorSpecialInitialSpawnDelayMax.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvDirectSpecialSpawnDelayMaxExtra, RoundToFloor(g_cvITDirectorSpecialInitialSpawnDelayMaxExtra.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvDirectSpecialSpawnDelayMin,      RoundToFloor(g_cvITDirectorSpecialInitialSpawnDelayMin.FloatValue / spawnMulti));
		SetConVarIntSafe(g_cvDirectSpecialOriginalOffer,      RoundToFloor(g_cvITDirectorSpecialOriginalOfferLength.FloatValue / spawnMulti));
	}

	float siHpMulti = 1.0 + g_cvSiHpMulti.FloatValue * extraSurvivors;
	SetConVarIntSafe(g_cvSmokerHealth,  RoundToCeil(g_cvSISmokerHealth.FloatValue * siHpMulti));
	SetConVarIntSafe(g_cvHunterHealth,  RoundToCeil(g_cvSIHunterHealth.FloatValue * siHpMulti));
	SetConVarIntSafe(g_cvBoomerHealth,  RoundToCeil(g_cvSIBoomerHealth.FloatValue * siHpMulti));
	if (!g_bL4D1)
	{
		SetConVarIntSafe(g_cvSpitterHealth, RoundToCeil(g_cvSISpitterHealth.FloatValue * siHpMulti));
		SetConVarIntSafe(g_cvChargerHealth, RoundToCeil(g_cvSIChargerHealth.FloatValue * siHpMulti));
		SetConVarIntSafe(g_cvJockeyHealth,  RoundToCeil(g_cvSIJockeyHealth.FloatValue * siHpMulti));
	}

	// Increase limit of special infected bots in co-op
	if (!g_bInfectedAllowed && g_cvSiSpMore.BoolValue && HasL4DT() && !StrEqual(g_sGameMode, "survival", false))
	{
		g_iMaxSpecials = 2 + RoundToNearest(extraSurvivors * g_cvSiSpMore.FloatValue);
		SetConVarIntSafe(g_cvMinionLimit, g_iMaxSpecials);

		int siPerClass = RoundToCeil(g_iMaxSpecials / 3.0);
		if (g_bL4D1)
		{
			for (int i = 0; i < sizeof(g_sCoopL4D1Limits); i++)
			{
				SetConVarIntSafe(FindConVar(g_sCoopL4D1Limits[i]), siPerClass);
			}
		}
		else
		{
			for (int i = 0; i < sizeof(g_sCoopL4D2Limits); i++)
			{
				SetConVarIntSafe(FindConVar(g_sCoopL4D2Limits[i]), siPerClass);
			}
		}
	}

	PrintToConsoleAll("[SV] - Tank HP: %.0f%%\tSI HP: %.0f%%\tCI spawn rate: %.0f%%\tMaxSpecials: %d",
		100.0 * tankHpMulti, 100.0 * siHpMulti, 100.0 * spawnMulti, g_iMaxSpecials);
}

// *********************************************************************************
// INFECTED COUNTER FOR VERSUS / SCAVENGE
// *********************************************************************************
public void Event_PlayerLeftStartArea(Event event, const char[] name, bool dontBroadcast)
{
	if (g_hSubDirector == null && g_bInfectedAllowed && AnySurvivorLeftSafeArea())
	{
		g_hSubDirector = CreateTimer(5.0, Timer_BotInfectedCounter, true);
	}
}

public Action Timer_BotInfectedCounter(Handle timer, bool recheck)
{
	g_hSubDirector = null;

	if (!g_bRoundStarted || !g_bInfectedAllowed)
	{
		return Plugin_Stop;
	}

	if (recheck && !AnySurvivorLeftSafeArea())
	{
		return Plugin_Stop; // False start due to round restart
	}

	if (!g_cvMoreSiBotsVersus.BoolValue || GetInfectedCount(false) >= g_cvInfectedLimit.IntValue)
	{
		g_hSubDirector = CreateTimer(10.0, Timer_BotInfectedCounter, false);
		return Plugin_Stop;
	}

	SiSpawnCheck();

	g_hSubDirector = CreateTimer(2.0, Timer_BotInfectedCounter, false);
	return Plugin_Stop;
}

void SiSpawnCheck()
{
	int limit = GetSiQueueLimit();

	// For each missing SI, add to queue
	for (int i = GetInfectedCount(true) + CountSiQueue(); i < limit; i++)
	{
		AddSiToQueue();
	}

	// For each SI over the limit, remove youngest in queue
	for (int i = GetInfectedCount(true) + CountSiQueue(); i > limit; i--)
	{
		int youngestSi = GetYoungestSi();
		if (youngestSi != -1)
		{
			g_fSiTimes[youngestSi] = 0.0;
		}
	}

	// Spawn the oldest ready SI in the queue
	int oldestSi = GetOldestSi();
	float ghostDelay = (g_cvGhostDelayMax != null) ? g_cvGhostDelayMax.FloatValue : 20.0;
	if (oldestSi != -1 && (GetGameTime() - g_fSiTimes[oldestSi]) > ghostDelay + g_cvSiSpMoreDelay.FloatValue)
	{
		SiSpawn();
	}
}

int GetSiQueueLimit()
{
	int limit = g_cvInfectedLimit.IntValue;
	if (limit > sizeof(g_fSiTimes))
	{
		limit = sizeof(g_fSiTimes);
	}
	return limit;
}

void ResetSiQueue()
{
	for (int i = 0; i < sizeof(g_fSiTimes); i++)
	{
		g_fSiTimes[i] = 0.0;
	}
}

int GetOldestSi()
{
	float oldestTime = GetGameTime() + 1.0;
	int oldestIdx = -1;
	int limit = GetSiQueueLimit();

	for (int i = 0; i < limit; i++)
	{
		if (g_fSiTimes[i] > 0.0 && g_fSiTimes[i] < oldestTime)
		{
			oldestIdx = i;
			oldestTime = g_fSiTimes[i];
		}
	}
	return oldestIdx;
}

int GetYoungestSi()
{
	float youngestTime = 0.0;
	int youngestIdx = -1;
	int limit = GetSiQueueLimit();

	for (int i = 0; i < limit; i++)
	{
		if (g_fSiTimes[i] > youngestTime)
		{
			youngestIdx = i;
			youngestTime = g_fSiTimes[i];
		}
	}
	return youngestIdx;
}

void AddSiToQueue()
{
	int limit = GetSiQueueLimit();
	for (int i = 0; i < limit; i++)
	{
		if (g_fSiTimes[i] == 0.0)
		{
			g_fSiTimes[i] = GetGameTime();
			return;
		}
	}
}

int CountSiQueue()
{
	int count = 0;
	int limit = GetSiQueueLimit();
	for (int i = 0; i < limit; i++)
	{
		if (g_fSiTimes[i] > 0.0)
		{
			count++;
		}
	}
	return count;
}

// *********************************************************************************
// SPECIAL INFECTED BOT SPAWNING (VERSUS / SCAVENGE)
// *********************************************************************************
void SiSpawn(int type = -1)
{
	if (type == -1)
	{
		type = PickSiType();
	}
	if (type < 1 || type > 6)
	{
		return;
	}

	// Temporarily mark human infected ghosts/dead players so z_spawn doesn't hijack them
	bool resetGhost[MAXPLAYERS + 1];
	bool resetLife[MAXPLAYERS + 1];
	int oldLifeState[MAXPLAYERS + 1];

	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i) && !IsFakeClient(i) && GetClientTeam(i) == TEAM_INFECTED)
		{
			if (IsPlayerGhost(i))
			{
				resetGhost[i] = true;
				SetGhostStatus(i, false);
			}
			else if (!IsPlayerAlive(i))
			{
				resetLife[i] = true;
				oldLifeState[i] = GetEntProp(i, Prop_Send, "m_lifeState");
				SetEntProp(i, Prop_Send, "m_lifeState", 0);
			}
		}
	}

	int client = GetAnyValidClient();
	if (client > 0)
	{
		int bot = CreateFakeClient("InfectedBot");
		if (bot != 0)
		{
			ChangeClientTeam(bot, TEAM_INFECTED);
			DispatchKeyValue(bot, "classname", "InfectedBot");

			if (g_bL4D1)
			{
				CheatCommand(client, "z_spawn", g_sSiNames[type], "auto");
			}
			else
			{
				CheatCommand(client, "z_spawn_old", g_sSiNames[type], "auto");
			}

			if (IsClientConnected(bot))
			{
				KickClient(bot, "Kicked Fake Bot");
			}
		}
	}

	// Restore human infected players' ghost/life states
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i) && !IsFakeClient(i) && GetClientTeam(i) == TEAM_INFECTED)
		{
			if (resetGhost[i])
			{
				SetGhostStatus(i, true);
			}
			if (resetLife[i])
			{
				SetEntProp(i, Prop_Send, "m_lifeState", oldLifeState[i]);
			}
		}
	}
}

int PickSiType()
{
	int siLeft[7] = { -1, 0, 0, 0, 0, 0, 0 };
	int maxTypes = g_bL4D1 ? 3 : 6;

	int siFromTypes = 0;
	for (int type = 1; type <= maxTypes; type++)
	{
		ConVar cv = g_bL4D1 ? FindConVar(g_sL4D1Limits[type]) : FindConVar(g_sL4D2Limits[type]);
		if (cv != null)
		{
			siLeft[type] = cv.IntValue;
			siFromTypes += siLeft[type];
		}
	}

	int iInfected = g_cvInfectedLimit.IntValue;
	SetConVarIntSafe(g_cvMinionLimit, iInfected);

	if (siFromTypes < iInfected)
	{
		int extraSiPerType = RoundToCeil((iInfected - siFromTypes) / 3.0);
		for (int type = 1; type <= maxTypes; type++)
		{
			siLeft[type] += extraSiPerType;
			ConVar cv = g_bL4D1 ? FindConVar(g_sL4D1Limits[type]) : FindConVar(g_sL4D2Limits[type]);
			SetConVarIntSafe(cv, siLeft[type]);
		}
	}

	// Subtract currently active SI by zombie class (bounds-checked)
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i) && GetClientTeam(i) == TEAM_INFECTED)
		{
			int zc = GetClientZC(i);
			if (zc >= 1 && zc <= maxTypes)
			{
				siLeft[zc]--;
			}
		}
	}

	int nMax = 0;
	int siFree[7];
	for (int type = 1; type <= maxTypes; type++)
	{
		if (siLeft[type] > 0)
		{
			nMax++;
			siFree[nMax] = type;
		}
	}

	if (nMax > 0)
	{
		return siFree[GetRandomInt(1, nMax)];
	}
	return -1;
}

// *********************************************************************************
// HELPERS
// *********************************************************************************
bool AreInfectedAllowed()
{
	for (int i = 0; i < sizeof(g_sSurvivorOnlyModes); i++)
	{
		if (StrEqual(g_sGameMode, g_sSurvivorOnlyModes[i], false))
		{
			return false;
		}
	}
	return true;
}

bool IsValidClient(int client)
{
	return (client >= 1 && client <= MaxClients && IsClientInGame(client));
}

int GetClientZC(int client)
{
	if (!IsValidClient(client))
	{
		return 0;
	}
	return GetEntProp(client, Prop_Send, "m_zombieClass");
}

int GetSurvivorCount()
{
	int count = 0;
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i) && GetClientTeam(i) == TEAM_SURVIVOR)
		{
			count++;
		}
	}
	return count;
}

int GetInfectedCount(bool includeBots)
{
	int count = 0;
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i) && GetClientTeam(i) == TEAM_INFECTED)
		{
			if (!includeBots && IsFakeClient(i))
			{
				continue;
			}
			count++;
		}
	}
	return count;
}

int GetAnyValidClient()
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i) && !IsClientInKickQueue(i))
		{
			return i;
		}
	}
	return -1;
}

bool AnySurvivorLeftSafeArea()
{
	int ent = GetPlayerResourceEntity();
	if (ent != -1 && IsValidEntity(ent) && HasEntProp(ent, Prop_Send, "m_hasAnySurvivorLeftSafeArea"))
	{
		return GetEntProp(ent, Prop_Send, "m_hasAnySurvivorLeftSafeArea") != 0;
	}
	return false;
}

void SetGhostStatus(int client, bool ghost)
{
	SetEntProp(client, Prop_Send, "m_isGhost", ghost ? 1 : 0);
}

bool IsPlayerGhost(int client)
{
	return (GetEntProp(client, Prop_Send, "m_isGhost") != 0);
}

void SetConVarIntSafe(ConVar cv, int value)
{
	if (cv != null)
	{
		cv.IntValue = value;
	}
}

void CheatCommand(int client, const char[] command, const char[] argument1, const char[] argument2)
{
	int userFlags = GetUserFlagBits(client);
	SetUserFlagBits(client, ADMFLAG_ROOT);
	int flags = GetCommandFlags(command);
	SetCommandFlags(command, flags & ~FCVAR_CHEAT);
	FakeClientCommand(client, "%s %s %s", command, argument1, argument2);
	SetCommandFlags(command, flags);
	SetUserFlagBits(client, userFlags);
}

void SetGodMode(int client, float duration)
{
	if (!IsValidClient(client))
	{
		return;
	}

	SetEntProp(client, Prop_Data, "m_takedamage", 0, 1);

	if (duration > 0.0)
	{
		CreateTimer(duration, Timer_Mortal, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
	}
}

public Action Timer_Mortal(Handle timer, int userid)
{
	int client = GetClientOfUserId(userid);
	if (IsValidClient(client))
	{
		SetEntProp(client, Prop_Data, "m_takedamage", 2, 1);
	}
	return Plugin_Stop;
}
