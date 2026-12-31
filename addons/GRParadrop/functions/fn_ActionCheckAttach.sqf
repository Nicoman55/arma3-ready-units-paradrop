/*
	Author: 		Nicoman
	Function: 		NIC_GRP_fnc_ActionCheckAttach
	Version: 		1.0
	Edited Date: 	04.06.2022
	
	Description:
		Check, if 'Attach Vehicle Parachute' action is available 
	
	Parameters:
		_unit:		Object - unit trying to attach vehicle parachute, defauts to objNull
	
	Returns:
		Bool
*/

params [["_unit", objNull]];
if (isNull _unit) exitWith {false};
if (!alive _unit) exitWith {false};
if (backpack _unit != "NIC_Bergen_dgtl_Para") exitWith {false};											// action only while wearing the vehicle parachute
if (vehicle _unit != _unit) exitWith {false};
private _vehicle = cursorObject;
if (isNull _vehicle || {!alive _vehicle} || {_unit distance _vehicle > NIC_GRP_attachDistance}) exitWith {false};
if !(isNull (_vehicle getVariable ["NIC_GRP_parachuteHolder", objNull])) exitWith {false};								// Exit, if another parachute is already attached
(NIC_GRP_vehicleParachuteClasses findIf {_vehicle isKindOf _x}) >= 0
