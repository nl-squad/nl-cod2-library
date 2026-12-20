#include blanco\utils;

main()
{
	ambientPlay("ambient_bunker_nl");
	[[ level.registerTeleportsForAll ]]("tp");
	[[ level.registerTeleportsForBotsOnly ]]("tpbot");
	level RegisterDelayCallback("ownerCredits", ::ownerCredits, 12 * 60);
	thread wall();
}

ownerCredits()
{
	iPrintlnBold("Map was made by damO");
	iPrintlnBold("in September 2012");
}

wall()
{
	wall = getEnt("wall", "targetname");

	wait 300;
	iPrintlnBold("Lugers are ^2Available");

	wall moveZ(48, 2);
	wall waittill("movedone");
}