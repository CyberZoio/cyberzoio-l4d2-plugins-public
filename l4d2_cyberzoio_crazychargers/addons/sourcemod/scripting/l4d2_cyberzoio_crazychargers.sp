#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>

#define PLUGIN_VERSION "1.0.0"

#define MODE_NORMAL       0
#define MODE_INSANE       1
#define MODE_VERSUS       2
#define MODE_VERSUS_ONLY  3
#define MODE_STEER_ONLY   4

ConVar g_cvEnable;
ConVar g_cvMode;
ConVar g_cvUnlockSteering;
ConVar g_cvRemoveChargeResist;
ConVar g_cvAutoBhop;

bool g_bEnable = true;
int g_iMode = MODE_NORMAL;
bool g_bUnlockSteering = true;
bool g_bRemoveChargeResist = false;
bool g_bAutoBhop = false;

bool g_bClientBhop[MAXPLAYERS + 1];
bool g_bHealthDivided[MAXPLAYERS + 1];

// Game ConVars managed by the plugin
ConVar g_cvDifficulty;
ConVar g_cvChargerHealth;
ConVar g_cvChargeMaxSpeed;
ConVar g_cvChargeStartSpeed;
ConVar g_cvChargerPoundDmg;
ConVar g_cvChargeMaxDamage;
ConVar g_cvChargerAllowShove;
ConVar g_cvChargeInterval;
ConVar g_cvChargeImpactRadius;
ConVar g_cvChargeMaxForce;
ConVar g_cvChargeMinForce;
ConVar g_cvChargerMaxPropForce;
ConVar g_cvChargeDuration;
ConVar g_cvChargerLimit;
ConVar g_cvVersusChargerLimit;
ConVar g_cvDirSpecialSpawnDelay;
ConVar g_cvDirSpecialRespawn;
ConVar g_cvDirSpecialBattleRespawn;
ConVar g_cvGunSwingCoopMax;
ConVar g_cvGunSwingCoopMin;
ConVar g_cvGunSwingVsMax;
ConVar g_cvGunSwingVsMin;
ConVar g_cvGunSwingDuration;
ConVar g_cvGunSwingInterval;
ConVar g_cvGunStunDuration;
ConVar g_cvAirAccelerate;

public Plugin myinfo =
{
	name        = "[L4D2] Crazy Chargers",
	author      = "Corøna (Original VScript), SourceMod 1.12 Port",
	description = "Chargers are faster, scale with difficulty, and can steer freely while charging.",
	version     = PLUGIN_VERSION,
	url         = ""
};

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	if (GetEngineVersion() != Engine_Left4Dead2)
	{
		strcopy(error, err_max, "This plugin only supports Left 4 Dead 2.");
		return APLRes_SilentFailure;
	}
	return APLRes_Success;
}

public void OnPluginStart()
{
	g_cvEnable             = CreateConVar("l4d2_cc_enable",               "1", "Enable or disable Crazy Chargers. 0 = Off, 1 = On.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
	g_cvMode               = CreateConVar("l4d2_cc_mode",                 "0", "Preset mode: 0 = Normal (ccharger), 1 = Insane (ccmut), 2 = Versus Normal (ccmutvs), 3 = Versus Crazy (ccmutvs2), 4 = Steering Only (no cvar changes).", FCVAR_NOTIFY, true, 0.0, true, 4.0);
	g_cvUnlockSteering     = CreateConVar("l4d2_cc_unlock_steering",      "1", "Allow Chargers to turn and move freely while charging. 0 = Off, 1 = On.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
	g_cvRemoveChargeResist = CreateConVar("l4d2_cc_remove_charge_resist", "0", "Disable Bot Charger damage resistance while charging (auto-enabled in Insane mode). 0 = Off, 1 = On.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
	g_cvAutoBhop           = CreateConVar("l4d2_cc_autobhop",             "0", "Enable Auto-Bunnyhop (!bhop) for players (auto-enabled in Insane mode). 0 = Off, 1 = On.", FCVAR_NOTIFY, true, 0.0, true, 1.0);

	FindGameConVars();

	g_cvEnable.AddChangeHook(OnConVarChanged);
	g_cvMode.AddChangeHook(OnConVarChanged);
	g_cvUnlockSteering.AddChangeHook(OnConVarChanged);
	g_cvRemoveChargeResist.AddChangeHook(OnConVarChanged);
	g_cvAutoBhop.AddChangeHook(OnConVarChanged);

	RegConsoleCmd("sm_bhop", Command_ToggleBhop, "Toggle Auto Bunnyhop (when enabled by Crazy Chargers).");

	AutoExecConfig(true, "l4d2_cyberzoio_crazychargers");
	CacheConVars();

	HookEvent("round_start_post_nav", Event_RoundStartPostNav, EventHookMode_PostNoCopy);
	HookEvent("difficulty_changed",   Event_DifficultyChanged);
	HookEvent("charger_charge_start", Event_ChargerChargeStart);
	HookEvent("charger_charge_end",   Event_ChargerChargeEnd);

	for (int i = 1; i <= MaxClients; i++)
	{
		g_bClientBhop[i] = true;
		g_bHealthDivided[i] = false;
	}
}

public void OnPluginEnd()
{
	RestoreGameConVars();
}

public void OnConfigsExecuted()
{
	CacheConVars();
	if (g_bEnable)
	{
		ApplyCurrentModeConVars();
	}
}

public void OnClientPutInServer(int client)
{
	g_bClientBhop[client] = true;
	g_bHealthDivided[client] = false;
}

public void OnClientDisconnect(int client)
{
	g_bClientBhop[client] = true;
	g_bHealthDivided[client] = false;
}

void FindGameConVars()
{
	g_cvDifficulty              = FindConVar("z_difficulty");
	g_cvChargerHealth           = FindConVar("z_charger_health");
	g_cvChargeMaxSpeed          = FindConVar("z_charge_max_speed");
	g_cvChargeStartSpeed        = FindConVar("z_charge_start_speed");
	g_cvChargerPoundDmg         = FindConVar("z_charger_pound_dmg");
	g_cvChargeMaxDamage         = FindConVar("z_charge_max_damage");
	g_cvChargerAllowShove       = FindConVar("z_charger_allow_shove");
	g_cvChargeInterval          = FindConVar("z_charge_interval");
	g_cvChargeImpactRadius      = FindConVar("z_charge_impact_radius");
	g_cvChargeMaxForce          = FindConVar("z_charge_max_force");
	g_cvChargeMinForce          = FindConVar("z_charge_min_force");
	g_cvChargerMaxPropForce     = FindConVar("z_charger_max_prop_force");
	g_cvChargeDuration          = FindConVar("z_charge_duration");
	g_cvChargerLimit            = FindConVar("z_charger_limit");
	g_cvVersusChargerLimit      = FindConVar("z_versus_charger_limit");
	g_cvDirSpecialSpawnDelay    = FindConVar("z_director_special_spawn_delay");
	g_cvDirSpecialRespawn       = FindConVar("director_special_respawn_interval");
	g_cvDirSpecialBattleRespawn = FindConVar("director_special_battlefield_respawn_interval");
	g_cvGunSwingCoopMax         = FindConVar("z_gun_swing_coop_max_penalty");
	g_cvGunSwingCoopMin         = FindConVar("z_gun_swing_coop_min_penalty");
	g_cvGunSwingVsMax           = FindConVar("z_gun_swing_vs_max_penalty");
	g_cvGunSwingVsMin           = FindConVar("z_gun_swing_vs_min_penalty");
	g_cvGunSwingDuration        = FindConVar("z_gun_swing_duration");
	g_cvGunSwingInterval        = FindConVar("z_gun_swing_interval");
	g_cvGunStunDuration         = FindConVar("z_gun_stun_duration");
	g_cvAirAccelerate           = FindConVar("sv_airaccelerate");
}

void OnConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	CacheConVars();
	if (g_bEnable)
	{
		ApplyCurrentModeConVars();
	}
	else
	{
		RestoreGameConVars();
	}
}

void CacheConVars()
{
	g_bEnable             = g_cvEnable.BoolValue;
	g_iMode               = g_cvMode.IntValue;
	g_bUnlockSteering     = g_cvUnlockSteering.BoolValue;
	g_bRemoveChargeResist = g_cvRemoveChargeResist.BoolValue || (g_iMode == MODE_INSANE);
	g_bAutoBhop           = g_cvAutoBhop.BoolValue || (g_iMode == MODE_INSANE);
}

// -----------------------------------------------------------------------------
// Events
// -----------------------------------------------------------------------------
void Event_RoundStartPostNav(Event event, const char[] name, bool dontBroadcast)
{
	for (int i = 1; i <= MaxClients; i++)
	{
		g_bHealthDivided[i] = false;
	}

	if (!g_bEnable)
	{
		return;
	}

	ApplyCurrentModeConVars();
}

void Event_DifficultyChanged(Event event, const char[] name, bool dontBroadcast)
{
	if (!g_bEnable)
	{
		return;
	}

	char diff[32];
	event.GetString("strDifficulty", diff, sizeof(diff));
	ApplyDifficultyStats(diff);
}

void Event_ChargerChargeStart(Event event, const char[] name, bool dontBroadcast)
{
	if (!g_bEnable)
	{
		return;
	}

	int client = GetClientOfUserId(event.GetInt("userid"));
	if (client <= 0 || !IsClientInGame(client) || !IsPlayerAlive(client))
	{
		return;
	}

	if (g_bUnlockSteering)
	{
		// Unlock player's view / steering while charging (clear FL_FROZEN / 1<<5)
		int flags = GetEntityFlags(client);
		SetEntityFlags(client, flags & ~(1 << 5));

		int wep = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
		if (wep != -1 && IsValidEntity(wep) && HasEntProp(wep, Prop_Send, "m_flNextSecondaryAttack"))
		{
			SetEntPropFloat(wep, Prop_Send, "m_flNextSecondaryAttack", GetGameTime() + 999.9);
		}
	}

	if (g_bRemoveChargeResist && IsFakeClient(client))
	{
		int hp = GetClientHealth(client);
		if (hp > 0)
		{
			int newHp = hp / 3;
			if (newHp < 1)
			{
				newHp = 1;
			}
			SetEntityHealth(client, newHp);
			g_bHealthDivided[client] = true;
		}
	}
}

void Event_ChargerChargeEnd(Event event, const char[] name, bool dontBroadcast)
{
	if (!g_bEnable)
	{
		return;
	}

	int client = GetClientOfUserId(event.GetInt("userid"));
	if (client <= 0 || !IsClientInGame(client))
	{
		return;
	}

	if (g_bUnlockSteering)
	{
		int wep = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
		if (wep != -1 && IsValidEntity(wep) && HasEntProp(wep, Prop_Send, "m_flNextSecondaryAttack"))
		{
			SetEntPropFloat(wep, Prop_Send, "m_flNextSecondaryAttack", GetGameTime() + 1.0);
		}
	}

	if (g_bHealthDivided[client])
	{
		g_bHealthDivided[client] = false;
		if (IsPlayerAlive(client) && IsFakeClient(client))
		{
			int hp = GetClientHealth(client);
			if (hp > 0)
			{
				SetEntityHealth(client, hp * 3);
			}
		}
	}
}

// -----------------------------------------------------------------------------
// Mode & Difficulty ConVar Application
// -----------------------------------------------------------------------------
void ApplyCurrentModeConVars()
{
	if (g_iMode == MODE_STEER_ONLY)
	{
		return;
	}

	char diff[32];
	if (g_cvDifficulty != null)
	{
		g_cvDifficulty.GetString(diff, sizeof(diff));
	}
	else
	{
		strcopy(diff, sizeof(diff), "normal");
	}

	if (g_iMode == MODE_NORMAL)
	{
		ApplyDifficultyStats(diff);
		SetGameCvarInt(g_cvChargerMaxPropForce, 9999);
		SetGameCvarFloat(g_cvChargeDuration, 100.0);
		SetGameCvarInt(g_cvChargerLimit, 6);
	}
	else if (g_iMode == MODE_INSANE)
	{
		ApplyDifficultyStats(diff);
		SetGameCvarInt(g_cvChargerAllowShove, 1);
		SetGameCvarInt(g_cvChargerMaxPropForce, 10);
		SetGameCvarFloat(g_cvChargeDuration, 9999.0);
		SetGameCvarInt(g_cvGunSwingCoopMax, 9999);
		SetGameCvarInt(g_cvGunSwingCoopMin, 9999);
		SetGameCvarFloat(g_cvGunSwingDuration, 0.4);
		SetGameCvarFloat(g_cvGunSwingInterval, 0.2);
		SetGameCvarFloat(g_cvGunStunDuration, 0.1);
		SetGameCvarFloat(g_cvChargeImpactRadius, 10.0);
		SetGameCvarFloat(g_cvAirAccelerate, 9999999.0);
	}
	else if (g_iMode == MODE_VERSUS)
	{
		SetGameCvarInt(g_cvChargerMaxPropForce, 9999);
		SetGameCvarFloat(g_cvChargeDuration, 100.0);
		SetGameCvarInt(g_cvChargerLimit, 4);
		SetGameCvarInt(g_cvChargerHealth, 400);
		SetGameCvarFloat(g_cvChargeMaxSpeed, 600.0);
		SetGameCvarFloat(g_cvChargeStartSpeed, 500.0);
		SetGameCvarInt(g_cvChargerPoundDmg, 10);
		SetGameCvarInt(g_cvChargerAllowShove, 1);
		SetGameCvarFloat(g_cvChargeInterval, 15.0);
		SetGameCvarFloat(g_cvChargeImpactRadius, 150.0);
		SetGameCvarInt(g_cvVersusChargerLimit, 1);
	}
	else if (g_iMode == MODE_VERSUS_ONLY)
	{
		SetGameCvarInt(g_cvChargerMaxPropForce, 9999);
		SetGameCvarFloat(g_cvChargeDuration, 100.0);
		SetGameCvarInt(g_cvChargerLimit, 4);
		SetGameCvarInt(g_cvChargerHealth, 300);
		SetGameCvarFloat(g_cvChargeMaxSpeed, 700.0);
		SetGameCvarFloat(g_cvChargeStartSpeed, 600.0);
		SetGameCvarInt(g_cvChargerPoundDmg, 15);
		SetGameCvarInt(g_cvChargerAllowShove, 1);
		SetGameCvarFloat(g_cvChargeInterval, 10.0);
		SetGameCvarInt(g_cvVersusChargerLimit, 4);
		SetGameCvarInt(g_cvGunSwingVsMax, 9999);
		SetGameCvarInt(g_cvGunSwingVsMin, 9999);
		SetGameCvarFloat(g_cvChargeMaxForce, 900.0);
		SetGameCvarFloat(g_cvChargeMinForce, 900.0);
		SetGameCvarFloat(g_cvGunSwingDuration, 0.4);
		SetGameCvarFloat(g_cvGunSwingInterval, 0.2);
		SetGameCvarFloat(g_cvGunStunDuration, 0.1);
		SetGameCvarFloat(g_cvChargeImpactRadius, 80.0);
	}
}

void ApplyDifficultyStats(const char[] difficulty)
{
	if (g_iMode == MODE_NORMAL)
	{
		int health = 600;
		float speed = 800.0;
		float force = 900.0;
		int dmg = 10;
		int ashove = 1;
		float chcooldown = 12.0;
		float chradius = 120.0;

		if (StrEqual(difficulty, "easy", false))
		{
			chradius = 100.0;
			chcooldown = 18.0;
			force = 800.0;
			speed = 500.0;
			dmg = 5;
			health = 400;
		}
		else if (StrEqual(difficulty, "hard", false))
		{
			chradius = 150.0;
			chcooldown = 8.0;
			force = 1000.0;
			speed = 1000.0;
			dmg = 15;
			health = 800;
		}
		else if (StrEqual(difficulty, "impossible", false))
		{
			chradius = 300.0;
			chcooldown = 5.0;
			ashove = 0;
			force = 1500.0;
			speed = 2000.0;
			dmg = 20;
			health = 1200;
		}

		SetGameCvarInt(g_cvChargerHealth, health);
		SetGameCvarFloat(g_cvChargeMaxSpeed, speed);
		SetGameCvarFloat(g_cvChargeStartSpeed, speed);
		SetGameCvarInt(g_cvChargerPoundDmg, dmg);
		SetGameCvarInt(g_cvChargerAllowShove, ashove);
		SetGameCvarFloat(g_cvChargeInterval, chcooldown);
		SetGameCvarFloat(g_cvChargeImpactRadius, chradius);
		SetGameCvarFloat(g_cvChargeMaxForce, force);
		SetGameCvarFloat(g_cvChargeMinForce, force);
	}
	else if (g_iMode == MODE_INSANE)
	{
		int health = 40;
		float speed = 2000.0;
		float force = 1000.0;
		int dmg = 15;
		float chcooldown = 12.0;
		int limit = 20;
		float delay = 25.0;

		if (StrEqual(difficulty, "easy", false))
		{
			chcooldown = 20.0;
			speed = 1000.0;
			force = 900.0;
			dmg = 10;
			limit = 8;
			delay = 30.0;
			health = 40;
		}
		else if (StrEqual(difficulty, "hard", false))
		{
			chcooldown = 8.0;
			force = 1200.0;
			dmg = 20;
			limit = 30;
			delay = 20.0;
			speed = 3000.0;
			health = 60;
		}
		else if (StrEqual(difficulty, "impossible", false))
		{
			chcooldown = 5.0;
			force = 2000.0;
			dmg = 30;
			limit = 60;
			delay = 12.0;
			speed = 4000.0;
			health = 80;
		}

		char mapName[64];
		GetCurrentMap(mapName, sizeof(mapName));
		if (StrEqual(mapName, "c1m1_hotel", false))
		{
			limit /= 2;
		}

		SetGameCvarInt(g_cvChargerHealth, health);
		SetGameCvarFloat(g_cvChargeMaxSpeed, speed);
		SetGameCvarFloat(g_cvChargeStartSpeed, speed);
		SetGameCvarInt(g_cvChargerPoundDmg, dmg);
		SetGameCvarFloat(g_cvChargeMaxDamage, float(dmg) * 0.5);
		SetGameCvarFloat(g_cvChargeInterval, chcooldown);
		SetGameCvarInt(g_cvChargerLimit, limit);
		SetGameCvarFloat(g_cvDirSpecialSpawnDelay, delay);
		SetGameCvarFloat(g_cvDirSpecialRespawn, delay);
		SetGameCvarFloat(g_cvDirSpecialBattleRespawn, delay);
		SetGameCvarFloat(g_cvChargeMaxForce, force);
		SetGameCvarFloat(g_cvChargeMinForce, force);
	}
}

void RestoreGameConVars()
{
	RestoreCvar(g_cvChargerHealth);
	RestoreCvar(g_cvChargeMaxSpeed);
	RestoreCvar(g_cvChargeStartSpeed);
	RestoreCvar(g_cvChargerPoundDmg);
	RestoreCvar(g_cvChargeMaxDamage);
	RestoreCvar(g_cvChargerAllowShove);
	RestoreCvar(g_cvChargeInterval);
	RestoreCvar(g_cvChargeImpactRadius);
	RestoreCvar(g_cvChargeMaxForce);
	RestoreCvar(g_cvChargeMinForce);
	RestoreCvar(g_cvChargerMaxPropForce);
	RestoreCvar(g_cvChargeDuration);
	RestoreCvar(g_cvChargerLimit);
	RestoreCvar(g_cvVersusChargerLimit);
	RestoreCvar(g_cvDirSpecialSpawnDelay);
	RestoreCvar(g_cvDirSpecialRespawn);
	RestoreCvar(g_cvDirSpecialBattleRespawn);
	RestoreCvar(g_cvGunSwingCoopMax);
	RestoreCvar(g_cvGunSwingCoopMin);
	RestoreCvar(g_cvGunSwingVsMax);
	RestoreCvar(g_cvGunSwingVsMin);
	RestoreCvar(g_cvGunSwingDuration);
	RestoreCvar(g_cvGunSwingInterval);
	RestoreCvar(g_cvGunStunDuration);
	RestoreCvar(g_cvAirAccelerate);
}

void SetGameCvarInt(ConVar cvar, int val)
{
	if (cvar != null)
	{
		cvar.IntValue = val;
	}
}

void SetGameCvarFloat(ConVar cvar, float val)
{
	if (cvar != null)
	{
		cvar.FloatValue = val;
	}
}

void RestoreCvar(ConVar cvar)
{
	if (cvar != null)
	{
		cvar.RestoreDefault();
	}
}

// -----------------------------------------------------------------------------
// Optional Auto Bunnyhop (from auto_bunnyhop.nut)
// -----------------------------------------------------------------------------
Action Command_ToggleBhop(int client, int args)
{
	if (client <= 0 || !IsClientInGame(client))
	{
		return Plugin_Handled;
	}

	if (!g_bEnable || !g_bAutoBhop)
	{
		PrintToChat(client, "\x04[Crazy Chargers]\x01 Auto Bunnyhop is currently disabled.");
		return Plugin_Handled;
	}

	g_bClientBhop[client] = !g_bClientBhop[client];
	PrintToChat(client, "\x04[Auto Bunnyhop]\x01 %s", g_bClientBhop[client] ? "\x05Enabled" : "\x03Disabled");
	return Plugin_Handled;
}

public Action OnPlayerRunCmd(int client, int &buttons, int &impulse, float vel[3], float angles[3], int &weapon, int &subtype, int &cmdnum, int &tickcount, int &seed, int mouse[2])
{
	if (!g_bEnable || !g_bAutoBhop || !g_bClientBhop[client])
	{
		return Plugin_Continue;
	}

	if (!(buttons & IN_JUMP) || IsFakeClient(client) || !IsPlayerAlive(client))
	{
		return Plugin_Continue;
	}

	if (GetEntProp(client, Prop_Send, "m_isIncapacitated") != 0)
	{
		return Plugin_Continue;
	}

	if (GetEntityMoveType(client) == MOVETYPE_LADDER)
	{
		return Plugin_Continue;
	}

	if (!(GetEntityFlags(client) & FL_ONGROUND))
	{
		buttons &= ~IN_JUMP;
		return Plugin_Changed;
	}

	return Plugin_Continue;
}
