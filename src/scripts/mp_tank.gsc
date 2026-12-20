#include blanco\utils;

main()
{
	ambientPlay("ambient_africa_nl");
	level RegisterDelayCallback("ownerCredits", ::ownerCredits, 12 * 60);
	thread secret();
}

ownerCredits()
{
	iPrintlnBold("Map was made by Bozzy");
	iPrintlnBold("in May 2014");
}

secret()
{
	secret = getEnt("secret", "targetname");

	wait 300;
	iPrintlnBold("Lugers are ^2Available");
	secret moveZ(-60, 2);
	secret waittill("movedone");
}