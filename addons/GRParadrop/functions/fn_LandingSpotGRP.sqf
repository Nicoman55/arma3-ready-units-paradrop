/*
	Author: 		Claude (for Nicoman)
	Function: 		NIC_GRP_fnc_LandingSpotGRP
	Version: 		1.5
	Edited Date: 	30.12.2026

	Description:
		Landing spot for one jumper with room around it: not closer than 15 m to the spot of anybody else.
		Has to be called unscheduled, so that two jumpers never choose at the same time.

	Parameters:
		_unit:		Object - jumper

	Returns:
		Array - position
*/

params [["_unit", objNull]];

private _taken = [];
{
	(_x getVariable ["NIC_GRP_landingSpot", []]) params [["_spot", []], ["_until", 0]];
	if (_x != _unit && {!(_spot isEqualTo [])} && {serverTime < _until}) then {_taken pushBack _spot};
} forEach allUnits;

private _radius = 30;
private _best = [];
private _bestRoom = -1;
for "_i" from 1 to 40 do {
	private _try = [_unit, _radius] call NIC_GRP_fnc_GetSafePositionGRP;
	private _room = 1000;
	{_room = _room min (_x distance2D _try)} forEach _taken;
	if (_room > _bestRoom) then {_best = _try; _bestRoom = _room};
	if (_room >= 15) exitWith {};
	if (_i % 4 == 0) then {_radius = _radius + 10};													// too crowded: larger circle
};
_unit setVariable ["NIC_GRP_landingSpot", [_best, serverTime + 180], true];
_unit setVariable ["NIC_GRP_jumpNumber", count _taken];
_best
