# Ready Units Paradrop v1.2

* Source: `Paradrop\git` (identical to the v1.1 PBO).
* requiredAddons: `cba_main`, `cba_xeh` added - the mod uses CBA, but had NO dependency declared (`requiredAddons[] = {}`).
* 'Backpack on Chest - Redux' is now **optional**. Before, `fn_GRPInit` switched the whole mod off without it.
  Without BOCR a unit stores its backpack (class + content) and gets it back after landing.
  BOCR cannot be in `requiredAddons` at the same time: Arma refuses to start a mod whose required addon is missing.

## Bugs fixed
* Parachute check: `["B_Parachute"] in getBackpackCargo` was only true if parachutes were the ONLY backpack type
  in the aircraft -> with any other backpack in cargo nobody got ready. Now checks type and count.
* All 21 "hand over to the owner" lines passed the function itself instead of its name to `remoteExec(Call)`
  -> failed in multiplayer. Now:
  - read-only checks (action conditions, authorisation, copilot, safe position) run where they are called
    (a hand-over could not return a value anyway);
  - actions are added / removed on the players' machines (actions are local);
  - work functions are handed over by name; functions that sleep use `remoteExec`.
* Every unit is now prepared on the machine where it is local (new `NIC_GRP_fnc_PrepareUnitGRP`); parachutes are
  taken from the aircraft with the global cargo commands, so several machines see the same stock.
* `GetOutMan` event: `_vehicle` was undefined inside the event code -> the "stay in free fall until 20 m away
  from the aircraft" check never worked. The vehicle is now stored on the unit.
* Vehicle parachute: holder variable is public now (the fall watcher runs on the cargo owner), the fall watcher
  is started on the cargo owner, the detached parachute pack is given back with `addBackpackGlobal`.
* `if (_unit getVariable "NIC_hasBackpackOnChest")` without default.

## Known limit
* The vehicle-parachute fall watcher runs on the machine that owns the cargo when the parachute is attached.
  If ownership changes during flight (e.g. another player slings it), the brake commands may not apply.
  In single player and for the host this does not matter. Nothing of this is tested in game yet.

* stringtable.xml: <English> entries added (copy of <Original>). Arma 2.22 logged 'Unsupported language English in stringtable' for every start.
## v1.3 (15.12.2026) - second review

* Vehicle parachute with "override deploy height" ON never opened: the code read `NIC_GRP_cargoParachuteDeployHeight`, which does not exist (setting is `NIC_GRP_vehicleParachuteDeployHeight`).
* Known limit solved: the vehicle fall watcher hands itself over to the new owner when the cargo changes owner (slung, driven by another player). Only one watcher per machine.
* Vehicles carried inside another vehicle (vehicle-in-vehicle) no longer open their parachute inside the aircraft when it dives.
* Parachute class for civilian / mod factions is checked in the config (before: RPT error, then fallback). Used vehicle parachutes are deleted 15 s after landing.
* 'Detach Vehicle Parachute' disappears once the parachute is gone, also when the vehicle belongs to another machine (before: the action stayed for the player).
* 'Attach Vehicle Parachute' only shows while wearing the vehicle parachute backpack (before: after dropping it, the action stayed and created a parachute from nothing, removing the current backpack). Conditions are checked again on click (cursor may have moved). Added for the local player at start, after respawn and after closing the vanilla or ACE arsenal.
* Get ready: when the aircraft ran out of parachutes, the unit was still marked ready and could never be readied again.
* Get ready condition: `deleteAt -1` when the pilot is a player.
* Paradrop location marker is global now: AI owned by other players land at the marker too. One delete-on-click handler only (before: one more per use, and a new marker could be deleted right after setting it).
* Glide: landing damage protection condition `count _nearObjects < 0` was never true. Free fall / glide waits have time limits; unit damage protection is always restored after at most 120 s.
* After landing: waited forever for `moveToCompleted` (only for moveTo, never true after doMove) and `doStop` left AI standing; now waits for unitReady (max 120 s) and the unit returns to formation.
* Restored backpack (without BOCR) is emptied before refilling: pre-filled backpacks got duplicate items.
* Fall damage: shadowed variable (final height never changed) and a debug log line on every vehicle contact removed.
* No helper arrow object created/deleted for the safe landing position. No division by zero above the landing point.
* Version 1.3.

## v1.4 (2026-12-30)
* 'How To' in the CBA settings: one entry for soldiers (with 'Set Paradrop Location'), one for vehicles. Hold the mouse over the name to read it.

## v1.5 (2026-12-30) - jumpers no longer bump into each other
* Every jumper gets his own landing spot, at least 15 m from the others; the circle grows with the number of jumpers (NIC_GRP_fnc_LandingSpotGRP).
* Free fall and glide: jumpers give way to others within 30 - 40 m (NIC_GRP_fnc_KeepDistanceGRP). Parachutes open at slightly different heights.
* Protected against collisions also when leaving the aircraft, in free fall close to others, while the parachute opens and until nobody comes down on them any more. Shots still hurt when nobody is close.
* Glide: the men now fly fast enough to reach their spot (up to 14 m/s). Before they drifted with about 3 m/s and came down far away from the marker.
* Fix: height for braking before the landing was measured from sea level, so on high ground they did not slow down.

## v1.6 (2026-12-31) - real wind, vehicles land softly
* AI jumpers fly like paragliders: 5 - 10 m/s through the air, the wind carries them along. They glide to a point downwind of their spot (upwind of it if the wind is stronger than the parachute), turn into the wind between 70 and 40 m and make no turns below 40 m. Too high: S-turns. Turning costs height. Flare just above the ground.
* The parachute opens early only if the jumper would not reach his spot from further below; the wind is part of that calculation.
* Vehicle parachute: vehicles hit the ground with 15 - 30 m/s instead of 10 m/s (30 - 70 % damage, boats destroyed), because the brake assumed a fixed time step of 0.05 s. It now uses the real time and the remaining height: touchdown with 6 m/s, no damage.
* The ground is checked below all corners of the vehicle: on slopes and roofs a corner was already inside the ground when the parachute let go, and the vehicle was thrown away.
* Models with an unusual zero height (Mammoth: -4 m) are measured while they stand on the ground.
* If somebody took the attached parachute away through the inventory, no new one could be attached.
* Fall damage control never ended for boats that landed on water.
