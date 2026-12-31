/*
	Author: 		Nicoman
	Function: 		NIC_GRP_fnc_SetParadropLocation
	Version: 		1.0
	Edited Date: 	22.05.2022
	
	Description:
		Add mission event handler 'Map Single Click'. Opens map. 
		When clicking on map set paradrop marker. Multiple clicking
		will update marker's position.
		Closing map removes event handler.
	
	Parameters:
		None
	
	Returns:
		None
*/

NIC_GRP_settingMarker = true;																	// the delete-on-click handler waits while the location is set
private _setParadropLocation = addMissionEventHandler ["MapSingleClick", {
	params ["", "_pos", "", ""];
	deleteMarker "NIC_GRP_Objective";
	createMarker ["NIC_GRP_Objective", _pos];																// global: jumpers are prepared on their owners' machines
	"NIC_GRP_Objective" setMarkerType "hd_objective";
	"NIC_GRP_Objective" setMarkerText "PARADROP";
}];
openMap [true, false];
sleep 0.5;
waitUntil {sleep 0.5; !visibleMap};
removeMissionEventHandler ["MapSingleClick", _setParadropLocation];
NIC_GRP_settingMarker = false;

if (isNil "NIC_GRP_delMarkerEH") then {[] call NIC_GRP_fnc_DelParadropLocation};
