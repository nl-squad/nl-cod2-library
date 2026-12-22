#include blanco\utils;

main()
{
	ambientPlay("ambient_russia_nl");
	[[ level.registerTeleportsForAll ]]("tp");
	[[ level.registerTeleportsForBotsOnly ]]("tpbot");
	level RegisterDelayCallback("ownerCredits", ::ownerCredits, 12 * 60);
	thread wall();
}

ownerCredits()
{
	iPrintlnBold("Map was made by Davis & Ziemia");
	iPrintlnBold("in August 2013");
}

wall()
{
	wall = getEnt("wall", "targetname");

	wait 300;
	iPrintlnBold("Luger is ^2Available");

	wall moveX(-200, 3);
	wall waittill("movedone");
}