#include blanco\utils;

main()
{
    ambientPlay("ambient_bunker_nl");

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
    iPrintlnBold("Map was made by Daveyy");
    iPrintlnBold("in October 2026");
}

// ELEVATOR SYSTEM - runs on its own, no trigger needed
// starts at the top, goes down, waits, goes up, waits, and repeats forever
elevator_control()
{
    elevator = getent("elevator", "targetname");

    if (!isdefined(elevator))
        return;

    // ---- SETTINGS ----
    height     = 495;   // how far it travels, in units
    movetime   = 4;     // seconds to travel each way
    waittime   = 6;     // seconds it waits at the bottom and at the top
    startdelay = 0;     // seconds before the first move after the map loads
    // ------------------

    wait(startdelay);

    for (;;)
    {
        elevator movez(height * -1, movetime, 0, 0);
        elevator waittill("movedone");

        wait(waittime);

        elevator movez(height, movetime, 0, 0);
        elevator waittill("movedone");

        wait(waittime);
    }
}


// FLOOR TILES - one tile at a time shakes and disappears, in random order
// waits a random time between minwait and maxwait before each one
tiles_init()
{
    tile_names = [];
    tile_names[0] = "tile1";
    tile_names[1] = "tile2";
    tile_names[2] = "tile3";

    tiles = [];

    for (i = 0; i < tile_names.size; i++)
    {
        tile = getent(tile_names[i], "targetname");

        if (isdefined(tile))
            tiles[tiles.size] = tile;
    }

    if (tiles.size == 0)
        return;

    thread tiles_controller(tiles);
}


tiles_controller(tiles)
{
    // ---- SETTINGS (all times in seconds) ----
    minwait    = 30;   // shortest wait before the next tile goes (180 = 3 minutes)
    maxwait    = 150;   // longest wait before the next tile goes (300 = 5 minutes)
    shaketimes = 8;    // how many shakes before it disappears (each is about 0.16 seconds)
    gonetime   = 8;     // how long the tile stays gone (0 = it never comes back)
    repeat     = true;  // true = once all tiles have gone, start again in a new random order
    // -----------------------------------------

    for (;;)
    {
        // a fresh random round: every tile goes once, in random order
        remaining = [];

        for (i = 0; i < tiles.size; i++)
            remaining[remaining.size] = tiles[i];

        while (remaining.size > 0)
        {
            wait(minwait + randomint(maxwait - minwait + 1));

            pick = randomint(remaining.size);
            tile = remaining[pick];

            // take the chosen tile out of the list
            left = [];

            for (j = 0; j < remaining.size; j++)
            {
                if (j != pick)
                    left[left.size] = remaining[j];
            }

            remaining = left;

            // shake, then disappear (the next tile only starts after this finishes)
            for (k = 0; k < shaketimes; k++)
            {
                tile movex(3, 0.08, 0, 0);
                tile waittill("movedone");

                tile movex(-3, 0.08, 0, 0);
                tile waittill("movedone");
            }

            tile notsolid();
            tile hide();

            if (gonetime > 0)
            {
                wait(gonetime);

                tile show();
                tile solid();
            }
        }

        if (!repeat || gonetime <= 0)
            return;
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
// each spikehurt script_origin sits at a spike tip, moves with the spikes
// and hurts any player standing at it
spikes_init()
{
    spikes = getentarray("spikes", "targetname");

    for (i = 0; i < spikes.size; i++)
    {
        spikes[i] thread spike_loop();
    }

    zones = getentarray("spikehurt", "targetname");

    if (zones.size == 0)
        return;

    for (i = 0; i < zones.size; i++)
    {
        zones[i] thread spike_loop();
    }

    thread spike_damage(zones);
}


spike_damage(zones)
{
    // ---- SETTINGS ----
    radius     = 28;     // how close to the tip counts as a hit, sideways (units)
    bodyheight = 60;     // how tall a player counts as (units above their feet)
    damage     = 60;     // damage per hit
    interval   = 0.25;   // seconds between hits while a player stays in the zone
    // ------------------

    r2 = radius * radius;

    for (;;)
    {
        wait(interval);

        players = getentarray("player", "classname");

        for (i = 0; i < players.size; i++)
        {
            p = players[i];

            if (!isdefined(p) || !isAlive(p))
                continue;

            for (j = 0; j < zones.size; j++)
            {
                z = zones[j];

                dx = p.origin[0] - z.origin[0];
                dy = p.origin[1] - z.origin[1];

                if ((dx * dx) + (dy * dy) > r2)
                    continue;

                // the tip must be between the player's feet and head
                if (z.origin[2] < p.origin[2] || z.origin[2] > p.origin[2] + bodyheight)
                    continue;

                p finishPlayerDamage(z, z, damage, 0, "MOD_TRIGGER_HURT", "none", z.origin, (0, 0, 0), "none", 0);
                break;
            }
        }
    }
}



spike_loop()
{
    // remember the exact top and bottom positions, so it can never drift
    top    = self.origin;
    bottom = (self.origin[0], self.origin[1], self.origin[2] - 65);

    for (;;)
    {
        self moveto(bottom, 2, 0, 0);
        wait(2);

        self moveto(top, 2, 0, 0);
        wait(2);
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

// TELEPORTS - all triggers share targetname "tpbot", each one's target
// is the targetname of its two destination script_origins
teleports_init()
{
    triggers = getentarray("tp", "targetname");

    for (i = 0; i < triggers.size; i++)
    {
        triggers[i] thread teleport_trigger();
    }
}


teleport_trigger()
{
    dests = getentarray(self.target, "targetname");

    if (!isdefined(dests) || dests.size == 0)
        return;

    for (;;)
    {
        self waittill("trigger", player);

        if (!isdefined(player))
            continue;

        if (!isAlive(player))
            continue;

        dest = teleport_pick(dests, player);

        player setOrigin(dest.origin);
        player setPlayerAngles(dest.angles);
    }
}


// picks a landing spot with nobody close to it, otherwise a random one
teleport_pick(dests, mover)
{
    players = getentarray("player", "classname");
    free = [];

    for (i = 0; i < dests.size; i++)
    {
        blocked = false;

        for (j = 0; j < players.size; j++)
        {
            p = players[j];

            if (p == mover || !isAlive(p))
                continue;

            if (distance(p.origin, dests[i].origin) < 40)
            {
                blocked = true;
                break;
            }
        }

        if (!blocked)
            free[free.size] = dests[i];
    }

    if (free.size > 0)
        return free[randomint(free.size)];

    return dests[randomint(dests.size)];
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