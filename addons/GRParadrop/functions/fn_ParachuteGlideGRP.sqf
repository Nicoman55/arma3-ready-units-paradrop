/*
	Author: 		Nicoman, v1.6 rewritten by Claude
	Function: 		NIC_GRP_fnc_ParachuteGlideGRP
	Version: 		1.6
	Edited Date: 	31.12.2026
	
	Description:
		Simulate steered flight of a parachute controlled by an AI pilot, like a real paraglider:
		- the parachute flies through the air with 5 - 10 m/s, and the wind carries it along
		- it glides to a point downwind of the landing spot (upwind, if the wind is stronger than the parachute)
		- too high: S-turns; turning costs height
		- between 70 and 40 m height it turns into the wind, below 40 m there are no more turns
		- just above the ground it flares
	
	Parameters:
		_pilot:			Object - pilot of parachute, defaults to objNull
		_destination:	Position array [x, y, z], defaults to []
	
	Returns:
		None
*/

params [["_pilot", objNull], ["_destination", []]];
if (isNull _pilot || {count _destination == 0}) exitWith {};
if !(local _pilot) exitWith {_this remoteExec ["NIC_GRP_fnc_ParachuteGlideGRP", _pilot]};		// remoteExec: this function sleeps

private _openTimeout = time + 5;
waitUntil {_pilot != vehicle _pilot || time > _openTimeout};
if (_pilot == vehicle _pilot) exitWith {};
private _parachute = vehicle _pilot;
_parachute allowDamage false;

private _minAirspeed	= 5;																	// brakes pulled (m/s)
private _maxAirspeed	= 10;																	// full speed (m/s)
private _finalAirspeed	= 7;																	// on the final leg (m/s)
private _sinkStraight	= 3;																	// sink rate without turns (m/s)
private _finalHeight	= 40;																	// no turns below (m)
private _turnHeight		= 70;																	// starts to turn into the wind (m)
private _turnRate		= 35;																	// fastest turn (degrees per second)

private _groundHeight	= (getTerrainHeightASL _destination) max 0;
private _heading		= getDir _parachute;
private _turn			= 0;																	// current turn rate (degrees per second)
private _calmHeading	= _parachute getDir _destination;										// no wind: land in flight direction
private _finalHeading	= -1;
private _velocity		= velocity _parachute;
private _lastStep		= time;

while {
	_pilot != vehicle _pilot &&
	{lifeState _pilot == "HEALTHY" || lifeState _pilot == "INJURED"}
} do {
	waitUntil {!isGamePaused};
	private _step = (time - _lastStep) min 0.1;
	_lastStep = time;
	private _position	= getPosWorld _parachute;
	private _agl		= getPos _parachute #2;
	private _height		= _agl min (((getPosASL _parachute) #2 - _groundHeight) max 0);			// above the ground or above the landing spot, whatever is less
	
	([_parachute, _pilot, 40] call NIC_GRP_fnc_KeepDistanceGRP) params ["_push", "_nearest"];
	_pilot allowDamage (_agl > 3 && {_nearest > 20});
	
	// Wind and landing direction
	private _wind		= [wind #0, wind #1, 0];
	private _windSpeed	= vectorMagnitude _wind;
	private _upwind		= if (_windSpeed > 0.7) then {(_wind #0) atan2 (_wind #1) + 180} else {_calmHeading};
	if (_finalHeading >= 0) then {_upwind = _finalHeading};
	private _finalDir	= [sin _upwind, cos _upwind, 0];
	private _toSpot		= [(_destination #0) - (_position #0), (_destination #1) - (_position #1), 0];
	
	private _wantedHeading	= _upwind;
	private _wantedAirspeed	= _finalAirspeed;
	if (_height > _finalHeight && _finalHeading < 0) then {
		// Way to the start of the final leg: from there wind and final airspeed carry him to the landing spot
		private _finalTime	= _finalHeight / _sinkStraight;
		private _toFinal	= _toSpot vectorDiff ((_wind vectorAdd (_finalDir vectorMultiply _finalAirspeed)) vectorMultiply _finalTime);
		private _timeLeft	= ((_height - _finalHeight) / (_sinkStraight + 0.3)) max 1.5;
		private _air		= (_toFinal vectorMultiply (1 / _timeLeft)) vectorDiff _wind;			// needed velocity through the air
		private _airspeed	= vectorMagnitude _air;
		_wantedHeading		= if (_airspeed > 0.1) then {(_air #0) atan2 (_air #1)} else {_upwind};
		_wantedAirspeed		= (_airspeed max _minAirspeed) min _maxAirspeed;
		if (_airspeed < _minAirspeed && _height > _turnHeight) then {								// too high: S-turns, everybody to the same side
			private _side	= [-1, 1] select (floor (serverTime / 8) % 2 == 0);
			_wantedHeading	= _wantedHeading + _side * acos (_airspeed / _minAirspeed);
		};
		if (_height < _turnHeight) then {															// turn into the wind, step by step
			private _room	= 10 + 170 * (_height - _finalHeight) / (_turnHeight - _finalHeight);
			private _off	= ((_wantedHeading - _upwind + 540) % 360) - 180;
			_wantedHeading	= _upwind + ((_off max -_room) min _room);
		};
	} else {
		// Final leg: straight into the wind, only the speed is adjusted
		if (_finalHeading < 0) then {_finalHeading = _upwind};
		private _needed		= (_toSpot vectorDotProduct _finalDir) / ((_height / _sinkStraight) max 1.5);
		_wantedAirspeed		= ((_needed - (_wind vectorDotProduct _finalDir)) max _minAirspeed) min _maxAirspeed;
	};
	
	// Turn, bank and sink
	private _off	= ((_wantedHeading - _heading + 540) % 360) - 180;
	private _rate	= ((_off * 1.2) max -_turnRate) min _turnRate;
	_turn			= _turn + (((_rate - _turn) max (-60 * _step)) min (60 * _step));
	_heading		= (_heading + _turn * _step + 360) % 360;
	private _sink	= _sinkStraight + 1.5 * abs _turn / _turnRate;
	if (_agl < 6) then {_sink = 1.5; _wantedAirspeed = _wantedAirspeed min 5};						// flare
	
	// Velocity over ground = velocity through the air + wind; others in the way: sidestep
	private _wanted = ([sin _heading, cos _heading, 0] vectorMultiply _wantedAirspeed) vectorAdd _wind vectorAdd ([_push #0, _push #1, 0] vectorMultiply 6);
	_wanted set [2, -_sink + (_push #2)];
	private _change = _wanted vectorDiff _velocity;
	private _most	= 6 * _step;
	if (vectorMagnitude _change > _most) then {_change = (vectorNormalized _change) vectorMultiply _most};
	_velocity = _velocity vectorAdd _change;
	
	private _bank	= 30 * _turn / _turnRate;
	_parachute setVectorDirAndUp [
		[sin _heading, cos _heading, 0],
		[(sin _bank) * (cos _heading), -(sin _bank) * (sin _heading), cos _bank]
	];
	_parachute setVelocity _velocity;
	sleep 0.01;
};
