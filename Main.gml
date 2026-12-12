// Endless Thunder
// Removes the cooldown on the Thunder Rod (and its upgrade, the Storm Rod).
//
// After a rod fires, Forager makes you wait out a cooldown on the player (rodCooldown)
// before the next cast. While a thunder rod is in hand, this mod clears that cooldown
// every frame, so you can call lightning again right away. Other rods are untouched
// unless you turn on /etallrods. Each cast still costs energy as usual.
//
// We run in OnStepBegin, before the player's own step, so the cleared cooldown is seen
// in the same frame.
//
// In-game commands (press t to open the console):
//   /ettoggle    turn the mod on or off
//   /etallrods   also remove the cooldown for every other rod
//   /etdebug     print the player's rod variables whenever they change
//   /etstatus    print current settings

#define Main
// ---- Defaults: values reset to these on recompile / game restart ----
global.etEnabled  = true;
global.etAllRods  = false;
global.etDebug    = false;

global.etResets   = 0;
global.etLastDbg  = "";

// Look the sprites up by name so a missing asset can't break compilation.
global.etThunderSprites = [];
var _names = ["sprThunderRod", "sprStormRod"];
var _i;
for (_i = 0; _i < array_length(_names); _i++) {
	var _spr = asset_get_index(_names[_i]);
	if (_spr >= 0) global.etThunderSprites[array_length(global.etThunderSprites)] = _spr;
}

CommandCreate("ettoggle", false, ScriptWrap(EtCmdToggle));
CommandCreate("etallrods", false, ScriptWrap(EtCmdAllRods));
CommandCreate("etdebug", false, ScriptWrap(EtCmdDebug));
CommandCreate("etstatus", false, ScriptWrap(EtCmdStatus));

Trace("[Endless Thunder] loaded");
EtPrintStatus();

#define OnStepBegin
if (!global.etEnabled) exit;
if (!instance_exists(objPlayer)) exit;

with (objPlayer) {
	if (global.etDebug) EtDebugTrace();
	if (bool("rodCooldown" in self)) {
		if (rodCooldown > 0) {
			if (global.etAllRods || EtHoldingThunderRod()) {
				rodCooldown = 0;
				global.etResets += 1;
			}
		}
	}
}

#define EtHoldingThunderRod
// Called inside a with (objPlayer) block.
if (bool("shootingThunder" in self)) {
	if (shootingThunder) return true;
}
if (bool("sprWeapon" in self)) {
	var _i;
	for (_i = 0; _i < array_length(global.etThunderSprites); _i++) {
		if (sprWeapon == global.etThunderSprites[_i]) return true;
	}
}
return false;

#define EtDebugTrace
// Called inside a with (objPlayer) block. Prints the rod variables when they change.
var _s = "";
if (bool("sprWeapon" in self)) {
	if (sprite_exists(sprWeapon)) _s += " sprWeapon=" + sprite_get_name(sprWeapon);
	else _s += " sprWeapon=" + string(sprWeapon);
}
if (bool("rodCooldown" in self)) _s += " rodCooldown=" + string(rodCooldown);
if (bool("rodCharge" in self)) _s += " rodCharge=" + string(rodCharge);
if (bool("maxRodCharge" in self)) _s += " maxRodCharge=" + string(maxRodCharge);
if (bool("shootingThunder" in self)) _s += " shootingThunder=" + string(shootingThunder);
if (_s != global.etLastDbg) {
	global.etLastDbg = _s;
	Trace("[Endless Thunder]" + _s);
}

#define EtPrintStatus
var _state = "on";
if (!global.etEnabled) _state = "off";
var _scope = "thunder rods only";
if (global.etAllRods) _scope = "all rods";
var _dbg = "off";
if (global.etDebug) _dbg = "on";
Trace("[Endless Thunder] " + _state + ", " + _scope + ", debug " + _dbg
	+ " | cooldowns cleared " + string(global.etResets));

#define EtCmdToggle(args)
global.etEnabled = !global.etEnabled;
EtPrintStatus();

#define EtCmdAllRods(args)
global.etAllRods = !global.etAllRods;
EtPrintStatus();

#define EtCmdDebug(args)
global.etDebug = !global.etDebug;
global.etLastDbg = "";
EtPrintStatus();

#define EtCmdStatus(args)
EtPrintStatus();
