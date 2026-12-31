/*
	Author: 		Nicoman (multiplayer fixes 12/2026)
	Function: 		NIC_GRP_fnc_GetReadyParadrop
	Version: 		1.2
	Edited Date: 	10.12.2026
	
	Description:
		Advice crew of a vehicle to get ready for paradropping. Runs on the machine of the pilot / copilot
		who used the action. For every authorized unit one parachute is taken out of the vehicle inventory
		(global cargo commands, so this works from any machine), then the unit itself is prepared on the
		machine where it is local (NIC_GRP_fnc_PrepareUnitGRP).
		'Backpack On Chest - Redux' is optional: without it the backpack is stored and returned after landing.
	
	Parameters:
		_vehicle:	Object - vehicle unit is in, defauts to objNull
		_unit:		Object - unit giving order to get ready for paradropping, defauts to objNull
		
	Returns:
		None
*/
params [["_vehicle", objNull], ["_unit", objNull]];
if (isNull _vehicle || isNull _unit) exitWith {false};
if (!alive _vehicle || !alive _unit) exitWith {false};
private _units = [];
if (isPlayer _unit) then {_units = groupSelectedUnits player};
if (count _units == 0) then {_units = crew _vehicle};
private _count = 0;
{
	if ([_x, _vehicle] call NIC_GRP_fnc_IsUnitAuthorized) then {
		private _hasParachute = backpack _x == "B_Parachute";
		if (!_hasParachute && {!([_vehicle, "B_Parachute"] call NIC_GRP_fnc_RemoveAbackpack)}) exitWith {};	// no parachute left: unit is NOT marked ready
		[_x, _vehicle, !_hasParachute] remoteExecCall ["NIC_GRP_fnc_PrepareUnitGRP", _x];
		_x setVariable ["NIC_grpEventGetOut", true, true];											// mark unit as ready right away (public), so it is not prepared twice
		_count = _count + 1;
	};
} forEach _units; 
if (_count > 0) then {[_vehicle] spawn NIC_GRP_fnc_AddActionSetMarker};		// if any units are ready for paradropping, add 'Set Paradrop Location' action to vehicle
