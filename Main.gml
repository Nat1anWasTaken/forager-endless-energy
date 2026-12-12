// Endless Energy
// Gives the player infinite energy and hides the energy bar, since it's no longer needed.
//
// Every action in Forager (swinging, rods, crafting by hand) drains energy, and running out
// costs health. This mod refills energy to its maximum in OnStepBegin and OnStep,
// so it never goes down. The HUD's energy bar is hidden by moving its sprite's origin
// (sprEnergyBar) far off screen; /eebar puts it back.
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

// Mods can't replace or copy sprites, but they can move a sprite's origin. Pushing the
// bar's origin this far makes the game draw it far off screen.
global.eeShift      = 100000;
global.eeBarSprite  = asset_get_index("sprEnergyBar");
global.eeBarHidden  = false;
global.eeBarX       = 0;
global.eeBarY       = 0;

if (global.eeBarSprite >= 0) {
	global.eeBarX = sprite_get_xoffset(global.eeBarSprite);
	global.eeBarY = sprite_get_yoffset(global.eeBarSprite);
	// After a recompile the origin may still be shifted from last time; undo that.
	if (global.eeBarX >= global.eeShift / 2) global.eeBarX -= global.eeShift;
	if (global.eeBarY >= global.eeShift / 2) global.eeBarY -= global.eeShift;
	sprite_set_offset(global.eeBarSprite, global.eeBarX, global.eeBarY);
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

#define OnShutdown
// Put the bar back where it was when the mod is turned off or recompiled.
global.eeHideBar = false;
EeApplyBar();

#define EeApplyBar
// Shift the bar's origin far away to hide it, or restore the original origin.
if (global.eeBarSprite < 0) exit;
if (global.eeHideBar) {
	sprite_set_offset(global.eeBarSprite, global.eeBarX + global.eeShift, global.eeBarY + global.eeShift);
	global.eeBarHidden = true;
} else {
	sprite_set_offset(global.eeBarSprite, global.eeBarX, global.eeBarY);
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
