#ifndef POKEHEARTGOLD_EXPANSION_CONFIG_H
#define POKEHEARTGOLD_EXPANSION_CONFIG_H

// Switches that lift limits of the retail data formats, for ROM hacks.
//
// With every switch at 0 the build is the retail game and `make compare` matches. Turning a switch on changes data
// formats (and for some switches the save layout): the build then skips the comparison with the retail ROM
// (config.mk), and old saves may not load. Change switches here only, then rebuild.

// Level-up learnset entries become a 16-bit move and a 16-bit level instead of a 9-bit move and a 7-bit level,
// so any move ID can be learned by level up, and a learnset can hold up to 40 moves instead of 20.
// files/poketool/personal/wotbl.json is unchanged; only the built archive and the code reading it change.
#ifndef EXPANDED_LEARNSETS
#define EXPANDED_LEARNSETS 0
#endif

#endif // POKEHEARTGOLD_EXPANSION_CONFIG_H
