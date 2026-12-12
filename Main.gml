// Endless Energy
// Gives the player infinite energy and hides the energy bar, since it's no longer needed.
//
// Every action in Forager (swinging, rods, crafting by hand) drains energy, and running out
// costs health. This mod refills energy to its maximum in OnStepBegin and OnStep,
// so it never goes down. The HUD's energy bar is hidden by swapping its sprite
// (sprEnergyBar) for a blank one; /eebar puts it back.
//
// Energy is looked up both as a global (global.energy / global.energyMax) and as a
// variable on the player (energy / energyMax), whichever the game uses.
//
// In-game commands (press t to open the console):
//   /eetoggle  turn infinite energy on or off
//   /eebar     show or hide the energy bar
//   /eedebug   print the energy variables the mod can see
//   /eestatus  print current settings

#define Main
// ---- Defaults: values reset to these on recompile / game restart ----
global.eeEnabled = true;
global.eeHideBar = true;

global.eeBarSprite  = asset_get_index("sprEnergyBar");
global.eeBarBackup  = -1;
global.eeBarHidden  = false;
global.eeBlank      = -1;

if (global.eeBarSprite >= 0) {
	// Keep a copy of the original bar so /eebar can restore it.
	global.eeBarBackup = sprite_duplicate(global.eeBarSprite);
	// A 1x1 transparent sprite to draw in its place.
	var _surf = surface_create(1, 1);
	surface_set_target(_surf);
	draw_clear_alpha(c_black, 0);
	surface_reset_target();
	global.eeBlank = sprite_create_from_surface(_surf, 0, 0, 1, 1, false, false, 0, 0);
	surface_free(_surf);
}
EeApplyBar();

CommandCreate("eetoggle", false, ScriptWrap(EeCmdToggle));
CommandCreate("eebar", false, ScriptWrap(EeCmdBar));
CommandCreate("eedebug", false, ScriptWrap(EeCmdDebug));
CommandCreate("eestatus", false, ScriptWrap(EeCmdStatus));

Trace("[Endless Energy] loaded");
EePrintStatus();

#define OnStepBegin
EeRefill();

#define OnStep
EeRefill();

#define EeRefill
if (!global.eeEnabled) exit;

// Work out the maximum from wherever the game keeps it.
var _max = undefined;
if (variable_global_exists("energyMax")) _max = global.energyMax;
with (objPlayer) {
	if (bool("energyMax" in self)) _max = energyMax;
}
if (is_undefined(_max)) exit;

if (variable_global_exists("energy")) {
	if (global.energy < _max) global.energy = _max;
}
with (objPlayer) {
	if (bool("energy" in self)) {
		if (energy < _max) energy = _max;
	}
}

#define EeApplyBar
// Swap the bar sprite for the blank one, or restore the original.
if (global.eeBarSprite < 0) exit;
var _hide = global.eeHideBar;
if (_hide && !global.eeBarHidden && global.eeBlank >= 0) {
	sprite_assign(global.eeBarSprite, global.eeBlank);
	global.eeBarHidden = true;
} else if (!_hide && global.eeBarHidden && global.eeBarBackup >= 0) {
	sprite_assign(global.eeBarSprite, global.eeBarBackup);
	global.eeBarHidden = false;
}

#define EePrintStatus
var _state = "on";
if (!global.eeEnabled) _state = "off";
var _bar = "shown";
if (global.eeBarHidden) _bar = "hidden";
if (global.eeBarSprite < 0) _bar = "not found (sprEnergyBar missing)";
Trace("[Endless Energy] infinite energy " + _state + ", energy bar " + _bar);

#define EeCmdToggle(args)
global.eeEnabled = !global.eeEnabled;
EePrintStatus();

#define EeCmdBar(args)
global.eeHideBar = !global.eeHideBar;
EeApplyBar();
EePrintStatus();

#define EeCmdDebug(args)
var _s = "[Endless Energy]";
if (variable_global_exists("energy")) _s += " global.energy=" + string(global.energy);
if (variable_global_exists("energyMax")) _s += " global.energyMax=" + string(global.energyMax);
with (objPlayer) {
	if (bool("energy" in self)) _s += " player.energy=" + string(energy);
	if (bool("energyMax" in self)) _s += " player.energyMax=" + string(energyMax);
}
if (_s == "[Endless Energy]") _s += " no energy variables found";
Trace(_s);

#define EeCmdStatus(args)
EePrintStatus();
