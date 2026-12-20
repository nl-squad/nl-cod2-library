#include blanco\utils;

main()
{
	ambientPlay("ambient_france_nl");
	[[ level.registerTeleportsForAll ]]("tp");
	[[ level.registerTeleportsForBotsOnly ]]("tpbot");
	level RegisterDelayCallback("ownerCredits", ::ownerCredits, 12 * 60);
	thread wall();
}

ownerCredits()
{
	iPrintlnBold("Map was made by TyreX");
	iPrintlnBold("in September 2012");
}

wall()
{
	wall = getEnt("wall", "targetname");

	wait 300;
	iPrintlnBold("Luger is ^2Available");

	wall moveZ(60, 2);
	wall waittill("movedone");
}