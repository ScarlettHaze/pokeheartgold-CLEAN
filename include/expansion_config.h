#ifndef POKEHEARTGOLD_EXPANSION_CONFIG_H
#define POKEHEARTGOLD_EXPANSION_CONFIG_H

// Settings that change the game's rules or lift limits of its data formats, for ROM hacks. Several follow options
// of hg-engine (https://github.com/BluRosie/hg-engine).
//
// With every setting at its retail value the build is the retail game and `make compare` matches. Any other value
// changes the game: the build then skips the comparison with the retail ROM and builds in build/<rom>.expanded
// (config.mk), and for some settings old saves may not load. Change settings here only, then rebuild.
//
// A new setting must also get a check at the bottom that sets EXPANSION_CHANGES_GAME when it differs from retail.

// ---- Rules ----

// TMs aren't used up when taught, like HMs.
#ifndef REUSABLE_TMS
#define REUSABLE_TMS 0 // retail: 0
#endif

// HM moves can be forgotten when learning a new move (the Move Deleter can always delete them). HMs stay in the bag
// either way.
#ifndef DELETABLE_HMS
#define DELETABLE_HMS 0 // retail: 0
#endif

// Fast text: when not 0, text always prints at the fastest speed whatever the option says, and this many characters
// appear per frame instead of 1. Printing still stops at every button prompt and scroll.
#ifndef FAST_TEXT_CHARS_PER_FRAME
#define FAST_TEXT_CHARS_PER_FRAME 0 // retail: 0
#endif

// Text speed a new game starts with in the Options: 0 slow, 1 mid, 2 fast. Saves keep their own setting.
#ifndef NEW_GAME_TEXT_SPEED
#define NEW_GAME_TEXT_SPEED 1 // retail: 1
#endif
#if NEW_GAME_TEXT_SPEED < 0 || NEW_GAME_TEXT_SPEED > 2
#error NEW_GAME_TEXT_SPEED must be 0, 1 or 2
#endif

// A Pokémon is shiny when its personality and its trainer's ID XOR to less than this, out of 65536: 8 is 1 in 8192,
// later games use 16 (1 in 4096). This changes which existing Pokémon are shiny too. Below 8 isn't supported, since
// forced shinies (GenerateShinyPersonality) always come out at 0-7. (hg-engine's check is <= SHINY_ODDS, one more
// than it says.)
#ifndef SHINY_ODDS
#define SHINY_ODDS 8 // retail: 8
#endif
#if SHINY_ODDS < 8
#error "SHINY_ODDS below 8 would make forced shinies (GenerateShinyPersonality) not shiny"
#endif

// 0 stops the beeping when a Pokémon of yours is low on HP in battle.
#ifndef LOW_HP_WARNING_SOUND
#define LOW_HP_WARNING_SOUND 1 // retail: 1
#endif

// A new game skips the menu of control and adventure info before Professor Oak, as if "No info needed" was picked.
#ifndef SKIP_INTRO_INFO_MENU
#define SKIP_INTRO_INFO_MENU 0 // retail: 0
#endif

// HP bars drain and fill at a fixed rate, one pixel per frame, whatever the Pokémon's maximum HP (later games).
// Retail moves them 1 HP per frame, so big HP totals take a long time.
#ifndef STATIC_HP_BAR
#define STATIC_HP_BAR 0 // retail: 0
#endif

// 156 more species after Arceus: Gen 5, Victini to Genesect (files/species_expansion: the list, the data imported
// from hg-engine and the stand-ins for moves, abilities and items the game doesn't have). Each one's species ID is its
// National Dex number. The eggs and form IDs move after the new species, so the save format changes: a save from
// another build doesn't load. The ROM becomes 2 Gbit. Not done yet: the new species can't be found in the game
// (docs/EXPANSION_PLAN.md).
#ifndef EXPANDED_SPECIES
#define EXPANDED_SPECIES 0 // retail: 0
#endif

// Professor Oak's intro shows Victini instead of Marill: its battle sprite in place of the intro's Marill sprite
// (files/species_expansion/oak_intro, made by tools/scripts/make_oak_intro_sprite.py) and its cry. Needs
// EXPANDED_SPECIES.
#ifndef OAK_INTRO_VICTINI
#define OAK_INTRO_VICTINI 0 // retail: 0
#endif
#if OAK_INTRO_VICTINI && !EXPANDED_SPECIES
#error OAK_INTRO_VICTINI needs EXPANDED_SPECIES
#endif

// Black/White's animated battle sprites, made of parts that move as in that game, for species 1-649
// (files/species_expansion/bw_pokegra.bin, a NARC made by tools/scripts/make_bw_pokegra.py). Front sprites at their size, back
// sprites larger, both placed where this game's own sprite stands. Spinda, the forms and the eggs keep this game's.
#ifndef BW_ANIMATED_SPRITES
#define BW_ANIMATED_SPRITES 0 // retail: 0
#endif

// Black/White's 3D battle backgrounds and platforms, seen through that game's battle camera, in place of this game's
// (files/species_expansion/bw_battle_bg.bin, a NARC made by tools/scripts/make_bw_battle_bg.py). The Pokémon stand where
// Black/White puts them. Their seasons follow the month, as in that game.
#ifndef BW_BATTLE_BACKGROUNDS
#define BW_BATTLE_BACKGROUNDS 0 // retail: 0
#endif
#if BW_BATTLE_BACKGROUNDS && !BW_ANIMATED_SPRITES
#error BW_BATTLE_BACKGROUNDS needs BW_ANIMATED_SPRITES
#endif

// For testing: a new game starts with the Bag and the Pokédex in hand, the National Pokédex, and every species seen and caught,
// in both genders and every form the Pokédex records.
#ifndef DEBUG_COMPLETE_POKEDEX
#define DEBUG_COMPLETE_POKEDEX 0 // retail: 0
#endif

// No "The sandstorm rages." etc. at the end of every turn; the weather animation and its damage still happen.
#ifndef NO_WEATHER_TURN_MESSAGE
#define NO_WEATHER_TURN_MESSAGE 0 // retail: 0
#endif

// Critical captures (Gen 5 onwards): once more than 30 Pokémon are caught, a throw can be critical, and then a single
// shake check decides it. The chance grows with the number caught.
#ifndef CRITICAL_CAPTURE
#define CRITICAL_CAPTURE 0 // retail: 0
#endif

// ---- Options from the InfiniteTMs, RepelPrompt, ExpShare, CatchExp, ShinyChance and SlotMachines patches ----

// TMs aren't used up when taught (Gen 5 onwards), the Bag shows no quantity next to them, and Poké Marts sell each
// TM once: one at a time, and "You already have this!" for a TM in the Bag. This includes what REUSABLE_TMS does;
// turn on only one of the two.
#ifndef INFINITE_TMS
#define INFINITE_TMS 0 // retail: 0
#endif
// With INFINITE_TMS: HM01-HM08 become TM93-TM100 (TM icon and number in the Bag) and can be forgotten.
#ifndef INFINITE_TMS_HMS_AS_TMS
#define INFINITE_TMS_HMS_AS_TMS 1
#endif
// With INFINITE_TMS: 0 means TMs and HMs can't be given to a Pokémon to hold.
#ifndef INFINITE_TMS_CAN_BE_HELD
#define INFINITE_TMS_CAN_BE_HELD 0
#endif
#if INFINITE_TMS && REUSABLE_TMS
#error "INFINITE_TMS includes REUSABLE_TMS: turn on only one"
#endif
#define HMS_AS_TMS              (INFINITE_TMS && INFINITE_TMS_HMS_AS_TMS)
#define TMS_CANT_BE_HELD        (INFINITE_TMS && !INFINITE_TMS_CAN_BE_HELD)

// When a Repel wears off and the Bag still has one of the same kind, ask whether to use another (Black/White). The
// Bag stores the last Repel used in REPEL_PROMPT_VAR, an otherwise unused save variable; the "wore off" script adds
// REPEL_PROMPT_USE_ANOTHER to it to start that Repel again on the next step.
#ifndef REPEL_PROMPT
#define REPEL_PROMPT 0 // retail: 0
#endif
#ifndef REPEL_PROMPT_VAR
#define REPEL_PROMPT_VAR 0x4031 // VAR_UNK_4031, unused in retail
#endif
#define REPEL_PROMPT_USE_ANOTHER 1000

// The Exp. Share becomes a key item that turns Experience for the whole team on and off (X/Y onwards): with it on,
// the Pokémon that battled get their full share and every other Pokémon (not Eggs) half. EXP_SHARE_FLAG is an
// otherwise unused save flag that holds whether it's on; std_exp_share (common script 2072) switches it.
#ifndef EXP_SHARE_KEY_ITEM
#define EXP_SHARE_KEY_ITEM 0 // retail: 0
#endif
#ifndef EXP_SHARE_FLAG
#define EXP_SHARE_FLAG 0x113 // FLAG_UNK_113, unused in retail
#endif

// Catching a Pokémon gives Experience to the Pokémon that battled it, as if it had fainted (X/Y onwards). It comes
// after "Gotcha!", before the Pokédex entry and the nickname, and goes through the Exp. Share
// (held, or with EXP_SHARE_KEY_ITEM on, the whole team).
#ifndef CATCH_EXPERIENCE
#define CATCH_EXPERIENCE 0 // retail: 0
#endif

// Shiny odds of 1 in SHINY_CHANCE_ODDS (8192 is retail, 4096 later games, 1 always shiny), with every shiny still
// legal: an extra chance moves the RNG to a state that the retail game itself turns into a shiny, so personality,
// IVs, nature, slot and level all correlate as in retail. It covers wild, static, gift and roaming Pokémon; Eggs get
// that many more personality rerolls without the Masuda method (8192 / SHINY_CHANCE_ODDS - 1). Turn on only this
// or SHINY_ODDS.
#ifndef SHINY_CHANCE_ODDS
#define SHINY_CHANCE_ODDS 8192 // retail: 8192
#endif
#if SHINY_CHANCE_ODDS < 1 || SHINY_CHANCE_ODDS > 8192
#error "SHINY_CHANCE_ODDS must be from 1 to 8192"
#endif
#if SHINY_CHANCE_ODDS != 8192 && SHINY_ODDS != 8
#error "SHINY_CHANCE_ODDS and SHINY_ODDS both change the shiny odds: turn on only one"
#endif
#define SHINY_CHANCE            (SHINY_CHANCE_ODDS < 8192)
// The odds of the extra chance, so that the retail 1 in 8192 and it together make 1 in SHINY_CHANCE_ODDS.
#define SHINY_CHANCE_EXTRA_ODDS ((8192 * SHINY_CHANCE_ODDS) / (8192 - SHINY_CHANCE_ODDS + (SHINY_CHANCE_ODDS == 8192)))

// No HMs needed (Ultra Sun/Ultra Moon): with its badge, a field move is done by a helper Pokémon that isn't in the
// party. Surf, Waterfall and Whirlpool use HM_HELPERS_SURF_SPECIES; Cut, Rock Smash, Strength and Rock Climb a random
// Gen 1-2 Pokémon that can learn the move (sHMHelpers* in src/script_pokemon_util.c). Party Pokémon that know a move
// can still use it from the party menu. Fly becomes the Poké Radar (unused in HGSS, field use function 11): using it
// from the Bag opens the Fly map, and HM_HELPERS_FLY_SPECIES flies you. Give it with a script in place of HM02; its
// name and description are in files/expansion_overrides.json. It works from the Bag or registered to Y.
#ifndef HM_HELPERS
#define HM_HELPERS 0 // retail: 0
#endif
#ifndef HM_HELPERS_LEVEL
#define HM_HELPERS_LEVEL 50 // not shown anywhere
#endif
#ifndef HM_HELPERS_SURF_SPECIES
#define HM_HELPERS_SURF_SPECIES 131 // SPECIES_LAPRAS
#endif
#ifndef HM_HELPERS_FLY_SPECIES
#define HM_HELPERS_FLY_SPECIES 18 // SPECIES_PIDGEOT
#endif
#define HM_HELPER_SLOT 7 // the party slot that means the helper, past the end of the party

// The field menu's party menu gets REMEMBER, the Move Reminder for free: relearn a move the Pokémon could have
// learned by level up, shown only when there is one. With MOVE_REMINDER_NICKNAME it also gets NICKNAME, the Name
// Rater, for Pokémon with your ID No. Afterwards the party menu comes back on the same Pokémon. (The MoveReminder
// patch's FORGET is left out: with INFINITE_TMS, HM moves can be forgotten when learning another one.)
#ifndef MOVE_REMINDER_MENU
#define MOVE_REMINDER_MENU 0 // retail: 0
#endif
#ifndef MOVE_REMINDER_NICKNAME
#define MOVE_REMINDER_NICKNAME 1
#endif

// The Game Corner slot machines of the Japanese releases, next to Voltorb Flip. A machine is a slot machine when its
// script runs CasinoGame <machine>, 2 (Goldenrod) or 3 (Celadon) instead of 0 or 1, and also: with 1 the
// odd-numbered machines of both Game Corners, with 2 every machine. Each gets the luck of that machine in that city,
// as in the Japanese game. The international releases have blank slot machine tiles in a/1/2/7, so this uses the
// Japanese a/1/2/7, files/slot_machine/gfx_jp.dat (see files/slot_machine/README.md).
#ifndef SLOT_MACHINES
#define SLOT_MACHINES 0 // retail: 0
#endif
#if SLOT_MACHINES < 0 || SLOT_MACHINES > 2
#error SLOT_MACHINES must be 0, 1 or 2
#endif

// ---- Whether the game differs from retail ----

// One check per setting: the assembler's preprocessor can't take a long joined condition.
#if REUSABLE_TMS != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if DELETABLE_HMS != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if FAST_TEXT_CHARS_PER_FRAME != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if NEW_GAME_TEXT_SPEED != 1
#define EXPANSION_CHANGES_GAME 1
#endif
#if SHINY_ODDS != 8
#define EXPANSION_CHANGES_GAME 1
#endif
#if LOW_HP_WARNING_SOUND != 1
#define EXPANSION_CHANGES_GAME 1
#endif
#if SKIP_INTRO_INFO_MENU != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if INFINITE_TMS != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if REPEL_PROMPT != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if EXP_SHARE_KEY_ITEM != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if CATCH_EXPERIENCE != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if SHINY_CHANCE_ODDS != 8192
#define EXPANSION_CHANGES_GAME 1
#endif
#if HM_HELPERS != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if MOVE_REMINDER_MENU != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if SLOT_MACHINES != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if STATIC_HP_BAR != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if NO_WEATHER_TURN_MESSAGE != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if CRITICAL_CAPTURE != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if EXPANDED_SPECIES != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if OAK_INTRO_VICTINI != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if DEBUG_COMPLETE_POKEDEX != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if BW_ANIMATED_SPRITES != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if BW_BATTLE_BACKGROUNDS != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#ifndef EXPANSION_CHANGES_GAME
#define EXPANSION_CHANGES_GAME 0
#endif

#endif // POKEHEARTGOLD_EXPANSION_CONFIG_H
