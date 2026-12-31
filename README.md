# NIC Ready Units Paradrop

Arma 3 mod: drop soldiers and vehicles by parachute. Version 1.6.

This repo continues [nicoman35/Paradrop-operations](https://github.com/nicoman35/Paradrop-operations), my old account, which I can no longer use.

## You need

- [CBA_A3](https://steamcommunity.com/sharedfiles/filedetails/?id=450814997)
- Optional: [Backpack On Chest - Redux](https://steamcommunity.com/sharedfiles/filedetails/?id=2372036642). Without it, units store their backpack and get it back after landing.

## Soldiers

1. Load parachutes into the aircraft, or let your men wear them.
2. As pilot or copilot: "Everyone Get Ready For Paradropping". Select some of your men first, if only they should jump.
3. "Set Paradrop Location": click on the map. The marker stays for the next jump.
4. Fly there and let them get out.

AI jumpers fly like real paragliders. The wind carries them, they glide to a point downwind of their landing spot, turn into the wind between 70 and 40 m, and make no turns below 40 m. Every jumper has his own landing spot and keeps away from the others.

Drop them upwind of the marker. Dropped on the wrong side in strong wind, they will not reach it.

Players steer their own parachute.

## Vehicles

1. Wear the backpack "Vehicle Parachute".
2. Stand next to a vehicle or crate and look at it: "Attach Vehicle Parachute". Possible from 250 kg to 80 t (addon options).
3. Lift it with ropes and release it from 150 m or higher. The parachute opens by itself.

The crew can stay inside. Vehicles touch down with about 6 m/s. Avoid towns: vehicles can land on roofs and roll over.

Aircraft with a vehicle bay (Blackfish) open their own parachute.

## Build

The source is unpacked. Pack `addons/GRParadrop` as a PBO with the prefix `GRParadrop`. Server and all players need the mod.

Changes are listed in [CHANGES.md](CHANGES.md).

## Licence

[GPL-3.0](LICENSE.txt)
