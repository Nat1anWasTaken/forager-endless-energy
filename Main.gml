// Endless Energy
// Gives rods (the Thunder Rod and the rest) infinite energy, with no cooldown when it runs out.
//
// Firing a rod uses up its charge (rodCharge, up to maxRodCharge on objPlayer, shown as the
// small bar beside the player). When the charge runs out, the rod goes on a cooldown
// (rodCooldown) before it can fire again. This mod keeps rodCharge at maxRodCharge and
// clears rodCooldown on every player in OnStepEnd, after the player's own step.
//
// Both can be arrays with one slot per rod. Rebuilding whole arrays every frame lagged the
// game (the mod runtime is interpreted), so the mod scans the full arrays only every
// eeScanEvery steps to find the slots that drain, and each step fixes just those slots.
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
global.eeScanEvery = 30; // steps between full scans of the rod arrays (~0.5 s)
global.eeHotCharge = [];  // rodCharge slots seen draining
global.eeHotCd     = [];  // rodCooldown slots seen counting
global.eeLastDbg = "";

CommandCreate("eetoggle", false, ScriptWrap(EeCmdToggle));
CommandCreate("eedebug", false, ScriptWrap(EeCmdDebug));
CommandCreate("eestatus", false, ScriptWrap(EeCmdStatus));

Trace("[Endless Energy] loaded");
EePrintStatus();

#define OnStepEnd
global.eeSteps += 1;
if (global.eeDebug) EeDebugTrace("end");
EeRefill();

#define EeRefill
if (!global.eeEnabled) exit;
var _full = (global.eeSteps mod global.eeScanEvery) == 0;
var _n = instance_number(objPlayer);
var _i, _p, _c, _max, _cd, _j, _k, _t, _changed, _list;
for (_i = 0; _i < _n; _i++) {
	_p = instance_find(objPlayer, _i);
	_max = variable_instance_get(_p, "maxRodCharge", undefined);
	_c = variable_instance_get(_p, "rodCharge", undefined);
	_cd = variable_instance_get(_p, "rodCooldown", undefined);

	// ---- charge: raise to max ----
	if (!is_undefined(_max) && !is_undefined(_c)) {
		if (is_array(_c)) {
			_changed = false;
			if (_full) {
				for (_j = 0; _j < array_length(_c); _j++) {
					_t = EeTop(_max, _j);
					if (is_real(_t) && is_real(_c[_j])) {
						if (_c[_j] < _t) {
							_c[@ _j] = _t;
							_changed = true;
							global.eeRefills += 1;
							global.eeHotCharge = EeHotAdd(global.eeHotCharge, _j);
						}
					}
				}
			} else {
				_list = global.eeHotCharge;
				for (_k = 0; _k < array_length(_list); _k++) {
					_j = _list[_k];
					if (_j < array_length(_c)) {
						_t = EeTop(_max, _j);
						if (is_real(_t) && is_real(_c[_j])) {
							if (_c[_j] < _t) {
								_c[@ _j] = _t;
								_changed = true;
								global.eeRefills += 1;
							}
						}
					}
				}
			}
			if (_changed) variable_instance_set(_p, "rodCharge", _c);
		} else if (is_real(_c) && is_real(_max)) {
			if (_c < _max) {
				variable_instance_set(_p, "rodCharge", _max);
				global.eeRefills += 1;
			}
		}
	}

	// ---- cooldown: clear ----
	if (!is_undefined(_cd)) {
		if (is_array(_cd)) {
			_changed = false;
			if (_full) {
				for (_j = 0; _j < array_length(_cd); _j++) {
					if (is_real(_cd[_j])) {
						if (_cd[_j] > 0) {
							_cd[@ _j] = 0;
							_changed = true;
							global.eeCdClear += 1;
							global.eeHotCd = EeHotAdd(global.eeHotCd, _j);
						}
					}
				}
			} else {
				_list = global.eeHotCd;
				for (_k = 0; _k < array_length(_list); _k++) {
					_j = _list[_k];
					if (_j < array_length(_cd)) {
						if (is_real(_cd[_j])) {
							if (_cd[_j] > 0) {
								_cd[@ _j] = 0;
								_changed = true;
								global.eeCdClear += 1;
							}
						}
					}
				}
			}
			if (_changed) variable_instance_set(_p, "rodCooldown", _cd);
		} else if (is_real(_cd)) {
			if (_cd > 0) {
				variable_instance_set(_p, "rodCooldown", 0);
				global.eeCdClear += 1;
			}
		}
	}
}

#define EeTop(top, j)
// The max for slot j: top itself, or top[j] when the max is per rod too.
if (is_array(top)) {
	if (j < array_length(top)) return top[j];
	return undefined;
}
return top;

#define EeHotAdd(list, j)
// Returns a new array: list plus slot j (no duplicates). The mod runtime won't grow an
// array passed in as an argument, so copy into a fresh local array.
var _k;
var _n = array_length(list);
for (_k = 0; _k < _n; _k++) {
	if (list[_k] == j) return list;
}
var _out = [];
for (_k = 0; _k < _n; _k++) {
	_out[_k] = list[_k];
}
_out[_n] = j;
return _out;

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
	+ ", cooldowns cleared " + string(global.eeCdClear)
	+ ", hot slots " + string(global.eeHotCharge) + " / " + string(global.eeHotCd);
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
