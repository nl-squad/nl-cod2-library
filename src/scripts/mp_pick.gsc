#include blanco\utils;

main()
{
    ambientPlay("ambient_france");

    [[ level.registerTeleportsForAll ]]("tp");
    [[ level.registerTeleportsForBotsOnly ]]("tpbot");

    level RegisterDelayCallback("ownerCredits", ::ownerCredits, 12 * 60);

    thread elevator_control();
    thread tiles_init();
    thread spin_floor();
    thread spin_arms();
    thread spikes_init();
    thread spin_digger();
    thread room_messages_init();
}


ownerCredits()
{
    iPrintlnBold("Map was made by Daveyyy");
    iPrintlnBold("in October 2026");
}


// ELEVATOR SYSTEM
elevator_control()
{
    level.elevator_busy = false;

    triggers = getentarray("elevator_trigger", "targetname");

    for (i = 0; i < triggers.size; i++)
    {
        triggers[i] thread elevator_trigger_wait();
    }
}


elevator_trigger_wait()
{
    while (1)
    {
        self waittill("trigger", player);

        if (level.elevator_busy)
            continue;

        level.elevator_busy = true;

        elevator = getent("elevator", "targetname");

        elevator movez(495, 4, 0, 0);
        elevator waittill("movedone");

        wait(4);

        elevator movez(-495, 4, 0, 0);
        elevator waittill("movedone");

        level.elevator_busy = false;
    }
}


// SET UP THREE TILES
tiles_init()
{
    tile_names = [];
    tile_names[0] = "tile1";
    tile_names[1] = "tile2";
    tile_names[2] = "tile3";

    for (i = 0; i < tile_names.size; i++)
    {
        tile = getent(tile_names[i], "targetname");

        if (isdefined(tile))
        {
            tile thread tile_loop();
        }
    }
}


// RANDOM TILE SHAKE AND DISAPPEAR LOOP
tile_loop()
{
    wait(randomint(6));

    for (;;)
    {
        wait(5 + randomint(21));

        for (i = 0; i < 10; i++)
        {
            self movex(3, 0.08, 0, 0);
            self waittill("movedone");

            self movex(-3, 0.08, 0, 0);
            self waittill("movedone");
        }

        self notsolid();
        self hide();

        wait(8);

        self show();
        self solid();
    }
}


// ROTATING FLOOR - anticlockwise, does not carry players
spin_floor()
{
    floor = getent("floor1", "targetname");
    pivot = getent("floor1_origin", "targetname");

    if (!isdefined(floor))
        return;

    if (!isdefined(pivot))
        return;

    floor linkto(pivot);

    while (1)
    {
        pivot rotateyaw(360, 10);
        wait(10);
    }
}


// CENTRE CYLINDER WITH 4 ARMS - clockwise, spins in place, knocks players off
// needs an origin brush inside the arms1 brushmodel
spin_arms()
{
    arms = getent("arms1", "targetname");

    if (!isdefined(arms))
        return;

    arms solid();

    while (1)
    {
        arms rotateyaw(-360, 8);
        wait(8);
    }
}

arms_bob()
{
    // ---- SETTINGS ----
    height = 40;     // how far it moves up (and back down), in units
    time   = 2.5;    // seconds for each up or down move
    ease   = 0.8;    // smooth start/stop time (must be less than half of "time")
    // ------------------

    for (;;)
    {
        self movez(height, time, ease, ease);
        self waittill("movedone");

        self movez(height * -1, time, ease, ease);
        self waittill("movedone");
    }
}


// SPIKES - all move up and down together, never stops
spikes_init()
{
    spikes = getentarray("spikes", "targetname");

    for (i = 0; i < spikes.size; i++)
    {
        spikes[i] thread spike_loop();
    }
}


spike_loop()
{
    for (;;)
    {
        self movez(-65, 2, 0, 0);
        self waittill("movedone");

        self movez(65, 2, 0, 0);
        self waittill("movedone");
    }
}


// BIG CYLINDER WITH SPIKES - spins in place on its long axis, never stops
// needs an origin brush inside the digger brushmodel
spin_digger()
{
    digger = getent("digger", "targetname");

    if (!isdefined(digger))
        return;

    // ---- SETTINGS ----
    axis = "y";    // "x" if the cylinder's long side runs along the X axis
                   // "y" if it runs along the Y axis
    turn = 6;      // seconds for one full turn (smaller = faster)
    // ------------------

    digger solid();

    while (1)
    {
        if (axis == "x")
            digger rotateroll(-360, turn);
        else
            digger rotatepitch(-360, turn);

        wait(turn);
    }
}


// ROOM MESSAGES - each player sees a room's message once when they first enter it
room_messages_init()
{
    names = [];
    texts = [];

    names[0] = "room_blue";
    texts[0] = "Don't fall into the lava";

    names[1] = "room_red";
    texts[1] = "Don't get hit";

    for (i = 0; i < names.size; i++)
    {
        triggers = getentarray(names[i], "targetname");

        for (j = 0; j < triggers.size; j++)
        {
            triggers[j] thread room_message_trigger(texts[i]);
        }
    }
}


room_message_trigger(text)
{
    for (;;)
    {
        self waittill("trigger", player);

        if (!isdefined(player))
            continue;

        if (!isdefined(player.room_msg_seen))
            player.room_msg_seen = [];

        name = self.targetname;

        if (isdefined(player.room_msg_seen[name]))
            continue;

        player.room_msg_seen[name] = true;

        player iprintlnbold(text);
    }
}