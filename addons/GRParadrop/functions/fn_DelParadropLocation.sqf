/*
	Author: 		Nicoman
	Function: 		NIC_GRP_fnc_DelParadropLocation
	Version: 		1.0
	Edited Date: 	22.05.2022
	
	Description:
		Add mission event handler 'Map Single Click'. 
		When clicking on map near paradrop marker, delete the marker.
		Doing so removes event handler.
		
	Parameters:
		None
	
	Returns:
		None
*/

NIC_GRP_delMarkerEH = addMissionEventHandler ["MapSingleClick", {										// one handler only: click on the marker deletes it
	params ["", "_pos", "", ""];
	if (missionNamespace getVariable ["NIC_GRP_settingMarker", false]) exitWith {};
	if (getMarkerType "NIC_GRP_Objective" == "") exitWith {};
	if ((getMarkerPos "NIC_GRP_Objective") distance2D _pos < 100) then {
		deleteMarker "NIC_GRP_Objective";
		removeMissionEventHandler ["MapSingleClick", _thisEventHandler];
		NIC_GRP_delMarkerEH = nil;
	};
}];
