#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <sdkhooks>

#undef REQUIRE_PLUGIN
#include <l4d_info_editor>
#define REQUIRE_PLUGIN

#define PLUGIN_VERSION "1.0.0"

#define DEFAULT_MELEE_LIST "fireaxe;baseball_bat;cricket_bat;crowbar;frying_pan;golfclub;electric_guitar;katana;machete;tonfa;shovel;pitchfork;knife;riotshield"

static const char g_sKnownMelees[][] =
{
	"fireaxe",
	"baseball_bat",
	"cricket_bat",
	"crowbar",
	"frying_pan",
	"golfclub",
	"electric_guitar",
	"katana",
	"machete",
	"tonfa",
	"shovel",
	"pitchfork",
	"knife",
	"riotshield"
};

static const char g_sKnownMeleeWorldModels[][] =
{
	"models/weapons/melee/w_fireaxe.mdl",
	"models/weapons/melee/w_bat.mdl",
	"models/weapons/melee/w_cricket_bat.mdl",
	"models/weapons/melee/w_crowbar.mdl",
	"models/weapons/melee/w_frying_pan.mdl",
	"models/weapons/melee/w_golfclub.mdl",
	"models/weapons/melee/w_electric_guitar.mdl",
	"models/weapons/melee/w_katana.mdl",
	"models/weapons/melee/w_machete.mdl",
	"models/weapons/melee/w_tonfa.mdl",
	"models/weapons/melee/w_shovel.mdl",
	"models/weapons/melee/w_pitchfork.mdl",
	"models/w_models/weapons/w_knife_t.mdl",
	"models/weapons/melee/w_riotshield.mdl"
};

static const char g_sKnownMeleeViewModels[][] =
{
	"models/weapons/melee/v_fireaxe.mdl",
	"models/weapons/melee/v_bat.mdl",
	"models/weapons/melee/v_cricket_bat.mdl",
	"models/weapons/melee/v_crowbar.mdl",
	"models/weapons/melee/v_frying_pan.mdl",
	"models/weapons/melee/v_golfclub.mdl",
	"models/weapons/melee/v_electric_guitar.mdl",
	"models/weapons/melee/v_katana.mdl",
	"models/weapons/melee/v_machete.mdl",
	"models/weapons/melee/v_tonfa.mdl",
	"models/weapons/melee/v_shovel.mdl",
	"models/weapons/melee/v_pitchfork.mdl",
	"models/v_models/v_knife_t.mdl",
	"models/weapons/melee/v_riotshield.mdl"
};

ConVar g_cvEnable;
ConVar g_cvMelees;
ConVar g_cvRandomizeSpawns;
ConVar g_cvReplaceAllSpawns;
ConVar g_cvRiotShieldChance;

bool g_bEnable = true;
bool g_bRandomizeSpawns = true;
bool g_bReplaceAllSpawns = false;
int g_iRiotShieldChance = 0;

char g_sMeleeList[512];
ArrayList g_hEnabledMelees;
bool g_bHasRiotShield = false;
bool g_bInfoEditorLoaded = false;

public Plugin myinfo =
{
	name        = "[L4D2] Unlock All Melees & Riot Shield",
	author      = "Doktor haus (Original VPKs), SourceMod 1.12 Port",
	description = "Unlocks all 14 L4D2 melee weapons including the Riot Shield across all campaigns.",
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

public void OnAllPluginsLoaded()
{
	g_bInfoEditorLoaded = LibraryExists("info_editor");
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, "info_editor"))
	{
		g_bInfoEditorLoaded = true;
	}
}

public void OnLibraryRemoved(const char[] name)
{
	if (StrEqual(name, "info_editor"))
	{
		g_bInfoEditorLoaded = false;
	}
}

public void OnPluginStart()
{
	g_hEnabledMelees = new ArrayList(ByteCountToCells(64));

	g_cvEnable           = CreateConVar("l4d2_umr_enable",             "1",                "Enable or disable Unlock All Melees & Riot Shield. 0 = Off, 1 = On.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
	g_cvMelees           = CreateConVar("l4d2_umr_melees",             DEFAULT_MELEE_LIST, "Semicolon-separated list of melee weapons to unlock on all campaigns.", FCVAR_NOTIFY);
	g_cvRandomizeSpawns  = CreateConVar("l4d2_umr_randomize_spawns",   "1",                "Randomize 'any' weapon_melee_spawn entities across all unlocked melees. 0 = Off, 1 = On.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
	g_cvReplaceAllSpawns = CreateConVar("l4d2_umr_replace_all_spawns", "0",                "Also randomize fixed weapon_melee_spawn entities (not just 'any'). 0 = Off, 1 = On.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
	g_cvRiotShieldChance = CreateConVar("l4d2_umr_riotshield_chance",  "0",                "Custom % chance (1-100) for randomized spawns to be a Riot Shield. 0 = Equal weight with all melees.", FCVAR_NOTIFY, true, 0.0, true, 100.0);

	g_cvEnable.AddChangeHook(OnConVarChanged);
	g_cvMelees.AddChangeHook(OnConVarChanged);
	g_cvRandomizeSpawns.AddChangeHook(OnConVarChanged);
	g_cvReplaceAllSpawns.AddChangeHook(OnConVarChanged);
	g_cvRiotShieldChance.AddChangeHook(OnConVarChanged);

	RegAdminCmd("sm_riotshield", Command_GiveRiotShield, ADMFLAG_CHEATS, "Gives yourself a Riot Shield.");
	RegAdminCmd("sm_givemelee",  Command_GiveMelee,      ADMFLAG_CHEATS, "Usage: sm_givemelee <melee_name> - Gives yourself an unlocked melee weapon.");

	AutoExecConfig(true, "l4d2_unlock_melees_riotshield");
	CacheConVars();
}

public void OnConfigsExecuted()
{
	CacheConVars();
	UnlockMeleeStringTable();
}

void OnConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	CacheConVars();
	UnlockMeleeStringTable();
}

void CacheConVars()
{
	g_bEnable           = g_cvEnable.BoolValue;
	g_bRandomizeSpawns  = g_cvRandomizeSpawns.BoolValue;
	g_bReplaceAllSpawns = g_cvReplaceAllSpawns.BoolValue;
	g_iRiotShieldChance = g_cvRiotShieldChance.IntValue;

	g_cvMelees.GetString(g_sMeleeList, sizeof(g_sMeleeList));
	TrimString(g_sMeleeList);

	g_hEnabledMelees.Clear();
	g_bHasRiotShield = false;

	if (g_sMeleeList[0] == '\0')
	{
		return;
	}

	char parts[32][64];
	int count = ExplodeString(g_sMeleeList, ";", parts, sizeof(parts), sizeof(parts[]));
	for (int i = 0; i < count; i++)
	{
		TrimString(parts[i]);
		if (parts[i][0] == '\0')
		{
			continue;
		}
		g_hEnabledMelees.PushString(parts[i]);
		if (StrEqual(parts[i], "riotshield", false))
		{
			g_bHasRiotShield = true;
		}
	}
}

public void OnMapStart()
{
	if (!g_bEnable)
	{
		return;
	}

	CacheConVars();
	PrecacheUnlockedMelees();
	UnlockMeleeStringTable();
}

// Optional l4d_info_editor integration: overrides mission "meleeweapons" natively
public void OnGetMissionInfo(int pThis)
{
	if (!g_bEnable || !g_bInfoEditorLoaded || g_sMeleeList[0] == '\0')
	{
		return;
	}

	InfoEditor_SetString(pThis, "meleeweapons", g_sMeleeList, true);
}

void PrecacheUnlockedMelees()
{
	char scriptPath[PLATFORM_MAX_PATH];
	char meleeName[64];

	for (int i = 0; i < g_hEnabledMelees.Length; i++)
	{
		g_hEnabledMelees.GetString(i, meleeName, sizeof(meleeName));
		Format(scriptPath, sizeof(scriptPath), "scripts/melee/%s.txt", meleeName);
		PrecacheGeneric(scriptPath, true);

		for (int k = 0; k < sizeof(g_sKnownMelees); k++)
		{
			if (StrEqual(meleeName, g_sKnownMelees[k], false))
			{
				PrecacheModel(g_sKnownMeleeWorldModels[k], true);
				PrecacheModel(g_sKnownMeleeViewModels[k], true);
				break;
			}
		}
	}
}

void UnlockMeleeStringTable()
{
	if (!g_bEnable || g_hEnabledMelees.Length == 0)
	{
		return;
	}

	int table = FindStringTable("MeleeWeapons");
	if (table == INVALID_STRING_TABLE)
	{
		return;
	}

	bool save = LockStringTables(false);

	char meleeName[64];
	for (int i = 0; i < g_hEnabledMelees.Length; i++)
	{
		g_hEnabledMelees.GetString(i, meleeName, sizeof(meleeName));
		if (FindStringIndex(table, meleeName) == INVALID_STRING_INDEX)
		{
			AddToStringTable(table, meleeName);
		}
	}

	LockStringTables(save);
}

public void OnEntityCreated(int entity, const char[] classname)
{
	if (!g_bEnable || !g_bRandomizeSpawns || g_hEnabledMelees.Length == 0)
	{
		return;
	}

	if (StrEqual(classname, "weapon_melee_spawn"))
	{
		SDKHook(entity, SDKHook_Spawn, Hook_MeleeSpawn);
	}
}

Action Hook_MeleeSpawn(int entity)
{
	if (!g_bEnable || !g_bRandomizeSpawns || g_hEnabledMelees.Length == 0)
	{
		return Plugin_Continue;
	}

	if (!IsValidEntity(entity))
	{
		return Plugin_Continue;
	}

	char currentMelee[64];
	if (HasEntProp(entity, Prop_Data, "m_iszMeleeWeapon"))
	{
		GetEntPropString(entity, Prop_Data, "m_iszMeleeWeapon", currentMelee, sizeof(currentMelee));
	}

	if (!g_bReplaceAllSpawns && currentMelee[0] != '\0' && !StrEqual(currentMelee, "any", false))
	{
		return Plugin_Continue;
	}

	char chosen[64];
	if (PickRandomUnlockedMelee(chosen, sizeof(chosen)))
	{
		DispatchKeyValue(entity, "melee_weapon", chosen);
	}

	return Plugin_Continue;
}

bool PickRandomUnlockedMelee(char[] buffer, int maxlen)
{
	int count = g_hEnabledMelees.Length;
	if (count <= 0)
	{
		return false;
	}

	if (g_bHasRiotShield && g_iRiotShieldChance > 0)
	{
		if (GetRandomInt(1, 100) <= g_iRiotShieldChance)
		{
			strcopy(buffer, maxlen, "riotshield");
			return true;
		}
	}

	int idx = GetRandomInt(0, count - 1);
	g_hEnabledMelees.GetString(idx, buffer, maxlen);
	return true;
}

// -----------------------------------------------------------------------------
// Admin Commands
// -----------------------------------------------------------------------------
Action Command_GiveRiotShield(int client, int args)
{
	if (client <= 0 || !IsClientInGame(client) || !IsPlayerAlive(client))
	{
		ReplyToCommand(client, "[UMR] You must be alive in-game to use this command.");
		return Plugin_Handled;
	}

	GiveClientMelee(client, "riotshield");
	return Plugin_Handled;
}

Action Command_GiveMelee(int client, int args)
{
	if (client <= 0 || !IsClientInGame(client) || !IsPlayerAlive(client))
	{
		ReplyToCommand(client, "[UMR] You must be alive in-game to use this command.");
		return Plugin_Handled;
	}

	if (args < 1)
	{
		ReplyToCommand(client, "[UMR] Usage: sm_givemelee <name> (e.g. riotshield, katana, knife, shovel, pitchfork)");
		return Plugin_Handled;
	}

	char meleeName[64];
	GetCmdArg(1, meleeName, sizeof(meleeName));
	GiveClientMelee(client, meleeName);
	return Plugin_Handled;
}

void GiveClientMelee(int client, const char[] meleeName)
{
	UnlockMeleeStringTable();

	int flags = GetCommandFlags("give");
	SetCommandFlags("give", flags & ~FCVAR_CHEAT);
	FakeClientCommand(client, "give %s", meleeName);
	SetCommandFlags("give", flags);
}
