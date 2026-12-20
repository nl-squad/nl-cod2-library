#include blanco\utils;

main()
{
	ambientPlay("ambient_bunker_nl");
	[[ level.registerTeleportsForAll ]]("tp");
	[[ level.registerTeleportsForBotsOnly ]]("tpbot");
	level RegisterDelayCallback("ownerCredits", ::ownerCredits, 12 * 60);
	thread elevator1();
	thread elevator2();
	thread wall();
}

ownerCredits()
{
	iPrintlnBold("Map was made by Dusza");
	iPrintlnBold("in January 2014");
}

elevator1()
{
	elevator1 = getEnt("elevator1", "targetname");

	if(!isDefined(elevator1))
	{
		wait 20;
		iPrintlnBold("^1Entity named 'elevator1' not found");
		return;
	}

	while(1)
	{
		elevator1 moveZ(-368, 3);
		elevator1 waittill ("movedone");
		wait 4;

		elevator1 moveZ(368, 3);
		elevator1 waittill ("movedone");
		wait 2;
	}
}

elevator2()
{
	elevator2 = getEnt("elevator2", "targetname");

	if(!isDefined(elevator2))
	{
		wait 20;
		iPrintlnBold("^1Entity named 'elevator2' not found");
		return;
	}

	while(1)
	{
		elevator2 moveZ(-368, 3);
		elevator2 waittill ("movedone");
		wait 4;

		elevator2 moveZ(368, 3);
		elevator2 waittill ("movedone");
		wait 2;
	}
}

wall()
{
	wall = getEnt("wall", "targetname");

	wait 300;
	iPrintlnBold("Luger is ^2Available");

	wall moveZ(48, 2);
	wall waittill("movedone");
}

