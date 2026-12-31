/*
	Author: 		Nicoman
	Function: 		NIC_GRP_fnc_VehParaDeployControl
	Version: 		1.0
	Edited Date: 	10.06.2022
	
	Description:
		Control and deploy vehicle parachute
	
	Parameters:
		_cargo:		Object - cargo being deployed from airborne vehilce, defaults to objNull
	
	Returns:
		None
*/

// NIC_GRP_fnc_VehParaDeployControl = {
params [["_cargo", objNull]];
if (isNull _cargo) exitWith {};
if !(local _cargo) exitWith {_this remoteExec ["NIC_GRP_fnc_VehParaDeployControl", _cargo]};
if (!alive _cargo) exitWith {};
if (_cargo getVariable ["NIC_GRP_deployControlRunning", false]) exitWith {};							// only one watcher per machine
_cargo setVariable ["NIC_GRP_deployControlRunning", true];
private _handedOver = false;
if (isTouchingGround _cargo && {abs (getPos _cargo #2) < 8}) then {_cargo setVariable ["NIC_GRP_restHeight", getPos _cargo #2, true]};	// v1.6: height shown while standing (some models: -4 m)

// Vehicle parachute is attached to vehicle, wait for vehicle free fall
private _hint = 0;
while {
	alive _cargo &&
	!(isNull (_cargo getVariable ["NIC_GRP_parachuteHolder", objNull])) &&
	(isTouchingGround _cargo ||
	vehicle _cargo != _cargo ||
	getPos _cargo #2 < 5 ||
	!(isNull attachedTo _cargo) ||
	velocity _cargo #2 > -10 ||
	!(isNull ropeAttachedTo _cargo) ||
	!(isNull isVehicleCargo _cargo))} 
do {
	if (!local _cargo) exitWith {_handedOver = true};												// cargo changed owner (slung, driven by another player): continue there
	if (!(isNull ropeAttachedTo _cargo) && _hint < 2) then {
		private _length = 35;
		{
			if ((ropeAttachedTo _cargo) isKindOf _x #0) exitWith {_length = _x #1};
		} forEach NIC_GRP_ropeLength;
		hint composeText [localize "STR_NIC_GRP_ATTENTION", lineBreak, format[localize "STR_NIC_GRP_ATTENTION2", _length]];
		_hint = _hint + 1;
	};
	sleep 1;
};
// diag_log formatText ["%1%2%3%4%5%6", time, "s (NIC_GRP_fnc_VehParaDeployControl)	 FALL DETECTED"];

_cargo setVariable ["NIC_GRP_deployControlRunning", nil];
if (_handedOver) exitWith {[_cargo] remoteExec ["NIC_GRP_fnc_VehParaDeployControl", _cargo]};
if (isNull (_cargo getVariable ["NIC_GRP_parachuteHolder", objNull])) exitWith {};									// exit, if no attached vehicle parachute found

_cargo spawn NIC_GRP_fnc_HandleFallDamage;																						// Iniciate damage control

private ["_velocity", "_v", "_t", "_fpsInfluence"];
private _deployHeight = 0;																										// height at which parachute will be opened (m)
if (NIC_GRP_cargoDeployOverride) then {	_deployHeight = NIC_GRP_vehicleParachuteDeployHeight};			// was NIC_GRP_cargoParachuteDeployHeight (never defined): parachute never opened with override on

// Control fall speed and height until vehicle is lower then deploy height
private _inflatingTime = 1;																										// time parachute needs to inflate (s)
private _massFactor = (getMass _cargo)^(1/6);																					// x^1/y = y root x
private _a = 18 - _massFactor;																									// acceleration (m/s^2)
private _v0 = 6;																												// velocity at end of parachute brake sequence (m/s)
// diag_log formatText ["%1%2%3%4%5%6%7%8%9", time, "s (NIC_GRP_fnc_VehParaDeployControl)  NIC_GRP_cargoSecurityFactor: ", NIC_GRP_cargoSecurityFactor, ", _a: ", _a, ", _mass: ", getMass _cargo, ", _massFactor: ", _massFactor];
while {alive _cargo && getPos _cargo #2 > _deployHeight} do {
	_velocity = velocity _cargo;
	if (_velocity #2 < -NIC_GRP_maxFallSpeed) then {
		_velocity set [2, -NIC_GRP_maxFallSpeed];
		_cargo setVelocity _velocity;
	};																															// falling vehicles accelerate to ridiculous speeds; cap that speed at about 470 km/h 
	if (!NIC_GRP_cargoDeployOverride) then {
		_v = abs(_velocity #2);
		_t = (_v0 - _v) / -_a;  																								// t = (v - v0) / a; time vehicle would need to reduce current fall speed to 10 m/s
		_fpsInfluence = (90 / diag_fps * 1.2) max 1;	
		if (isMultiplayer) then {_fpsInfluence = _fpsInfluence * 1.4};
		_deployHeight = (0.5 * _a * _t^2 + _v0 * _t + _v * _inflatingTime) * NIC_GRP_cargoSecurityFactor^_fpsInfluence;		// height = braking distance (0,5 · a · t^2 + _v0 * _t) + inflating distance (v · tInf)
	};
	// sleep 0.01;
	// if (isMultiplayer) then	{
	uiSleep 0.01;
	// } else {
		// sleep 0.01;
	// };
};
// diag_log formatText ["%1%2%3%4%5%6%7%8", "_v: ", _v, ", _t: ", _t];
// diag_log formatText ["%1%2%3%4%5%6%7%8", "fps: ", diag_fps, ", braking distance: ", 0.5 * _a * _t^2 + _v0 * _t, ", infating distance: ", _v * _inflatingTime, ", securityF: ", NIC_GRP_cargoSecurityFactor^_fpsInfluence];
// diag_log formatText ["%1%2%3%4%5%6%7", time, "s (NIC_GRP_fnc_VehParaDeployControl)  _deployHeight: ", _deployHeight]; 

if (!alive _cargo || getPos _cargo #2 < 10) exitWith {};																		// exit, if vehicle no longer alive or near ground
if !(_cargo call NIC_GRP_fnc_DetachVehicleParachute) exitWith {};																// detach vehicle parachute; exit, if parachute has been somehow removed from vehicle during fall

// Create parachute and attach vehicle to it
private _class = format [
	"%1_parachute_02_F", 
	toString [(toArray faction _cargo) #0]
];
if (!isClass (configFile >> "CfgVehicles" >> _class)) then {_class = "B_parachute_02_F"};				// e.g. civilian or mod factions
private _parachute = createVehicle [_class, [0, 0, 0], [], 0, "CAN_COLLIDE"];

_velocity = velocity _cargo;
_parachute setDir getDir _cargo;
_parachute setPos getPos _cargo;
_parachute setVelocity _velocity;
_cargo attachTo [_parachute, [0, 0, 1]];
private _height = getPos _cargo #2;
// diag_log formatText ["%1%2%3%4%5%6%7%8%9", time, "s (NIC_GRP_fnc_VehParaDeployControl)  parachute deploy initiated.  _velocity at deploy: ", _velocity, ", height at deploy: ", _height, " m, mass: ", getMass _cargo];

// v1.6: brake with the real time between two steps, and just as hard as the remaining height needs.
// Before, a fixed step of 0.05 s was assumed: with many scripts running the vehicle hit the ground with 15 - 23 m/s
private _rest = _cargo getVariable ["NIC_GRP_restHeight", 0];
private _fullyOpen = time + _inflatingTime;																						// parachute inflating phase
private _lastStep = time;
private _clear = 1000;																											// height of the wheels above ground, roofs or water
(boundingBoxReal _cargo) params ["_boxMin", "_boxMax"];
private _corners = [[0, 0]];
{_corners pushBack [(_x #0) * 0.8, (_x #1) * 0.8]} forEach [[_boxMin #0, _boxMin #1], [_boxMin #0, _boxMax #1], [_boxMax #0, _boxMin #1], [_boxMax #0, _boxMax #1]];
while {alive _cargo && {!isNull _parachute} && {attachedTo _cargo isEqualTo _parachute} && {_clear > 1.2}} do {
	private _step = (time - _lastStep) min 0.25;
	_lastStep = time;
	_clear = (getPos _cargo #2) - _rest;
	if (_clear < 30) then {																										// near the ground: look below all corners (slopes, roofs, rocks)
		private _bottom = (getPosASL _cargo #2) - _rest;
		{
			private _point = _cargo modelToWorldWorld [_x #0, _x #1, 0];
			private _hits = lineIntersectsSurfaces [[_point #0, _point #1, _bottom + 3], [_point #0, _point #1, _bottom - 30], _cargo, _parachute, true, 1, "GEOM", "NONE"];
			if !(_hits isEqualTo []) then {_clear = _clear min (_bottom - (_hits #0 #0 #2))};
		} forEach _corners;
	};
	private _fall = -(_velocity #2);
	if (time > _fullyOpen) then {
		private _brake = 0;
		if (_fall > _v0) then {_brake = (((_fall^2 - _v0^2) / (2 * ((_clear - 15) max 1))) max 8) min 40};
		_fall = (_fall - _brake * _step) max _v0;
		private _side = [_velocity #0, _velocity #1, 0];
		private _sideSpeed = vectorMagnitude _side;
		if (_sideSpeed > 2) then {_side = _side vectorMultiply (((_sideSpeed - 10 * _step) max 2) / _sideSpeed)};				// horizontal brake
		_velocity = [_side #0, _side #1, -_fall];
	};
	_parachute setVelocity _velocity;
	uiSleep 0.02;
};
_cargo allowDamage false;																										// v1.6: damage of the landing comes from fn_HandleFallDamage only
detach _cargo;																													// detach vehicle from parachute
_cargo setVelocity _velocity;
_cargo disableCollisionWith _parachute;
[_cargo] spawn {params ["_cargo"]; sleep 3; _cargo allowDamage true};
[_parachute] spawn {params ["_parachute"]; sleep 15; deleteVehicle _parachute};				// do not leave parachutes lying around

// Failsafe for not ending up with vehicles beneath terrain level
if (getPosATL _cargo #2 < (_rest min 0) - 0.5) then {
	private _pos = getpos _cargo; 
	_pos set [2, _rest max 0];
	_cargo setPos _pos;
};
// };
