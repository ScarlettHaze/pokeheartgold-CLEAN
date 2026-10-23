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

// ---- Data formats ----

// Level-up learnset entries become a 16-bit move and a 16-bit level instead of a 9-bit move and a 7-bit level,
// so any move ID can be learned by level up, and a learnset can hold up to 40 moves instead of 20.
// files/poketool/personal/wotbl.json is unchanged; only the built archive and the code reading it change.
#ifndef EXPANDED_LEARNSETS
#define EXPANDED_LEARNSETS 0 // retail: 0
#endif

// ---- Rules ----

// Friendship needed for friendship evolutions (Golbat, Chansey, Eevee, ...). Later games use 160.
#ifndef FRIENDSHIP_EVOLUTION_THRESHOLD
#define FRIENDSHIP_EVOLUTION_THRESHOLD 220 // retail: 220
#endif

// Highest EV in one stat that vitamins (HP Up, Protein, ...) can reach. Later games use 252.
#ifndef VITAMIN_EV_CAP
#define VITAMIN_EV_CAP 100 // retail: 100
#endif

// Poisoned Pokémon lose 1 HP every 4 steps outside battle. 0 turns this off, as in later games.
#ifndef OVERWORLD_POISON_DAMAGE
#define OVERWORLD_POISON_DAMAGE 1 // retail: 1
#endif

// TMs aren't used up when taught, like HMs.
#ifndef REUSABLE_TMS
#define REUSABLE_TMS 0 // retail: 0
#endif

// HM moves can be forgotten when learning a new move (the Move Deleter can always delete them). HMs stay in the bag
// either way.
#ifndef DELETABLE_HMS
#define DELETABLE_HMS 0 // retail: 0
#endif

// A level cap: the script variable (a VAR_* from include/constants/vars.h) that holds the highest level Pokémon can
// reach through experience. 0 in that variable, or a value above MAX_LEVEL, means no cap; scripts raise it with
// SetVar as the story goes on. Pokémon at the cap gain no experience from battles (and, like level 100 Pokémon in
// this game, no EVs from battles either), the Day Care or the Pokéwalker; Pokémon already above it keep their
// experience. 0 here turns the feature off.
#ifndef LEVEL_CAP_VAR
#define LEVEL_CAP_VAR 0 // retail: 0
#endif

// With a level cap, Rare Candies stop at the cap too. 0 lets them go up to MAX_LEVEL.
#ifndef LEVEL_CAP_LIMITS_RARE_CANDY
#define LEVEL_CAP_LIMITS_RARE_CANDY 1
#endif

// Experience formula. 4: retail, base experience x level / 7, the same for every Pokémon that gets a share.
// 5: as in Black/White, base experience x level / 5, scaled by ((2L + 10) / (L + Lp + 10))^2.5 + 1, where L is the
// defeated Pokémon's level and Lp the receiver's, so lower-level Pokémon get more and higher-level ones less. It is
// computed with integers (no floating point, which the DS does in software) and can differ from Black/White by a
// point because the trainer bonus is applied after the + 1.
#ifndef EXPERIENCE_FORMULA_GEN
#define EXPERIENCE_FORMULA_GEN 4 // retail: 4
#endif

// How many turns Encore and Disable last, counting the turn they're used. 0 keeps the retail random lengths (Encore
// 4-8 turns, Disable 4-7); later games use Encore 3 and Disable 4. (hg-engine stores 3 and 4 straight into the turn
// counters, but a counter of N lasts N + 1 turns here, so its Encore and Disable last a turn longer than intended.)
#ifndef ENCORE_TURNS
#define ENCORE_TURNS 0 // retail: 0
#endif
#ifndef DISABLE_TURNS
#define DISABLE_TURNS 0 // retail: 0
#endif

// Fast text: when not 0, text always prints at the fastest speed whatever the option says, and this many characters
// appear per frame instead of 1. Printing still stops at every button prompt and scroll.
#ifndef FAST_TEXT_CHARS_PER_FRAME
#define FAST_TEXT_CHARS_PER_FRAME 0 // retail: 0
#endif

// The Bag can't be used in trainer battles ("Items can't be used here", as in link battles). Opponents still use
// their items.
#ifndef NO_ITEMS_IN_TRAINER_BATTLES
#define NO_ITEMS_IN_TRAINER_BATTLES 0 // retail: 0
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

// ---- Whether the game differs from retail ----

// One check per setting: the assembler's preprocessor can't take a long joined condition.
#if EXPANDED_LEARNSETS != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if FRIENDSHIP_EVOLUTION_THRESHOLD != 220
#define EXPANSION_CHANGES_GAME 1
#endif
#if VITAMIN_EV_CAP != 100
#define EXPANSION_CHANGES_GAME 1
#endif
#if OVERWORLD_POISON_DAMAGE != 1
#define EXPANSION_CHANGES_GAME 1
#endif
#if REUSABLE_TMS != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if DELETABLE_HMS != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if LEVEL_CAP_VAR != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if EXPERIENCE_FORMULA_GEN != 4
#define EXPANSION_CHANGES_GAME 1
#endif
#if ENCORE_TURNS != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if DISABLE_TURNS != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if FAST_TEXT_CHARS_PER_FRAME != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if NO_ITEMS_IN_TRAINER_BATTLES != 0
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
#ifndef EXPANSION_CHANGES_GAME
#define EXPANSION_CHANGES_GAME 0
#endif

#endif // POKEHEARTGOLD_EXPANSION_CONFIG_H
