/*
	Author: 		Nicoman
	Function: 		NIC_GRP_fnc_ActionCheckDetach
	Version: 		1.0
	Edited Date: 	24.05.2022
	
	Description:
		Check, if 'Detach Vehicle Parachute' action is available 
	
	Parameters:
		_vehicle:	Object - vehicle to be checked, defauts to objNull
		_unit:		Object - unit having the vehicle as cursorObject, defauts to objNull
		
	Returns:
		Bool
*/

params [["_unit", objNull], ["_vehicle", objNull]];
if (isNull _vehicle || isNull _unit) exitWith {false};
if (!alive _vehicle) exitWith {false};
if (isNull (_vehicle getVariable ["NIC_GRP_parachuteHolder", objNull])) exitWith {false};					// parachute detached (maybe on another machine)
if (_vehicle distance _unit > NIC_GRP_attachDistance) exitWith {false};
if (_unit != vehicle _unit) exitWith {false};
true
