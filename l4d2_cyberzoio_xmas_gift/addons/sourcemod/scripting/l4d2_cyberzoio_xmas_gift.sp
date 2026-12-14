/*
*	Gift Rewards
*	Copyright (C) 2024 Silvers
*
*	This program is free software: you can redistribute it and/or modify
*	it under the terms of the GNU General Public License as published by
*	the Free Software Foundation, either version 3 of the License, or
*	(at your option) any later version.
*
*	This program is distributed in the hope that it will be useful,
*	but WITHOUT ANY WARRANTY; without even the implied warranty of
*	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
*	GNU General Public License for more details.
*
*	You should have received a copy of the GNU General Public License
*	along with this program.  If not, see <https://www.gnu.org/licenses/>.
*/



#define PLUGIN_VERSION 		"1.9"

/*======================================================================================
	Plugin Info:

*	Name	:	[L4D2] Gift Rewards
*	Author	:	SilverShot
*	Descrp	:	Gives random rewards when picking up gifts.
*	Link	:	https://forums.alliedmods.net/showthread.php?t=320067
*	Plugins	:	https://sourcemod.net/plugins.php?exact=exact&sortby=title&search=1&author=Silvers

========================================================================================
	Change Log:

1.9 (10-Jan-2024)
	- Changed the plugins on/off/mode cvars to use the Left4DHooks (if available) method instead of creating an entity.

1.8 (09-Dec-2022)
	- Fixed refilling ammo giving to wrong client due to Valve code inside "givecurrentammo" command. Thanks to "GL_INS" for reporting.
	- Now optionally uses "Left 4 DHooks" to refill the weapon clip.

1.7 (08-Mar-2022)
	- Fixed cvar "l4d2_gift_rewards_count" not resetting the death count. Thanks to "mikaelangelis" for reporting.

1.6 (04-Jul-2021)
	- Added cvar "l4d2_gift_rewards_count" to control how many SI must die before allowing the chance of dropping a Gift.

1.5 (03-Jul-2021)
	- Added cvar "l4d2_gift_rewards_drop" to control the chance of dropping gifts when Special Infected die.
	- By default the plugin uses the games chance from "z_holiday_gift_drop_chance" cvar.
	- No longer patches the game to drop gifts in all game modes. (Code left for demonstration purposes).

1.4 (16-Jun-2021)
	- L4D2: Compatibility update for "2.2.1.3" update. Thanks to "N.U.S.C." for reporting.
	- GameData .txt file and plugin updated.

1.3a (24-Sep-2020)
	- Compatibility update for L4D2's "The Last Stand" update.
	- GameData .txt file updated.

1.3 (10-May-2020)
	- Added better error log message when gamedata file is missing.
	- Extra checks to prevent "IsAllowedGameMode" throwing errors.
	- Various changes to tidy up code.

1.2 (10-Apr-2020)
	- Patched out Holiday requirement and Versus mode restriction.
	- GameData and plugin updated.

1.1 (01-Apr-2020)
	- Fixed "IsAllowedGameMode" from throwing errors when the "_tog" cvar was changed before MapStart.

1.0 (02-Dec-2019)
	- Initial release.

========================================================================================
	Thanks:

	This plugin was made using source code from the following plugins.
	If I have used your code and not credited you, please let me know.

*	"Zuko & McFlurry" for "[L4D2] Weapon/Zombie Spawner" - Modified SetTeleportEndPoint function.
	https://forums.alliedmods.net/showthread.php?t=109659

======================================================================================*/

#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <sdkhooks>

#define CVAR_FLAGS			FCVAR_NOTIFY
#define GAMEDATA			"l4d2_cyberzoio_xmas_gift"
// #define SOUND_DROP			"ui/gift_drop.wav" // Not required, here for reference.


ConVar g_hCvarAllow, g_hCvarMPGameMode, g_hCvarModes, g_hCvarModesOff, g_hCvarModesTog, g_hCvarChance1, g_hCvarChance2, g_hCvarChance3, g_hCvarChance4, g_hCvarChance5, g_hCvarChance6, g_hCvarChance7, g_hCvarChance8, g_hCvarChance9, g_hCvarCount, g_hGameDrop, g_hCvarDrop, g_hCvarSize, g_hCvarSpeed, g_hCvarHeal, g_hCvarRefillTier3, g_hCvarInfAmmoDuration, g_hCvarDamageDuration, g_hCvarDamageMult, g_hCvarShieldDuration, g_hCvarShieldMult, g_hCvarChatAnnounce, g_hCvarInstructorAnnounce;// g_hCvarSizeStart
int g_iCvarChance1, g_iCvarChance2, g_iCvarChance3, g_iCvarChance4, g_iCvarChance5, g_iCvarChance6, g_iCvarChance7, g_iCvarChance8, g_iCvarChance9, g_iTotalChance, g_iCvarCount, g_iDeathCount, g_iCvarHeal;
bool g_bCvarAllow, g_bMapStarted, g_bLateLoad, g_bTranslations;
bool g_bCvarRefillTier3, g_bCvarChatAnnounce, g_bCvarInstructorAnnounce;
bool g_bLeft4DHooks, g_bWeaponHandling;
float g_fGameDrop, g_fCvarDrop, g_fCvarSize, g_fCvarSpeed, g_fCvarInfAmmoDuration, g_fCvarDamageDuration, g_fCvarDamageMult, g_fCvarShieldDuration, g_fCvarShieldMult;
float g_fRewarded[MAXPLAYERS + 1], g_fInfAmmoEnd[MAXPLAYERS + 1], g_fDamageEnd[MAXPLAYERS + 1], g_fShieldEnd[MAXPLAYERS + 1];// g_fCvarSizeStart
Handle g_hSDK_CreateGift;

/* Patch Method - replaced with manually spawning
ArrayList g_ByteSaved;
Address g_Address;
*/



// From Left4DHooks
enum L4D2IntWeaponAttributes
{
	L4D2IWA_Damage,
	L4D2IWA_Bullets,
	L4D2IWA_ClipSize,
	L4D2IWA_Bucket,
	L4D2IWA_Tier, // L4D2 only
	MAX_SIZE_L4D2IntWeaponAttributes
};

forward void L4D_OnGameModeChange(int gamemode);
native int L4D_GetGameModeType();
native int L4D2_GetIntWeaponAttribute(const char[] weaponName, L4D2IntWeaponAttributes attr);
native void L4D_ReviveSurvivor(int client);



// From WeaponHandling
enum L4D2WeaponType 
{
	L4D2WeaponType_Unknown = 0,
	L4D2WeaponType_Pistol,
	L4D2WeaponType_Magnum,
	L4D2WeaponType_Rifle,
	L4D2WeaponType_RifleAk47,
	L4D2WeaponType_RifleDesert,
	L4D2WeaponType_RifleM60,
	L4D2WeaponType_RifleSg552,
	L4D2WeaponType_HuntingRifle,
	L4D2WeaponType_SniperAwp,
	L4D2WeaponType_SniperMilitary,
	L4D2WeaponType_SniperScout,
	L4D2WeaponType_SMG,
	L4D2WeaponType_SMGSilenced,
	L4D2WeaponType_SMGMp5,
	L4D2WeaponType_Autoshotgun,
	L4D2WeaponType_AutoshotgunSpas,
	L4D2WeaponType_Pumpshotgun,
	L4D2WeaponType_PumpshotgunChrome,
	L4D2WeaponType_Molotov,
	L4D2WeaponType_Pipebomb,
	L4D2WeaponType_FirstAid,
	L4D2WeaponType_Pills,
	L4D2WeaponType_Gascan,
	L4D2WeaponType_Oxygentank,
	L4D2WeaponType_Propanetank,
	L4D2WeaponType_Vomitjar,
	L4D2WeaponType_Adrenaline,
	L4D2WeaponType_Chainsaw,
	L4D2WeaponType_Defibrilator,
	L4D2WeaponType_GrenadeLauncher,
	L4D2WeaponType_Melee,
	L4D2WeaponType_UpgradeFire,
	L4D2WeaponType_UpgradeExplosive,
	L4D2WeaponType_BoomerClaw,
	L4D2WeaponType_ChargerClaw,
	L4D2WeaponType_HunterClaw,
	L4D2WeaponType_JockeyClaw,
	L4D2WeaponType_SmokerClaw,
	L4D2WeaponType_SpitterClaw,
	L4D2WeaponType_TankClaw
}



// ====================================================================================================
//					PLUGIN
// ====================================================================================================
public Plugin myinfo =
{
	name = "[L4D2] Gift Rewards",
	author = "SilverShot",
	description = "Gives random rewards when picking up gifts.",
	version = PLUGIN_VERSION,
	url = "https://forums.alliedmods.net/showthread.php?t=320067"
}

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	EngineVersion test = GetEngineVersion();
	if( test != Engine_Left4Dead2 )
	{
		strcopy(error, err_max, "Plugin only supports Left 4 Dead 2.");
		return APLRes_SilentFailure;
	}

	g_bLateLoad = late;

	MarkNativeAsOptional("L4D_GetGameModeType");
	MarkNativeAsOptional("L4D2_GetIntWeaponAttribute");
	MarkNativeAsOptional("L4D_ReviveSurvivor");

	return APLRes_Success;
}

public void OnLibraryAdded(const char[] name)
{
	if( strcmp(name, "WeaponHandling") == 0 )
	{
		g_bWeaponHandling = true;
		if( g_hCvarChance3 != null )
			GetCvars();
	}
	if( strcmp(name, "left4dhooks") == 0 )
		g_bLeft4DHooks = true;
}

public void OnLibraryRemoved(const char[] name)
{
	if( strcmp(name, "WeaponHandling") == 0 )
	{
		g_bWeaponHandling = false;
		if( g_hCvarChance3 != null )
			GetCvars();
	}
	if( strcmp(name, "left4dhooks") == 0 )
		g_bLeft4DHooks = false;
}

public void OnPluginStart()
{
	// ====================================================================================================
	// GAMEDATA
	// ====================================================================================================
	char sPath[PLATFORM_MAX_PATH];
	BuildPath(Path_SM, sPath, sizeof(sPath), "gamedata/%s.txt", GAMEDATA);
	if( FileExists(sPath) == false ) SetFailState("\n==========\nMissing required file: \"%s\".\nRead installation instructions again.\n==========", sPath);

	Handle hGameData = LoadGameConfigFile(GAMEDATA);
	if( hGameData == null ) SetFailState("Failed to load \"%s.txt\" gamedata.", GAMEDATA);

	/* Patch Method - replaced with manually spawning
	int iOffset = GameConfGetOffset(hGameData, "Patch_Offset");
	if( iOffset == -1 ) SetFailState("Failed to load \"Patch_Offset\" offset.");

	int iByteMatch = GameConfGetOffset(hGameData, "Patch_Byte");
	if( iByteMatch == -1 ) SetFailState("Failed to load \"Patch_Byte\" byte.");

	int iByteCount = GameConfGetOffset(hGameData, "Patch_Count");
	if( iByteCount == -1 ) SetFailState("Failed to load \"Patch_Count\" count.");

	g_Address = GameConfGetAddress(hGameData, "CTerrorPlayer::Event_Killed");
	if( !g_Address ) SetFailState("Failed to load \"CTerrorPlayer::Event_Killed\" address.");

	g_Address += view_as<Address>(iOffset);
	g_ByteSaved = new ArrayList();

	for( int i = 0; i < iByteCount; i++ )
	{
		g_ByteSaved.Push(LoadFromAddress(g_Address + view_as<Address>(i), NumberType_Int8));
	}

	if( g_ByteSaved.Get(0) != iByteMatch ) SetFailState("Failed to load, byte mis-match @ %d (0x%02X != 0x%02X)", iOffset, g_ByteSaved.Get(0), iByteMatch);
	*/



	// ====================================================================================================
	// SDKCALLS
	// ====================================================================================================
	StartPrepSDKCall(SDKCall_Static);
	if( PrepSDKCall_SetFromConf(hGameData, SDKConf_Signature, "CHolidayGift::Create") == false )
		SetFailState("Could not load the \"CHolidayGift::Create\" gamedata signature.");

	PrepSDKCall_AddParameter(SDKType_Vector, SDKPass_ByRef);
	PrepSDKCall_AddParameter(SDKType_Vector, SDKPass_ByRef);
	PrepSDKCall_AddParameter(SDKType_Vector, SDKPass_ByRef);
	PrepSDKCall_AddParameter(SDKType_Vector, SDKPass_ByRef);
	PrepSDKCall_AddParameter(SDKType_PlainOldData, SDKPass_Plain);
	g_hSDK_CreateGift = EndPrepSDKCall();
	if( g_hSDK_CreateGift == null )
		SetFailState("Could not prep the \"CHolidayGift::Create\" function.");

	delete hGameData;



	// ====================================================================================================
	// CVARS
	// ====================================================================================================
	g_hCvarAllow = CreateConVar(		"l4d2_gift_rewards_allow",			"1",			"0=Plugin off, 1=Plugin on.", CVAR_FLAGS );
	g_hCvarChance1 = CreateConVar(		"l4d2_gift_rewards_chance_ammo",	"100",			"Chance to completely refill a players ammo.", CVAR_FLAGS );
	g_hCvarChance2 = CreateConVar(		"l4d2_gift_rewards_chance_heal",	"100",			"Chance to restore a players health to full.", CVAR_FLAGS );
	g_hCvarChance3 = CreateConVar(		"l4d2_gift_rewards_chance_speed",		"100",			"Chance to reward increased speed and adrenaline effect.", CVAR_FLAGS );
	g_hCvarChance4 = CreateConVar(		"l4d2_gift_rewards_chance_incendiary",	"100",			"Chance to reward Incendiary Ammo for the players primary weapon.", CVAR_FLAGS );
	g_hCvarChance5 = CreateConVar(		"l4d2_gift_rewards_chance_explosive",	"100",			"Chance to reward Explosive Ammo for the players primary weapon.", CVAR_FLAGS );
	g_hCvarChance6 = CreateConVar(		"l4d2_gift_rewards_chance_laser",		"100",			"Chance to reward Laser Sight for the players primary weapon.", CVAR_FLAGS );
	g_hCvarChance7 = CreateConVar(		"l4d2_gift_rewards_chance_infammo",		"100",			"Chance to reward temporary Infinite Ammo.", CVAR_FLAGS );
	g_hCvarChance8 = CreateConVar(		"l4d2_gift_rewards_chance_damage",		"100",			"Chance to reward temporary Increased Damage.", CVAR_FLAGS );
	g_hCvarChance9 = CreateConVar(		"l4d2_gift_rewards_chance_shield",		"100",			"Chance to reward temporary Damage Reduction / Shield.", CVAR_FLAGS );
	g_hCvarCount = CreateConVar(		"l4d2_gift_rewards_count",			"5",			"0=No restriction. This number of Special Infected must die before allowing the drop chance of spawning a Gift.", CVAR_FLAGS );
	g_hCvarDrop = CreateConVar(			"l4d2_gift_rewards_drop",			"-1.0",			"-1.0=Use games z_holiday_gift_drop_chance cvar value. 0.0=Off. 1.0=Maximum chance. The chance to randomly drop gifts on Special Infected death.", CVAR_FLAGS, true, -1.0, true, 1.0 );
	g_hCvarSize = CreateConVar(			"l4d2_gift_rewards_size",			"0.0",			"0.0=Off. Reduces the size of gifts over this many seconds.", CVAR_FLAGS );
	// g_hCvarSizeStart = CreateConVar(	"l4d2_gift_rewards_size_start",		"2.0",			"1.0=Default. Starting size of the gift.", CVAR_FLAGS ); // Unused, glow appears wrong, here for reference if someone wants to test.
	g_hCvarSpeed = CreateConVar(				"l4d2_gift_rewards_speed",					"20.0",			"Duration the increased speed and adrenaline effect affects a player.", CVAR_FLAGS );
	g_hCvarHeal = CreateConVar(					"l4d2_gift_rewards_heal",					"0",			"0=Restore full permanent health. >0=Amount of temporary health to give instead.", CVAR_FLAGS, true, 0.0, true, 100.0 );
	g_hCvarRefillTier3 = CreateConVar(			"l4d2_gift_rewards_ammo_refill_tier_3",		"0",			"0=Do not refill tier 3 weapons (M60 and Grenade Launcher), 1=Refill tier 3 weapons. Requires Left4DHooks.", CVAR_FLAGS );
	g_hCvarInfAmmoDuration = CreateConVar(		"l4d2_gift_rewards_infammo_duration",		"15.0",			"Duration in seconds of the temporary Infinite Ammo buff.", CVAR_FLAGS, true, 1.0 );
	g_hCvarDamageDuration = CreateConVar(		"l4d2_gift_rewards_damage_duration",		"15.0",			"Duration in seconds of the temporary Increased Damage buff.", CVAR_FLAGS, true, 1.0 );
	g_hCvarDamageMult = CreateConVar(			"l4d2_gift_rewards_damage_mult",			"1.5",			"Damage multiplier for the Increased Damage buff (e.g., 1.5 = +50% damage).", CVAR_FLAGS, true, 1.0, true, 10.0 );
	g_hCvarShieldDuration = CreateConVar(		"l4d2_gift_rewards_shield_duration",		"15.0",			"Duration in seconds of the temporary Damage Reduction / Shield buff.", CVAR_FLAGS, true, 1.0 );
	g_hCvarShieldMult = CreateConVar(			"l4d2_gift_rewards_shield_mult",			"0.5",			"Incoming damage multiplier while shielded (0.0=Invulnerable, 0.5=50% damage reduction).", CVAR_FLAGS, true, 0.0, true, 1.0 );
	g_hCvarChatAnnounce = CreateConVar(			"l4d2_gift_rewards_chat_announce",			"1",			"0=Off, 1=Print a chat message whenever someone gets a gift reward.", CVAR_FLAGS );
	g_hCvarInstructorAnnounce = CreateConVar(	"l4d2_gift_rewards_instructor_announce",	"1",			"0=Off, 1=Show an instructor hint to the player who picked up a gift reward.", CVAR_FLAGS );
	g_hCvarModes = CreateConVar(				"l4d2_gift_rewards_modes",					"",				"Turn on the plugin in these game modes, separate by commas (no spaces). (Empty = all).", CVAR_FLAGS );
	g_hCvarModesOff = CreateConVar(				"l4d2_gift_rewards_modes_off",				"",				"Turn off the plugin in these game modes, separate by commas (no spaces). (Empty = none).", CVAR_FLAGS );
	g_hCvarModesTog = CreateConVar(				"l4d2_gift_rewards_modes_tog",				"0",			"Turn on the plugin in these game modes. 0=All, 1=Coop, 2=Survival, 4=Versus, 8=Scavenge. Add numbers together.", CVAR_FLAGS );
	CreateConVar(								"l4d2_gift_rewards_version",				PLUGIN_VERSION,	"Gift Rewards plugin version.", FCVAR_NOTIFY|FCVAR_DONTRECORD);
	AutoExecConfig(true,						"l4d2_cyberzoio_xmas_gift");

	g_hGameDrop = FindConVar("z_holiday_gift_drop_chance");
	g_hGameDrop.AddChangeHook(ConVarChanged_Cvars);

	g_hCvarMPGameMode = FindConVar("mp_gamemode");
	g_hCvarMPGameMode.AddChangeHook(ConVarChanged_Allow);
	g_hCvarModesTog.AddChangeHook(ConVarChanged_Allow);
	g_hCvarModes.AddChangeHook(ConVarChanged_Allow);
	g_hCvarModesOff.AddChangeHook(ConVarChanged_Allow);
	g_hCvarAllow.AddChangeHook(ConVarChanged_Allow);
	g_hCvarChance1.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarChance2.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarChance3.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarChance4.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarChance5.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarChance6.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarChance7.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarChance8.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarChance9.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarCount.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarDrop.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarSize.AddChangeHook(ConVarChanged_Cvars);
	// g_hCvarSizeStart.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarSpeed.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarHeal.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarRefillTier3.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarInfAmmoDuration.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarDamageDuration.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarDamageMult.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarShieldDuration.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarShieldMult.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarChatAnnounce.AddChangeHook(ConVarChanged_Cvars);
	g_hCvarInstructorAnnounce.AddChangeHook(ConVarChanged_Cvars);

	BuildPath(Path_SM, sPath, sizeof(sPath), "translations/l4d2_cyberzoio_xmas_gift.phrases.txt");
	if( FileExists(sPath) )
	{
		LoadTranslations("l4d2_cyberzoio_xmas_gift.phrases");
		g_bTranslations = true;
	}
	else
	{
		LogError("Missing optional translation file \"%s\". Falling back to default English messages.", sPath);
	}



	// ====================================================================================================
	// COMMANDS
	// ====================================================================================================
	RegAdminCmd("sm_gift",		CmdGift,		ADMFLAG_ROOT);
	RegAdminCmd("sm_gifter",	CmdReward,		ADMFLAG_ROOT);

	if( g_bLateLoad )
	{
		g_bMapStarted = true;

		for( int i = 1; i <= MaxClients; i++ )
		{
			if( IsClientInGame(i) )
				SDKHook(i, SDKHook_OnTakeDamage, OnTakeDamage_Player);
		}

		int ent = -1;
		while( (ent = FindEntityByClassname(ent, "infected")) != -1 )
			SDKHook(ent, SDKHook_OnTakeDamage, OnTakeDamage_Infected);

		ent = -1;
		while( (ent = FindEntityByClassname(ent, "witch")) != -1 )
			SDKHook(ent, SDKHook_OnTakeDamage, OnTakeDamage_Infected);
	}
}

/* Patch Method - replaced with manually spawning
public void OnPluginEnd()
{
	PatchAddress(false);
}
*/

public void OnMapEnd()
{
	g_bMapStarted = false;
	ResetPlugin();
}

public void OnClientPutInServer(int client)
{
	SDKHook(client, SDKHook_OnTakeDamage, OnTakeDamage_Player);
}

public void OnClientDisconnect(int client)
{
	g_fRewarded[client] = 0.0;
	g_fInfAmmoEnd[client] = 0.0;
	g_fDamageEnd[client] = 0.0;
	g_fShieldEnd[client] = 0.0;
}

void ResetPlugin()
{
	for( int i = 1; i <= MaxClients; i++ )
	{
		g_fRewarded[i] = 0.0;
		g_fInfAmmoEnd[i] = 0.0;
		g_fDamageEnd[i] = 0.0;
		g_fShieldEnd[i] = 0.0;
	}

	g_iDeathCount = 0;
}

public void OnMapStart()
{
	g_bMapStarted = true;
	// PrecacheSound(SOUND_DROP);
}



// ====================================================================================================
//					PATCH
// ====================================================================================================
/* Patch Method - replaced with manually spawning
void PatchAddress(int patch)
{
	static bool patched;

	if( !patched && patch )
	{
		patched = true;

		int len = g_ByteSaved.Length;

		for( int i = 0; i < len; i++ )
		{
			// Both not working on Linux
			if( len == 1 ) // Linux
				StoreToAddress(g_Address + view_as<Address>(i), 0x88, NumberType_Int8); // 0x85 JNZ (jump short if non zero) to 0x88 JS (jump near if sign) - always jump - NEW
				// StoreToAddress(g_Address + view_as<Address>(i), 0x78, NumberType_Int8); // 0x85 JNZ (jump short if non zero) to 0x78 JS (jump short if sign) - always jump - OLD
			else
				StoreToAddress(g_Address + view_as<Address>(i), 0x90, NumberType_Int8);
		}
	}
	else if( patched && !patch )
	{
		patched = false;

		int len = g_ByteSaved.Length;

		for( int i = 0; i < len; i++ )
		{
			StoreToAddress(g_Address + view_as<Address>(i), g_ByteSaved.Get(i), NumberType_Int8);
		}
	}
}
*/



// ====================================================================================================
//					COMMANDS
// ====================================================================================================
Action CmdReward(int client, int args)
{
	if( !client )
	{
		ReplyToCommand(client, "[Gift] Command can only be used %s", IsDedicatedServer() ? "in game on a dedicated server." : "in chat on a Listen server.");
		return Plugin_Handled;
	}

	if( !g_bCvarAllow )
	{
		ReplyToCommand(client, "[Gift] Gifts plugin has been turned off.");
		return Plugin_Handled;
	}

	GiveAward(client); return Plugin_Handled;
}

Action CmdGift(int client, int args)
{
	if( !client )
	{
		ReplyToCommand(client, "[Gift] Command can only be used %s", IsDedicatedServer() ? "in game on a dedicated server." : "in chat on a Listen server.");
		return Plugin_Handled;
	}

	if( g_hSDK_CreateGift == null )
	{
		ReplyToCommand(client, "[Gift] Missing gamedata. Cannot use this command.");
		return Plugin_Handled;
	}

	if( !g_bCvarAllow )
	{
		ReplyToCommand(client, "[Gift] Gifts plugin has been turned off.");
		return Plugin_Handled;
	}

	float vPos[3], vAng[3];
	if( !SetTeleportEndPoint(client, vPos, vAng) )
	{
		PrintToChat(client, "[Gift] Cannot place gift, please try again.");
		return Plugin_Handled;
	}

	SDKCall(g_hSDK_CreateGift, vPos, view_as<float>({0.0, 0.0, 0.0}), view_as<float>({0.0, 0.0, 0.0}), view_as<float>({0.0, 0.0, 0.0}), 0);
	return Plugin_Handled;
}



// ====================================================================================================
//					CVARS
// ====================================================================================================
public void OnConfigsExecuted()
{
	IsAllowed();
}

void ConVarChanged_Allow(Handle convar, const char[] oldValue, const char[] newValue)
{
	IsAllowed();
}

void ConVarChanged_Cvars(Handle convar, const char[] oldValue, const char[] newValue)
{
	GetCvars();
}

void GetCvars()
{
	// g_fCvarSizeStart = g_hCvarSizeStart.FloatValue;
	g_fGameDrop = g_hGameDrop.FloatValue;
	g_iCvarCount = g_hCvarCount.IntValue;
	g_fCvarDrop = g_hCvarDrop.FloatValue;
	g_fCvarSize = g_hCvarSize.FloatValue;
	g_fCvarSpeed = g_hCvarSpeed.FloatValue;
	g_iCvarHeal = g_hCvarHeal.IntValue;
	g_bCvarRefillTier3 = g_hCvarRefillTier3.BoolValue;
	g_fCvarInfAmmoDuration = g_hCvarInfAmmoDuration.FloatValue;
	g_fCvarDamageDuration = g_hCvarDamageDuration.FloatValue;
	g_fCvarDamageMult = g_hCvarDamageMult.FloatValue;
	g_fCvarShieldDuration = g_hCvarShieldDuration.FloatValue;
	g_fCvarShieldMult = g_hCvarShieldMult.FloatValue;
	g_bCvarChatAnnounce = g_hCvarChatAnnounce.BoolValue;
	g_bCvarInstructorAnnounce = g_hCvarInstructorAnnounce.BoolValue;

	g_iTotalChance = 0;
	g_iCvarChance1 = GetChance(g_hCvarChance1);
	g_iCvarChance2 = GetChance(g_hCvarChance2);
	g_iCvarChance3 = GetChance(g_hCvarChance3);
	g_iCvarChance4 = GetChance(g_hCvarChance4);
	g_iCvarChance5 = GetChance(g_hCvarChance5);
	g_iCvarChance6 = GetChance(g_hCvarChance6);
	g_iCvarChance7 = GetChance(g_hCvarChance7);
	g_iCvarChance8 = GetChance(g_hCvarChance8);
	g_iCvarChance9 = GetChance(g_hCvarChance9);

	if( g_fCvarDrop < 0.0 ) g_fCvarDrop = g_fGameDrop;
}

int GetChance(ConVar cvar)
{
	int rtn = cvar.IntValue;
	if( rtn )
	{
		g_iTotalChance += rtn;
		rtn = g_iTotalChance;
	}
	return rtn;
}

void IsAllowed()
{
	bool bCvarAllow = g_hCvarAllow.BoolValue;
	bool bAllowMode = IsAllowedGameMode();
	GetCvars();

	if( g_bCvarAllow == false && bCvarAllow == true && bAllowMode == true )
	{
		g_bCvarAllow = true;
		// PatchAddress(true); // Patch Method - replaced with manually spawning

		HookEvent("christmas_gift_grab",	Event_Gift);
		HookEvent("player_death",			Event_Death);
		HookEvent("round_end",				Event_Round, EventHookMode_PostNoCopy);
		HookEvent("weapon_fire",			Event_WeaponFire);
	}

	else if( g_bCvarAllow == true && (bCvarAllow == false || bAllowMode == false) )
	{
		g_bCvarAllow = false;
		// PatchAddress(false); // Patch Method - replaced with manually spawning

		UnhookEvent("christmas_gift_grab",	Event_Gift);
		UnhookEvent("player_death",			Event_Death);
		UnhookEvent("round_end",			Event_Round, EventHookMode_PostNoCopy);
		UnhookEvent("weapon_fire",			Event_WeaponFire);
	}
}

int g_iCurrentMode;
public void L4D_OnGameModeChange(int gamemode)
{
	g_iCurrentMode = gamemode;
}

bool IsAllowedGameMode()
{
	if( g_hCvarMPGameMode == null )
		return false;

	if( g_bLeft4DHooks )
	{
		int iCvarModesTog = g_hCvarModesTog.IntValue;
		if( iCvarModesTog != 0 )
		{
			if( g_iCurrentMode == 0 )
				g_iCurrentMode = L4D_GetGameModeType();

			if( g_iCurrentMode == 0 )
				return false;

			int mode = g_iCurrentMode;
			switch( mode ) // Left4DHooks values are flipped for these modes, sadly
			{
				case 2:		mode = 4;
				case 4:		mode = 2;
			}

			if( !(iCvarModesTog & mode) )
				return false;
		}
	}
	else
	{
		int iCvarModesTog = g_hCvarModesTog.IntValue;
		if( iCvarModesTog != 0 )
		{
			if( g_bMapStarted == false )
				return false;

			g_iCurrentMode = 0;

			int entity = CreateEntityByName("info_gamemode");
			if( IsValidEntity(entity) )
			{
				DispatchSpawn(entity);
				HookSingleEntityOutput(entity, "OnCoop", OnGamemode, true);
				HookSingleEntityOutput(entity, "OnSurvival", OnGamemode, true);
				HookSingleEntityOutput(entity, "OnVersus", OnGamemode, true);
				HookSingleEntityOutput(entity, "OnScavenge", OnGamemode, true);
				ActivateEntity(entity);
				AcceptEntityInput(entity, "PostSpawnActivate");
				if( IsValidEntity(entity) ) // Because sometimes "PostSpawnActivate" seems to kill the ent.
					RemoveEdict(entity); // Because multiple plugins creating at once, avoid too many duplicate ents in the same frame
			}

			if( g_iCurrentMode == 0 )
				return false;

			if( !(iCvarModesTog & g_iCurrentMode) )
				return false;
		}
	}

	char sGameModes[64], sGameMode[64];
	g_hCvarMPGameMode.GetString(sGameMode, sizeof(sGameMode));
	Format(sGameMode, sizeof(sGameMode), ",%s,", sGameMode);

	g_hCvarModes.GetString(sGameModes, sizeof(sGameModes));
	if( sGameModes[0] )
	{
		Format(sGameModes, sizeof(sGameModes), ",%s,", sGameModes);
		if( StrContains(sGameModes, sGameMode, false) == -1 )
			return false;
	}

	g_hCvarModesOff.GetString(sGameModes, sizeof(sGameModes));
	if( sGameModes[0] )
	{
		Format(sGameModes, sizeof(sGameModes), ",%s,", sGameModes);
		if( StrContains(sGameModes, sGameMode, false) != -1 )
			return false;
	}

	return true;
}

void OnGamemode(const char[] output, int caller, int activator, float delay)
{
	if( strcmp(output, "OnCoop") == 0 )
		g_iCurrentMode = 1;
	else if( strcmp(output, "OnSurvival") == 0 )
		g_iCurrentMode = 2;
	else if( strcmp(output, "OnVersus") == 0 )
		g_iCurrentMode = 4;
	else if( strcmp(output, "OnScavenge") == 0 )
		g_iCurrentMode = 8;
}



// ====================================================================================================
//					EVENTS
// ====================================================================================================
public void OnEntityCreated(int entity, const char[] classname)
{
	// if( g_bCvarAllow && (g_fCvarSize || g_fCvarSizeStart) && strcmp(classname, "holiday_gift") == 0 )
	if( g_bCvarAllow && g_fCvarSize && strcmp(classname, "holiday_gift") == 0 )
	{
		// if( g_fCvarSizeStart )
			// SetEntPropFloat(entity, Prop_Send, "m_flModelScale", g_fCvarSizeStart);

		// if( g_fCvarSize )
		CreateTimer(0.1, TimerSize, EntIndexToEntRef(entity), TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
	}
	else if( strcmp(classname, "infected") == 0 || strcmp(classname, "witch") == 0 )
	{
		SDKHook(entity, SDKHook_OnTakeDamage, OnTakeDamage_Infected);
	}
}

Action TimerSize(Handle timer, int entity)
{
	if( g_fCvarSize <= 0.0 )
		return Plugin_Stop;

	if( EntRefToEntIndex(entity) != INVALID_ENT_REFERENCE )
	{
		float scale = GetEntPropFloat(entity, Prop_Send, "m_flModelScale") - (1.0 / g_fCvarSize / 10);
		if( scale > 0.1 )
			SetEntPropFloat(entity, Prop_Send, "m_flModelScale", scale);
		else
			return Plugin_Stop;

		return Plugin_Continue;
	}
	return Plugin_Stop;
}

void Event_Round(Event event, const char[] name, bool dontBroadcast)
{
	ResetPlugin();
}

void Event_Death(Event event, const char[] name, bool dontBroadcast)
{
	if( g_fCvarDrop )
	{
		int client = GetClientOfUserId(event.GetInt("userid"));

		if( client && GetClientTeam(client) == 3 )
		{
			g_iDeathCount++;

			if( g_iCvarCount == 0 || g_iDeathCount >= g_iCvarCount )
			{
				if( GetRandomFloat(0.0, 1.0) <= g_fCvarDrop )
				{
					g_iDeathCount = 0;

					float vPos[3];
					GetClientAbsOrigin(client, vPos);

					SDKCall(g_hSDK_CreateGift, vPos, view_as<float>({0.0, 0.0, 0.0}), view_as<float>({0.0, 0.0, 0.0}), view_as<float>({0.0, 0.0, 0.0}), 0);
				}
			}
		}
	}
}

void Event_Gift(Event event, const char[] name, bool dontBroadcast)
{
	int client = GetClientOfUserId(event.GetInt("userid"));

	GiveAward(client);
}

void GiveAward(int client)
{
	if( client > 0 && client <= MaxClients && IsClientInGame(client) && GetClientTeam(client) == 2 )
	{
		if( g_iTotalChance <= 0 )
			return;

		int random = GetRandomInt(1, g_iTotalChance);
		// PrintToServer("Reward random %d/%d (%d %d %d)", random, g_iTotalChance, g_iCvarChance1, g_iCvarChance2, g_iCvarChance3);

		if(			g_iCvarChance1 && random <= g_iCvarChance1 )		random = 1;
		else if(	g_iCvarChance2 && random <= g_iCvarChance2 )		random = 2;
		else if(	g_iCvarChance3 && random <= g_iCvarChance3 )		random = 3;
		else if(	g_iCvarChance4 && random <= g_iCvarChance4 )		random = 4;
		else if(	g_iCvarChance5 && random <= g_iCvarChance5 )		random = 5;
		else if(	g_iCvarChance6 && random <= g_iCvarChance6 )		random = 6;
		else if(	g_iCvarChance7 && random <= g_iCvarChance7 )		random = 7;
		else if(	g_iCvarChance8 && random <= g_iCvarChance8 )		random = 8;
		else if(	g_iCvarChance9 && random <= g_iCvarChance9 )		random = 9;
		else random = 0;
		// PrintToServer("Reward chosen %d", random);

		if( random )
		{
			char sHint[128];

			switch( random )
			{
				case 1:
				{
					bool bCanRefill = true;

					if( g_bLeft4DHooks && !g_bCvarRefillTier3 )
					{
						int weaponIndex = GetPlayerWeaponSlot(client, 0);
						if( weaponIndex != -1 )
						{
							char sClassname[64];
							GetEdictClassname(weaponIndex, sClassname, sizeof(sClassname));
							int tier = L4D2_GetIntWeaponAttribute(sClassname, L4D2IWA_Tier);
							if( tier == 0 )
								bCanRefill = false;
						}
					}

					if( bCanRefill )
					{
						RefillAmmo(client);
						AnnounceReward(client, "REWARD_AMMO_PLAYER", "REWARD_AMMO", "Ammo", "Rewarded Ammo", sHint, sizeof(sHint));
					}
					else
					{
						AnnounceReward(client, "REWARD_AMMO_FAILURE_PLAYER", "REWARD_AMMO_FAILURE", "Ammo (weapon cannot be refilled)", "Rewarded Ammo... But your weapon can't be refilled.", sHint, sizeof(sHint));
					}
				}
				case 2:
				{
					HealPlayer(client);
					AnnounceReward(client, "REWARD_HEALTH_PLAYER", "REWARD_HEALTH", "Health", "Rewarded Health", sHint, sizeof(sHint));
				}
				case 3:
				{
					AwardSpeed(client);
					AnnounceReward(client, "REWARD_SPEED_PLAYER", "REWARD_SPEED", "Speed", "Rewarded Speed", sHint, sizeof(sHint), g_fCvarSpeed);
				}
				case 4:
				{
					if( GiveUpgradeAmmo(client, false) )
						AnnounceReward(client, "REWARD_INCENDIARY_PLAYER", "REWARD_INCENDIARY", "Incendiary Ammo", "Rewarded Incendiary Ammo", sHint, sizeof(sHint));
					else
						AnnounceReward(client, "REWARD_UPGRADE_AMMO_FAILURE_PLAYER", "REWARD_UPGRADE_AMMO_FAILURE", "Incendiary Ammo (weapon incompatible)", "Rewarded Special Ammo... But your weapon can't receive it.", sHint, sizeof(sHint));
				}
				case 5:
				{
					if( GiveUpgradeAmmo(client, true) )
						AnnounceReward(client, "REWARD_EXPLOSIVE_PLAYER", "REWARD_EXPLOSIVE", "Explosive Ammo", "Rewarded Explosive Ammo", sHint, sizeof(sHint));
					else
						AnnounceReward(client, "REWARD_UPGRADE_AMMO_FAILURE_PLAYER", "REWARD_UPGRADE_AMMO_FAILURE", "Explosive Ammo (weapon incompatible)", "Rewarded Special Ammo... But your weapon can't receive it.", sHint, sizeof(sHint));
				}
				case 6:
				{
					if( GiveLaserSight(client) )
						AnnounceReward(client, "REWARD_LASER_PLAYER", "REWARD_LASER", "Laser Sight", "Rewarded Laser Sight", sHint, sizeof(sHint));
					else
						AnnounceReward(client, "REWARD_LASER_FAILURE_PLAYER", "REWARD_LASER_FAILURE", "Laser Sight (weapon incompatible)", "Rewarded Laser Sight... But your weapon can't receive it.", sHint, sizeof(sHint));
				}
				case 7:
				{
					AwardInfiniteAmmo(client);
					AnnounceReward(client, "REWARD_INFAMMO_PLAYER", "REWARD_INFAMMO", "Infinite Ammo", "Rewarded Infinite Ammo", sHint, sizeof(sHint), g_fCvarInfAmmoDuration);
				}
				case 8:
				{
					AwardDamageBoost(client);
					AnnounceReward(client, "REWARD_DAMAGE_PLAYER", "REWARD_DAMAGE", "Damage Boost", "Rewarded Damage Boost", sHint, sizeof(sHint), g_fCvarDamageDuration);
				}
				case 9:
				{
					AwardShield(client);
					AnnounceReward(client, "REWARD_SHIELD_PLAYER", "REWARD_SHIELD", "Damage Shield", "Rewarded Damage Shield", sHint, sizeof(sHint), g_fCvarShieldDuration);
				}
			}

			SendInstructorHint(client, sHint);
		}
	}
}

void AnnounceReward(int client, const char[] chatPhrase, const char[] hintPhrase, const char[] fallbackReward, const char[] fallbackHint, char[] hintOut, int hintMaxLen, float duration = -1.0)
{
	int iSeconds = RoundToNearest(duration);

	if( g_bCvarChatAnnounce )
	{
		if( g_bTranslations )
		{
			if( duration >= 0.0 )
				PrintToChatAll("\x04[\x05Gift\x04] \x01%t", chatPhrase, client, iSeconds);
			else
				PrintToChatAll("\x04[\x05Gift\x04] \x01%t", chatPhrase, client);
		}
		else
		{
			if( duration >= 0.0 )
				PrintToChatAll("\x04[\x05Gift\x04] \x01Rewarded \x05%s \x01to \x04%N \x01(\x05%ds\x01)", fallbackReward, client, iSeconds);
			else
				PrintToChatAll("\x04[\x05Gift\x04] \x01Rewarded \x05%s \x01to \x04%N", fallbackReward, client);
		}
	}

	if( g_bCvarInstructorAnnounce )
	{
		if( g_bTranslations )
		{
			if( duration >= 0.0 )
				FormatEx(hintOut, hintMaxLen, "%T", hintPhrase, client, iSeconds);
			else
				FormatEx(hintOut, hintMaxLen, "%T", hintPhrase, client);
		}
		else
		{
			if( duration >= 0.0 )
				FormatEx(hintOut, hintMaxLen, "%s (%ds)", fallbackHint, iSeconds);
			else
				strcopy(hintOut, hintMaxLen, fallbackHint);
		}
	}
}

void SendInstructorHint(int client, const char[] caption)
{
	if( !g_bCvarInstructorAnnounce || !caption[0] )
		return;

	Event event = CreateEvent("instructor_server_hint_create");
	if( event == null )
		return;

	event.SetString("hint_name", "");
	event.SetString("hint_replace_key", "");
	event.SetInt("hint_target", client);
	event.SetInt("hint_activator_userid", GetClientUserId(client));
	event.SetInt("hint_static", 1);
	event.SetInt("hint_timeout", 5);
	event.SetString("hint_icon_onscreen", "icon_tip");
	event.SetString("hint_icon_offscreen", "icon_tip");
	event.SetString("hint_caption", caption);
	event.SetString("hint_activator_caption", "");
	event.SetString("hint_color", "255,255,255");
	event.SetFloat("hint_icon_offset", 0.0);
	event.SetFloat("hint_range", 0.0);
	event.SetInt("hint_flags", 0);
	event.SetString("hint_binding", "");
	event.SetBool("hint_allow_nodraw_target", true);
	event.SetBool("hint_nooffscreen", false);
	event.SetBool("hint_forcecaption", true);
	event.SetBool("hint_local_player_only", false);
	event.SetBool("hint_suppress_rest", true);
	event.FireToClient(client);
	event.Cancel();
}

void AwardSpeed(int client)
{
	Event event = CreateEvent("adrenaline_used");
	if( event != null )
	{
		event.SetInt("userid", GetClientUserId(client));
		event.FireToClient(client);
		event.Cancel();
	}

	static int timerAddress = -1;
	if( timerAddress == -1 )
	{
		int prop = FindSendPropInfo("CTerrorPlayer", "m_bAdrenalineActive");
		if( prop > 12 )
			timerAddress = prop - 12;
	}

	if( timerAddress > 0 )
	{
		SetEntDataFloat(client, timerAddress + 4, g_fCvarSpeed);
		SetEntDataFloat(client, timerAddress + 8, GetGameTime() + g_fCvarSpeed);
		SetEntProp(client, Prop_Send, "m_bAdrenalineActive", 1, 1);
	}

	if( g_bWeaponHandling )
		g_fRewarded[client] = GetGameTime() + g_fCvarSpeed;
}

bool GiveUpgradeAmmo(int client, bool explosive)
{
	int weapon = GetPlayerWeaponSlot(client, 0);
	if( weapon == -1 || !HasEntProp(weapon, Prop_Send, "m_upgradeBitVec") )
		return false;

	char sClassname[64];
	GetEdictClassname(weapon, sClassname, sizeof(sClassname));
	if( strcmp(sClassname, "weapon_grenade_launcher") == 0 )
		return false;

	if( g_bLeft4DHooks && !g_bCvarRefillTier3 )
	{
		int tier = L4D2_GetIntWeaponAttribute(sClassname, L4D2IWA_Tier);
		if( tier == 0 )
			return false;
	}

	// Clear existing incendiary/explosive bits (preserve laser sight bit 4) so upgrade_add always refills a full clip
	int upgradeBits = GetEntProp(weapon, Prop_Send, "m_upgradeBitVec");
	SetEntProp(weapon, Prop_Send, "m_upgradeBitVec", upgradeBits & ~3);

	int bits = GetUserFlagBits(client);
	int flags = GetCommandFlags("upgrade_add");
	SetUserFlagBits(client, ADMFLAG_ROOT);
	SetCommandFlags("upgrade_add", flags & ~FCVAR_CHEAT);
	FakeClientCommand(client, explosive ? "upgrade_add EXPLOSIVE_AMMO" : "upgrade_add INCENDIARY_AMMO");
	SetUserFlagBits(client, bits);
	SetCommandFlags("upgrade_add", flags);

	Event event = CreateEvent("ammo_pickup");
	if( event != null )
	{
		event.SetInt("userid", GetClientUserId(client));
		event.FireToClient(client);
		event.Cancel();
	}

	return true;
}

bool GiveLaserSight(int client)
{
	int weapon = GetPlayerWeaponSlot(client, 0);
	if( weapon == -1 || !HasEntProp(weapon, Prop_Send, "m_upgradeBitVec") )
		return false;

	int upgradeBits = GetEntProp(weapon, Prop_Send, "m_upgradeBitVec");
	if( upgradeBits & 4 )
		return false;

	int bits = GetUserFlagBits(client);
	int flags = GetCommandFlags("upgrade_add");
	SetUserFlagBits(client, ADMFLAG_ROOT);
	SetCommandFlags("upgrade_add", flags & ~FCVAR_CHEAT);
	FakeClientCommand(client, "upgrade_add LASER_SIGHT");
	SetUserFlagBits(client, bits);
	SetCommandFlags("upgrade_add", flags);

	return true;
}

void AwardInfiniteAmmo(int client)
{
	g_fInfAmmoEnd[client] = GetGameTime() + g_fCvarInfAmmoDuration;

	int weapon = GetPlayerWeaponSlot(client, 0);
	if( weapon != -1 && HasEntProp(weapon, Prop_Send, "m_iClip1") && GetEntProp(weapon, Prop_Send, "m_iClip1") <= 0 )
	{
		if( g_bLeft4DHooks )
		{
			char sTemp[32];
			GetEdictClassname(weapon, sTemp, sizeof(sTemp));
			int clip = L4D2_GetIntWeaponAttribute(sTemp, L4D2IWA_ClipSize);
			if( clip > 0 )
				SetEntProp(weapon, Prop_Send, "m_iClip1", clip);
		}
		else
		{
			SetEntProp(weapon, Prop_Send, "m_iClip1", 1);
		}
	}

	Event event = CreateEvent("ammo_pickup");
	if( event != null )
	{
		event.SetInt("userid", GetClientUserId(client));
		event.FireToClient(client);
		event.Cancel();
	}
}

void AwardDamageBoost(int client)
{
	g_fDamageEnd[client] = GetGameTime() + g_fCvarDamageDuration;
}

void AwardShield(int client)
{
	g_fShieldEnd[client] = GetGameTime() + g_fCvarShieldDuration;
}

void Event_WeaponFire(Event event, const char[] name, bool dontBroadcast)
{
	int client = GetClientOfUserId(event.GetInt("userid"));
	if( client <= 0 || client > MaxClients || g_fInfAmmoEnd[client] <= GetGameTime() )
		return;

	if( !IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != 2 )
		return;

	int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
	if( weapon <= MaxClients || !IsValidEntity(weapon) )
		return;

	if( weapon != GetPlayerWeaponSlot(client, 0) && weapon != GetPlayerWeaponSlot(client, 1) )
		return;

	if( !HasEntProp(weapon, Prop_Send, "m_iClip1") )
		return;

	int clip = GetEntProp(weapon, Prop_Send, "m_iClip1");
	if( clip > 0 )
	{
		SetEntProp(weapon, Prop_Send, "m_iClip1", clip + 1);

		if( HasEntProp(weapon, Prop_Send, "m_nUpgradedPrimaryAmmoLoaded") )
		{
			int upgraded = GetEntProp(weapon, Prop_Send, "m_nUpgradedPrimaryAmmoLoaded");
			if( upgraded > 0 )
				SetEntProp(weapon, Prop_Send, "m_nUpgradedPrimaryAmmoLoaded", upgraded + 1);
		}
	}
}

Action OnTakeDamage_Player(int victim, int &attacker, int &inflictor, float &damage, int &damagetype)
{
	if( !g_bCvarAllow || damage <= 0.0 )
		return Plugin_Continue;

	int victimTeam = GetClientTeam(victim);

	if( victimTeam == 2 && g_fShieldEnd[victim] > GetGameTime() )
	{
		if( g_fCvarShieldMult <= 0.0 )
			return Plugin_Handled;

		damage *= g_fCvarShieldMult;
		return Plugin_Changed;
	}

	if( victimTeam == 3 && attacker > 0 && attacker <= MaxClients && g_fDamageEnd[attacker] > GetGameTime() && IsClientInGame(attacker) && GetClientTeam(attacker) == 2 )
	{
		damage *= g_fCvarDamageMult;
		return Plugin_Changed;
	}

	return Plugin_Continue;
}

Action OnTakeDamage_Infected(int victim, int &attacker, int &inflictor, float &damage, int &damagetype)
{
	if( !g_bCvarAllow || damage <= 0.0 )
		return Plugin_Continue;

	if( attacker > 0 && attacker <= MaxClients && g_fDamageEnd[attacker] > GetGameTime() && IsClientInGame(attacker) && GetClientTeam(attacker) == 2 )
	{
		damage *= g_fCvarDamageMult;
		return Plugin_Changed;
	}

	return Plugin_Continue;
}

void RefillAmmo(int client)
{
	Event event = CreateEvent("ammo_pickup");
	if( event != null )
	{
		event.SetInt("userid", GetClientUserId(client));
		event.FireToClient(client);
		event.Cancel();
	}

	// Refill primary
	int weapon = GetPlayerWeaponSlot(client, 0);
	if( weapon != -1 )
	{
		int ammotype = GetEntProp(weapon, Prop_Send, "m_iPrimaryAmmoType");
		if( ammotype != -1 )
			GivePlayerAmmo(client, 9999, ammotype, true);

		/// Refill clip
		if( g_bLeft4DHooks )
		{
			char sTemp[32];
			GetEdictClassname(weapon, sTemp, sizeof(sTemp));
			int clip = L4D2_GetIntWeaponAttribute(sTemp, L4D2IWA_ClipSize);
			if( clip > 0 )
				SetEntProp(weapon, Prop_Send, "m_iClip1", clip);
		}
	}

	// This gives to lobby owner, Valve code: result = (CBaseCombatCharacter *)UTIL_PlayerByIndex(1);
	// int bits = GetUserFlagBits(client);
	// int flags = GetCommandFlags("givecurrentammo");
	// SetUserFlagBits(client, ADMFLAG_ROOT);
	// SetCommandFlags("givecurrentammo", flags & ~FCVAR_CHEAT);
	// FakeClientCommand(client, "givecurrentammo");
	// SetUserFlagBits(client, bits);
	// SetCommandFlags("givecurrentammo", flags);
}

void HealPlayer(int client)
{
	if( g_bLeft4DHooks && IsPlayerIncapacitated(client) )
	{
		L4D_ReviveSurvivor(client);
		return;
	}

	if( g_iCvarHeal > 0 )
	{
		int iHealth = GetClientHealth(client);
		int iTempHealth = GetPlayerTempHealth(client);
		if( iHealth + iTempHealth + g_iCvarHeal > 100 )
			SetPlayerTempHealth(client, (100 - iHealth) > 0 ? (100 - iHealth) : 0);
		else
			SetPlayerTempHealth(client, g_iCvarHeal + iTempHealth);

		Event event = CreateEvent("pills_used");
		if( event != null )
		{
			int userid = GetClientUserId(client);
			event.SetInt("userid", userid);
			event.SetInt("subject", userid);
			event.FireToClient(client);
			event.Cancel();
		}
	}
	else
	{
		int bits = GetUserFlagBits(client);
		int flags = GetCommandFlags("give");
		SetUserFlagBits(client, ADMFLAG_ROOT);
		SetCommandFlags("give", flags & ~FCVAR_CHEAT);
		FakeClientCommand(client, "give health");
		SetUserFlagBits(client, bits);
		SetCommandFlags("give", flags);
	}
}

stock bool IsPlayerIncapacitated(int client)
{
	return GetEntProp(client, Prop_Send, "m_isIncapacitated", 1) != 0;
}

stock int GetPlayerTempHealth(int client)
{
	static ConVar painPillsDecayCvar;
	if( painPillsDecayCvar == null )
	{
		painPillsDecayCvar = FindConVar("pain_pills_decay_rate");
		if( painPillsDecayCvar == null )
			return 0;
	}

	int tempHealth = RoundToCeil(GetEntPropFloat(client, Prop_Send, "m_healthBuffer") - ((GetGameTime() - GetEntPropFloat(client, Prop_Send, "m_healthBufferTime")) * painPillsDecayCvar.FloatValue)) - 1;
	return tempHealth < 0 ? 0 : tempHealth;
}

stock void SetPlayerTempHealth(int client, int tempHealth)
{
	SetEntPropFloat(client, Prop_Send, "m_healthBuffer", float(tempHealth));
	SetEntPropFloat(client, Prop_Send, "m_healthBufferTime", GetGameTime());
}



// ====================================================================================================
//					WEAPON HANDLING
// ====================================================================================================
public void WH_OnMeleeSwing(int client, int weapon, float &speedmodifier)
{
	speedmodifier = SpeedModifier(client, speedmodifier); //send speedmodifier to be modified
}

public void WH_OnStartThrow(int client, int weapon, L4D2WeaponType weapontype, float &speedmodifier)
{
	speedmodifier = SpeedModifier(client, speedmodifier);
}

public void WH_OnReadyingThrow(int client, int weapon, L4D2WeaponType weapontype, float &speedmodifier)
{
	speedmodifier = SpeedModifier(client, speedmodifier);
}

public void WH_OnReloadModifier(int client, int weapon, L4D2WeaponType weapontype, float &speedmodifier)
{
	speedmodifier = SpeedModifier(client, speedmodifier);
}

public void WH_OnGetRateOfFire(int client, int weapon, L4D2WeaponType weapontype, float &speedmodifier)
{
	speedmodifier = SpeedModifier(client, speedmodifier);
}

public void WH_OnDeployModifier(int client, int weapon, L4D2WeaponType weapontype, float &speedmodifier)
{
	speedmodifier = SpeedModifier(client, speedmodifier);
}

float SpeedModifier(int iClient, float speedmodifier)
{
	if( g_fRewarded[iClient] > GetGameTime() )
	{
		speedmodifier = speedmodifier * 1.5;// multiply current modifier to not overwrite any existing modifiers already
	}
	return speedmodifier;
}



// ====================================================================================================
//					POSITION
// ====================================================================================================
bool SetTeleportEndPoint(int client, float vPos[3], float vAng[3])
{
	GetClientEyePosition(client, vPos);
	GetClientEyeAngles(client, vAng);

	Handle trace = TR_TraceRayFilterEx(vPos, vAng, MASK_SHOT, RayType_Infinite, _TraceFilter);

	if( TR_DidHit(trace) )
	{
		float vNorm[3];
		TR_GetEndPosition(vPos, trace);
		TR_GetPlaneNormal(trace, vNorm);
		float angle = vAng[1];
		GetVectorAngles(vNorm, vAng);

		if( vNorm[2] == 1.0 )
		{
			vAng[0] = 0.0;
			vAng[1] += angle;
		}
		else
		{
			vAng[0] = 0.0;
			vAng[1] += angle - 90.0;
		}
	}
	else
	{
		delete trace;
		return false;
	}

	delete trace;
	return true;
}

bool _TraceFilter(int entity, int contentsMask)
{
	return entity > MaxClients || !entity;
}