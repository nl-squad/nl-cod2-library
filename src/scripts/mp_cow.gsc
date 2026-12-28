#include blanco\utils;

main()
{
	ambientPlay("ambient_russia_nl");
	level RegisterDelayCallback("ownerCredits", ::ownerCredits, 12 * 60);
	thread wall();
}

ownerCredits()
{
	iPrintlnBold("Map was made by Bozzy");
	iPrintlnBold("in May 2023");
}

wall()
{
	wall = getEnt("wall", "targetname");

	wait 300;
	iPrintlnBold("Luger is ^2Available");
	wall moveZ(100, 2);
	wall waittill("movedone");
}