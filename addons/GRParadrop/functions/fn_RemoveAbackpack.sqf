/*
	Author: 		Nicoman (multiplayer fix 12/2026)
	Function: 		NIC_GRP_fnc_RemoveAbackpack
	Version: 		1.1
	Edited Date: 	10.12.2026
	
	Description:
		Remove one parachute from vehicles inventory. Uses the global cargo commands, so it works on any machine.
	
	Parameters:
		_vehicle:			Object - air vehicle, defaults to objNull
		_parachuteType:		Config type - parachute type, defaults to ""
	
	Returns:
		Bool - true, if a parachute was taken
*/
params [["_vehicle", objNull], ["_parachuteType", ""]];
if (isNull _vehicle || _parachuteType == "") exitWith {false};
(getBackpackCargo _vehicle) params [["_types", []], ["_counts", []]];
private _idx = _types find _parachuteType;
if (_idx < 0 || {(_counts select _idx) < 1}) exitWith {false};
_counts set [_idx, (_counts select _idx) - 1];
clearBackpackCargoGlobal _vehicle;
{
	if ((_counts select _forEachIndex) > 0) then {_vehicle addBackpackCargoGlobal [_x, _counts select _forEachIndex]};
} forEach _types;
true
