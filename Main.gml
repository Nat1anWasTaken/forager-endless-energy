// Endless Energy
// Gives rods (the Thunder Rod and the rest) infinite energy, with no cooldown when it runs out.
//
// Firing a rod uses up its charge (rodCharge, up to maxRodCharge on objPlayer, shown as the
// small bar beside the player). When the charge runs out, the rod goes on a cooldown
// (rodCooldown) before it can fire again. This mod keeps rodCharge at maxRodCharge and
// clears rodCooldown on every player in OnStepBegin, OnStep and OnStepEnd.
//
// The bar beside the player stays: the game draws it directly (it has no sprite), and the
// mod runtime gives no way to stop that.
//
// In-game commands (press t to open the console):
//   /eetoggle  turn the mod on or off
//   /eedebug   print rodCharge / maxRodCharge / rodCooldown whenever they change
//   /eestatus  print settings, steps run, refills, and the current rod values

#define Main
// ---- Defaults: values reset to these on recompile / game restart ----
global.eeEnabled = true;
global.eeDebug   = false;

global.eeSteps   = 0; // steps the mod has run, to confirm the events fire
global.eeRefills = 0; // times charge was found below max and refilled
global.eeCdClear = 0; // times a cooldown was found and cleared
global.eeChanged = 0; // scratch counter for EeRaise / EeLower
global.eeLastDbg = "";

CommandCreate("eetoggle", false, ScriptWrap(EeCmdToggle));
CommandCreate("eedebug", false, ScriptWrap(EeCmdDebug));
CommandCreate("eestatus", false, ScriptWrap(EeCmdStatus));

Trace("[Endless Energy] loaded");
EePrintStatus();

#define OnStepBegin
global.eeSteps += 1;
if (global.eeDebug) EeDebugTrace("begin");
EeRefill();

#define OnStep
EeRefill();

#define OnStepEnd
if (global.eeDebug) EeDebugTrace("end");
EeRefill();

#define EeRefill
if (!global.eeEnabled) exit;
var _n = instance_number(objPlayer);
var _i, _p, _c, _max, _cd;
for (_i = 0; _i < _n; _i++) {
	_p = instance_find(objPlayer, _i);
	// These can be plain numbers or arrays (one slot per rod), so both go through EeRaise.
	_max = variable_instance_get(_p, "maxRodCharge", undefined);
	_c = variable_instance_get(_p, "rodCharge", undefined);
	if (!is_undefined(_max) && !is_undefined(_c)) {
		global.eeChanged = 0;
		_c = EeRaise(_c, _max);
		if (global.eeChanged > 0) {
			variable_instance_set(_p, "rodCharge", _c);
			global.eeRefills += global.eeChanged;
		}
	}
	_cd = variable_instance_get(_p, "rodCooldown", undefined);
	if (!is_undefined(_cd)) {
		global.eeChanged = 0;
		_cd = EeLower(_cd);
		if (global.eeChanged > 0) {
			variable_instance_set(_p, "rodCooldown", _cd);
			global.eeCdClear += global.eeChanged;
		}
	}
}

#define EeRaise(val, top)
// Returns val with every number below its matching top raised to top.
// val and top may each be a number or an array; counts changes in global.eeChanged.
if (is_array(val)) {
	var _out = [];
	var _j, _t;
	for (_j = 0; _j < array_length(val); _j++) {
		_t = top;
		if (is_array(top)) {
			if (_j < array_length(top)) _t = top[_j];
			else _t = val[_j];
		}
		_out[_j] = EeRaise(val[_j], _t);
	}
	return _out;
}
if (is_array(top)) return val; // a single charge against a per-rod max: leave it
if (is_real(val) && is_real(top)) {
	if (val < top) {
		global.eeChanged += 1;
		return top;
	}
}
return val;

#define EeLower(val)
// Returns val with every positive number set to 0 (number or array).
if (is_array(val)) {
	var _out = [];
	var _j;
	for (_j = 0; _j < array_length(val); _j++) {
		_out[_j] = EeLower(val[_j]);
	}
	return _out;
}
if (is_real(val)) {
	if (val > 0) {
		global.eeChanged += 1;
		return 0;
	}
}
return val;

#define EeRodText(p)
return "rodCharge " + string(variable_instance_get(p, "rodCharge", "n/a"))
	+ " / " + string(variable_instance_get(p, "maxRodCharge", "n/a"))
	+ ", rodCooldown " + string(variable_instance_get(p, "rodCooldown", "n/a"))
	+ ", shootingThunder " + string(variable_instance_get(p, "shootingThunder", "n/a"));

#define EeDebugTrace(tag)
// Prints the rod values (before the mod touches them) whenever they change.
var _n = instance_number(objPlayer);
var _i, _s;
for (_i = 0; _i < _n; _i++) {
	_s = EeRodText(instance_find(objPlayer, _i));
	if (_s != global.eeLastDbg) {
		global.eeLastDbg = _s;
		Trace("[Endless Energy] " + tag + ": " + _s);
	}
}

#define EePrintStatus
var _state = "on";
if (!global.eeEnabled) _state = "off";
var _dbg = "off";
if (global.eeDebug) _dbg = "on";
var _s = "[Endless Energy] " + _state + ", debug " + _dbg
	+ " | steps " + string(global.eeSteps) + ", charge refills " + string(global.eeRefills)
	+ ", cooldowns cleared " + string(global.eeCdClear);
var _n = instance_number(objPlayer);
var _i;
for (_i = 0; _i < _n; _i++) {
	_s += " | " + EeRodText(instance_find(objPlayer, _i));
}
Trace(_s);

#define EeCmdToggle(args)
global.eeEnabled = !global.eeEnabled;
EePrintStatus();

#define EeCmdDebug(args)
global.eeDebug = !global.eeDebug;
global.eeLastDbg = "";
EePrintStatus();

#define EeCmdStatus(args)
EePrintStatus();
