// Endless Energy
// Gives the player infinite energy.
//
// Every action in Forager (swinging, rods, crafting by hand) drains the player's energy
// (energy / energyMax on objPlayer), and running out costs health. This mod sets energy
// back to energyMax on every player in OnStepBegin, OnStep and OnStepEnd, so it never
// goes down. Writes go through variable_instance_set on each instance.
//
// To check that it works, /eestatus reports how many steps the mod has run and how many
// drains it caught and refilled. /eedebug also prints each drain as it happens.
//
// In-game commands (press t to open the console):
//   /eetoggle  turn infinite energy on or off
//   /eedebug   print each energy drain the mod catches
//   /eestatus  print settings, steps run and drains refilled

#define Main
// ---- Defaults: values reset to these on recompile / game restart ----
global.eeEnabled = true;
global.eeDebug   = false;

global.eeSteps   = 0; // steps the mod has run, to confirm the events fire
global.eeDrains  = 0; // times energy was found below max and refilled

CommandCreate("eetoggle", false, ScriptWrap(EeCmdToggle));
CommandCreate("eedebug", false, ScriptWrap(EeCmdDebug));
CommandCreate("eestatus", false, ScriptWrap(EeCmdStatus));

Trace("[Endless Energy] loaded");
EePrintStatus();

#define OnStepBegin
global.eeSteps += 1;
EeRefill("begin");

#define OnStep
EeRefill("step");

#define OnStepEnd
EeRefill("end");

#define EeRefill(tag)
if (!global.eeEnabled) exit;
var _n = instance_number(objPlayer);
var _i, _p, _e, _max;
for (_i = 0; _i < _n; _i++) {
	_p = instance_find(objPlayer, _i);
	_max = variable_instance_get(_p, "energyMax", undefined);
	_e = variable_instance_get(_p, "energy", undefined);
	if (!is_undefined(_max) && !is_undefined(_e)) {
		if (_e < _max) {
			variable_instance_set(_p, "energy", _max);
			global.eeDrains += 1;
			if (global.eeDebug) {
				Trace("[Endless Energy] " + tag + ": energy " + string(_e) + " -> "
					+ string(variable_instance_get(_p, "energy", undefined)) + " / " + string(_max));
			}
		}
	}
}

#define EePrintStatus
var _state = "on";
if (!global.eeEnabled) _state = "off";
var _dbg = "off";
if (global.eeDebug) _dbg = "on";
var _s = "[Endless Energy] infinite energy " + _state + ", debug " + _dbg
	+ " | steps " + string(global.eeSteps) + ", drains refilled " + string(global.eeDrains);
var _n = instance_number(objPlayer);
var _i, _p;
for (_i = 0; _i < _n; _i++) {
	_p = instance_find(objPlayer, _i);
	_s += " | player " + string(_i) + ": energy "
		+ string(variable_instance_get(_p, "energy", "n/a")) + " / "
		+ string(variable_instance_get(_p, "energyMax", "n/a"));
}
Trace(_s);

#define EeCmdToggle(args)
global.eeEnabled = !global.eeEnabled;
EePrintStatus();

#define EeCmdDebug(args)
global.eeDebug = !global.eeDebug;
EePrintStatus();

#define EeCmdStatus(args)
EePrintStatus();
