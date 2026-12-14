#if defined _l4d2_cyberzoio_createsurvivorbot_included
 #endinput
#endif
#define _l4d2_cyberzoio_createsurvivorbot_included

/**
 * Try to spawn a survivor bot without limit
 * 
 * Note: If not enough player slots, it will fail to spawn
 *
 * @return				Client index of bot or -1 on failure
 */
native int CreateSurvivorBot();

public SharedPlugin __pl_l4d2_cyberzoio_createsurvivorbot =
{
	name = "l4d2_cyberzoio_createsurvivorbot",
	file = "l4d2_cyberzoio_createsurvivorbot.smx",
	#if defined REQUIRE_PLUGIN
	required = 1
	#else
	required = 0
	#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_l4d2_cyberzoio_createsurvivorbot_SetNTVOptional()
{
	MarkNativeAsOptional("CreateSurvivorBot");
}
#endif