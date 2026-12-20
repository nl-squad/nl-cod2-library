#include blanco\utils;

main()
{
	ambientPlay("ambient_bunker_nl");
	level RegisterDelayCallback("ownerCredits", ::ownerCredits, 12 * 60);
	thread wall();
	thread window();
}

ownerCredits()
{
	iPrintlnBold("Map was made by Mlotek");
	iPrintlnBold("in November 2012");
}

wall()
{
	wall = getEnt("wall", "targetname");

	wait 180;
	iPrintlnBold("Luger is ^2Available");
	wall moveZ(100, 2);
	wall waittill("movedone");
}

window()
{
	window = getEnt("window", "targetname");
	trig = getEnt("window_trig", "targetname");
	trig setHintString("Reduce Hunters' Sight ^315 ^7s ");

	window movez(40, 2);
	window waittill ("movedone");

	while(1)
	{
		trig waittill ("trigger");

		window moveZ(-40, 2);
		window waittill ("movedone");
		wait 15;

		window moveZ(40, 2);
		window waittill ("movedone");
		wait 10;
	}
}