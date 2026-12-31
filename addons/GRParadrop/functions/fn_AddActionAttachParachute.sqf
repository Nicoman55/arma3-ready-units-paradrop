/*
	Author: 		Nicoman
	Function: 		NIC_GRP_fnc_AddActionAttachParachute
	Version: 		1.0
	Edited Date: 	26.05.2022
	
	Description:
		Add 'Attach Vehicle Parachute' action to a unit
	
	Parameters:
		_unit:		Object - unit to which action will be added, defauts to objNull
	
	Returns:
		None
*/

params [["_unit", objNull]];
if (isNull _unit) exitWith {};
if (!isPlayer _unit) exitWith {};
if !(local _unit) exitWith {_this remoteExec ["NIC_GRP_fnc_AddActionAttachParachute", _unit]};
if !(isNil {_unit getVariable "NIC_AddActionAttachParachute"}) exitWith {};
private _actionID = _unit addAction [																		// Add 'Attach Vehicle Parachute' action to unit
	localize "STR_NIC_GRP_ATTACH_VEH_PARA",																	// Title
	{_this call NIC_GRP_fnc_AttachVehicleParachute},														// Script
	nil,																									// Arguments
	0,																										// Priority
	false,																									// showWindow
	true,																									// hideOnUse
	"",																										// Shortcut
	"[_this] call NIC_GRP_fnc_ActionCheckAttach"															// Condition (also checks the vehicle parachute backpack)
];
_unit setVariable ["NIC_AddActionAttachParachute", _actionID];
