/*
	Author: 		Nicoman (split out of GetReadyParadrop 12/2026)
	Function: 		NIC_GRP_fnc_PrepareUnitGRP
	Version: 		1.0
	Edited Date: 	10.12.2026
	
	Description:
		Prepares one unit for paradropping. Runs where the unit is local.
		Moves the backpack to the chest ('Backpack On Chest - Redux') or, without that mod, stores it,
		fits a parachute, and starts the HALO routine as soon as the unit leaves the vehicle.
	
	Parameters:
		_unit:			Object - unit to prepare
		_vehicle:		Object - vehicle the unit is in
		_giveParachute:	Bool - true: parachute was taken from the vehicle, fit it
	
	Returns:
		None
*/
params [["_unit", objNull], ["_vehicle", objNull], ["_giveParachute", true]];
if (isNull _unit || {!alive _unit}) exitWith {};
if !(local _unit) exitWith {_this remoteExecCall ["NIC_GRP_fnc_PrepareUnitGRP", _unit]};
if (_giveParachute) then {
	if (backpack _unit != "") then {
		if (!isNil "bocr_main_fnc_actionOnChest") then {
			[_unit] call bocr_main_fnc_actionOnChest;											// 'Backpack on Chest - Redux' loaded
			_unit setVariable ["NIC_hasBackpackOnChest", true];
		} else {
			// without BOCR: remember backpack + content, it is given back after landing
			_unit setVariable ["NIC_storedBackpack", [backpack _unit, backpackItems _unit]];
			removeBackpack _unit;
		};
	};
	_unit addBackpack "B_Parachute";
};
_unit setVariable ["NIC_GRP_paraVehicle", _vehicle];									// event handler code cannot see local variables: keep the vehicle on the unit
private _index = _unit addEventHandler ["GetOutMan", {
	params ["_unit"];
	_unit removeEventHandler ["GetOutMan", _thisEventHandler];
	_unit setVariable ["NIC_grpEventGetOut", nil, true];
	[_unit, _unit getVariable ["NIC_GRP_paraVehicle", objNull]] spawn NIC_GRP_fnc_HaloGRP;
}];
_unit setVariable ["NIC_grpEventGetOut", _index, true];
