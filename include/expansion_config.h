#ifndef POKEHEARTGOLD_EXPANSION_CONFIG_H
#define POKEHEARTGOLD_EXPANSION_CONFIG_H

// Settings that change the game's rules or lift limits of its data formats, for ROM hacks. Several follow options
// of hg-engine (https://github.com/BluRosie/hg-engine).
//
// With every setting at its retail value the build is the retail game and `make compare` matches. Any other value
// changes the game: the build then skips the comparison with the retail ROM and builds in build/<rom>.expanded
// (config.mk), and for some settings old saves may not load. Change settings here only, then rebuild.
//
// A new setting must also be added to EXPANSION_CHANGES_GAME at the bottom.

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

// ---- Whether the game differs from retail ----

#if EXPANDED_LEARNSETS != 0                \
    || FRIENDSHIP_EVOLUTION_THRESHOLD != 220 \
    || VITAMIN_EV_CAP != 100               \
    || OVERWORLD_POISON_DAMAGE != 1        \
    || REUSABLE_TMS != 0                   \
    || DELETABLE_HMS != 0                  \
    || LEVEL_CAP_VAR != 0
#define EXPANSION_CHANGES_GAME 1
#else
#define EXPANSION_CHANGES_GAME 0
#endif

#endif // POKEHEARTGOLD_EXPANSION_CONFIG_H
