/*
	Author: 		Claude (for Nicoman)
	Function: 		NIC_GRP_fnc_KeepDistanceGRP
	Version: 		1.5
	Edited Date: 	30.12.2026

	Description:
		Looks for other jumpers in the air close to this one and tells in which direction to give way.

	Parameters:
		_object:	Object - jumper in free fall or his parachute
		_pilot:		Object - the jumper himself
		_radius:	Number - distance in which others count (m)

	Returns:
		Array - [direction to give way [x, y, z], each -1 ... 1; distance to the nearest one (1000 = nobody)]
*/

params [["_object", objNull], ["_pilot", objNull], ["_radius", 35]];

private _push = [0, 0, 0];
private _nearest = 1000;
private _position = getPosWorld _object;
private _low = getPos _object #2 < 20;														// close to the ground: do not land on somebody
{
	if (_x != _object && {_x != _pilot} && {getPos _x #2 > 2 || {_low && {_x distance2D _object < 12}}}) then {
		private _diff = _position vectorDiff (getPosWorld _x);
		private _distance = vectorMagnitude _diff;
		if (_distance < _radius) then {
			_nearest = _nearest min _distance;
			private _side = [_diff #0, _diff #1, 0];
			if (vectorMagnitude _side < 0.5) then {												// exactly above each other: every jumper has his own way out
				private _dodge = _pilot getVariable ["NIC_GRP_dodge", -1];
				if (_dodge < 0) then {_dodge = random 360; _pilot setVariable ["NIC_GRP_dodge", _dodge]};
				_side = [sin _dodge, cos _dodge, 0];
			};
			private _weight = 1 - _distance / _radius;
			_push = _push vectorAdd ((vectorNormalized _side) vectorMultiply _weight);
			_push = _push vectorAdd [0, 0, ([-0.5, 0] select (_diff #2 > 0)) * _weight];		// the lower one sinks a little faster
		};
	};
} forEach ((_object nearObjects ["ParachuteBase", _radius]) + (_object nearEntities ["CAManBase", _radius]));

[_push apply {(_x max -1) min 1}, _nearest]
