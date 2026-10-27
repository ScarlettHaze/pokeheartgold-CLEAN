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

// With a level cap, Rare Candies stop at the cap too. 0 lets them go up to MAX_LEVEL. This only matters when
// LEVEL_CAP_VAR is set, so it has no check of its own at the bottom.
#ifndef LEVEL_CAP_LIMITS_RARE_CANDY
#define LEVEL_CAP_LIMITS_RARE_CANDY 1 // retail: 1
#endif

// A Rare Candy can still be used on a Pokémon at its cap (the level cap with LEVEL_CAP_LIMITS_RARE_CANDY, else level
// 100) when the Pokémon can evolve by level: it evolves without gaining a level.
#ifndef RARE_CANDY_EVOLVES_AT_CAP
#define RARE_CANDY_EVOLVES_AT_CAP 0 // retail: 0
#endif

// Experience formula. 4: retail, base experience x level / 7, the same for every Pokémon that gets a share.
// 5: as in Black/White, base experience x level / 5, scaled by ((2L + 10) / (L + Lp + 10))^2.5 + 1, where L is the
// defeated Pokémon's level and Lp the receiver's, so lower-level Pokémon get more and higher-level ones less. It is
// computed with integers (no floating point, which the DS does in software) and can differ from Black/White by a
// point because the trainer bonus is applied after the + 1.
// 6: as in X/Y, base experience x level / 7 without the scaling, and not split: every Pokémon that battled gets it
// all, and an Exp. Share holder half. 7: as in Sun/Moon onwards, the scaled formula of 5 without splitting.
#ifndef EXPERIENCE_FORMULA_GEN
#define EXPERIENCE_FORMULA_GEN 4 // retail: 4
#endif
#if EXPERIENCE_FORMULA_GEN < 4 || EXPERIENCE_FORMULA_GEN > 7
#error EXPERIENCE_FORMULA_GEN must be 4, 5, 6 or 7
#endif
#define EXP_FORMULA_SCALED   (EXPERIENCE_FORMULA_GEN == 5 || EXPERIENCE_FORMULA_GEN == 7)
#define EXP_FORMULA_NO_SPLIT (EXPERIENCE_FORMULA_GEN >= 6)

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

// Text speed a new game starts with in the Options: 0 slow, 1 mid, 2 fast. Saves keep their own setting.
#ifndef NEW_GAME_TEXT_SPEED
#define NEW_GAME_TEXT_SPEED 1 // retail: 1
#endif
#if NEW_GAME_TEXT_SPEED < 0 || NEW_GAME_TEXT_SPEED > 2
#error NEW_GAME_TEXT_SPEED must be 0, 1 or 2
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

// HP bars drain and fill at a fixed rate, one pixel per frame, whatever the Pokémon's maximum HP (later games).
// Retail moves them 1 HP per frame, so big HP totals take a long time.
#ifndef STATIC_HP_BAR
#define STATIC_HP_BAR 0 // retail: 0
#endif

// When a Pokémon faints, the Pokémon on the other side still standing play their animation and cry (Gen 5 onwards).
// Not in link battles.
#ifndef VICTORY_POSE
#define VICTORY_POSE 0 // retail: 0
#endif

// On the summary's stats page, L shows the Pokémon's EVs, R its IVs and SELECT its stats again; the page title says
// which (SKILLS, EVs or IVs). In the "L=A" button mode L and R aren't available, so only SELECT works there.
#ifndef EV_IV_SUMMARY
#define EV_IV_SUMMARY 0 // retail: 0
#endif

// Field message boxes (scripts, fishing, follow-Pokémon chats) are see-through: their layer is alpha-blended over the
// map, at TRANSPARENT_TEXTBOX_OPACITY sixteenths. Any text box frame style works.
#ifndef TRANSPARENT_TEXTBOX
#define TRANSPARENT_TEXTBOX 0 // retail: 0
#endif
#ifndef TRANSPARENT_TEXTBOX_OPACITY
#define TRANSPARENT_TEXTBOX_OPACITY 12 // out of 16
#endif
#if TRANSPARENT_TEXTBOX_OPACITY < 1 || TRANSPARENT_TEXTBOX_OPACITY > 16
#error TRANSPARENT_TEXTBOX_OPACITY must be 1 to 16
#endif

// Walking in grass or surfing, WILD_DOUBLE_BATTLE_CHANCE percent of encounters are two wild Pokémon at once, when the
// party has two Pokémon that can battle. Poké Balls can be thrown once only one of them is left.
#ifndef WILD_DOUBLE_BATTLES
#define WILD_DOUBLE_BATTLES 0 // retail: 0
#endif
#ifndef WILD_DOUBLE_BATTLE_CHANCE
#define WILD_DOUBLE_BATTLE_CHANCE 10 // percent
#endif
// With WILD_DOUBLE_BATTLES, two wild Pokémon can also appear when only one party Pokémon can battle: it fights both
// on its own, the second place on the player's side staying empty.
#ifndef WILD_DOUBLE_BATTLES_SOLO
#define WILD_DOUBLE_BATTLES_SOLO 0 // retail: 0
#endif
#if WILD_DOUBLE_BATTLES_SOLO && !WILD_DOUBLE_BATTLES
#error WILD_DOUBLE_BATTLES_SOLO needs WILD_DOUBLE_BATTLES
#endif

// The player's Pokémon get Sword and Shield's friendship bonuses in battle (not in link, Safari, Battle Frontier or
// Pal Park battles). Friendship 180+: 10% chance to survive a hit that would knock it out, with 1 HP. 220+: 15% to
// survive, 20% to cure its own status at the end of a turn, 20% more Exp. 255: 20% to survive, attacks on it are
// 10 points less accurate, and its critical-hit chance is doubled. hg-engine's FRIENDSHIP_EFFECTS has only the
// accuracy part.
#ifndef FRIENDSHIP_EFFECTS
#define FRIENDSHIP_EFFECTS 0 // retail: 0
#endif

// The type chart of this generation: 4 is the game's, 6 or more drops Steel's resistance to Ghost and Dark (the Gen 6
// change that doesn't need the Fairy type, which doesn't exist here). The AI's type checks use the same chart.
#ifndef TYPE_EFFECTIVENESS_GEN
#define TYPE_EFFECTIVENESS_GEN 4 // retail: 4
#endif
#if TYPE_EFFECTIVENESS_GEN < 4
#error TYPE_EFFECTIVENESS_GEN must be 4 or more
#endif

// 174 more species after Arceus: Gen 5 (Victini to Genesect) and the later evolutions of Gen 1-5 Pokémon, such as
// Sylveon, Kleavor and Kingambit (files/species_expansion: the list, the data imported from hg-engine and the
// stand-ins for moves, abilities and items the game doesn't have). The eggs and form IDs move after the new species,
// so the save format changes: a save from another build doesn't load. The ROM becomes 2 Gbit. Not done yet: the new
// species can't be found in the game, and the regional forms that some of the evolutions come from
// (docs/EXPANSION_PLAN.md).
#ifndef EXPANDED_SPECIES
#define EXPANDED_SPECIES 0 // retail: 0
#endif

// The Fairy type, in the "???" slot (type 9) as hg-engine does: its Gen 6 matchups, name, icons and move button
// colours. Charm, Sweet Kiss and Moonlight become Fairy-type, Curse (the one "???" move) becomes Ghost-type as in
// Gen 5, and the Pokémon that gained the type in Gen 6 get it (FAIRY_RETYPE in the species and move data).
#ifndef FAIRY_TYPE
#define FAIRY_TYPE 0 // retail: 0
#endif
#if FAIRY_TYPE
#define FAIRY_RETYPE(gen6, retail) gen6
#else
#define FAIRY_RETYPE(gen6, retail) retail
#endif

// No "The sandstorm rages." etc. at the end of every turn; the weather animation and its damage still happen.
#ifndef NO_WEATHER_TURN_MESSAGE
#define NO_WEATHER_TURN_MESSAGE 0 // retail: 0
#endif

// The abilities of the whole party (not just the lead) raise the odds and quality of items from Rock Smash.
#ifndef ROCK_SMASH_WHOLE_PARTY
#define ROCK_SMASH_WHOLE_PARTY 0 // retail: 0
#endif

// Natural Gift is 20 stronger with every Berry, as from Gen 6 on (60 becomes 80, and so on).
#ifndef NATURAL_GIFT_POWER_GEN6
#define NATURAL_GIFT_POWER_GEN6 0 // retail: 0
#endif

// Held items used up or lost in battle come back afterwards, except Berries (Gen 9). See BattleSystem_RestoreHeldItems.
#ifndef RESTORE_HELD_ITEMS_AFTER_BATTLE
#define RESTORE_HELD_ITEMS_AFTER_BATTLE 0 // retail: 0
#endif

// Critical captures (Gen 5 onwards): once more than 30 Pokémon are caught, a throw can be critical, and then a single
// shake check decides it. The chance grows with the number caught.
#ifndef CRITICAL_CAPTURE
#define CRITICAL_CAPTURE 0 // retail: 0
#endif

// Later games' Poké Ball multipliers: Net and Repeat Ball 3.5x, Dusk Ball 3x, Quick Ball 5x, Nest Ball (41 - level)/10
// below level 30, Timer Ball 1 + 0.3 per turn (up to 4x), and the Moon Ball's 4x only for Pokémon that evolve with a
// Moon Stone, not their whole families.
#ifndef MODERN_BALL_MULTIPLIERS
#define MODERN_BALL_MULTIPLIERS 0 // retail: 0
#endif

// The friendship a Pokémon caught in a Friend Ball starts with: 200 in Gens 2-7, 150 from Gen 8 on.
#ifndef FRIEND_BALL_FRIENDSHIP
#define FRIEND_BALL_FRIENDSHIP 200 // retail: 200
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
// after "Gotcha!", before the Pokédex entry and the nickname, and follows EXPERIENCE_FORMULA_GEN and the Exp. Share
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
#if NEW_GAME_TEXT_SPEED != 1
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
#if RARE_CANDY_EVOLVES_AT_CAP != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if STATIC_HP_BAR != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if NO_WEATHER_TURN_MESSAGE != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if ROCK_SMASH_WHOLE_PARTY != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if NATURAL_GIFT_POWER_GEN6 != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if RESTORE_HELD_ITEMS_AFTER_BATTLE != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if CRITICAL_CAPTURE != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if MODERN_BALL_MULTIPLIERS != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if FRIEND_BALL_FRIENDSHIP != 200
#define EXPANSION_CHANGES_GAME 1
#endif
#if VICTORY_POSE != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if EV_IV_SUMMARY != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if TRANSPARENT_TEXTBOX != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if WILD_DOUBLE_BATTLES != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if WILD_DOUBLE_BATTLES_SOLO != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if FRIENDSHIP_EFFECTS != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if TYPE_EFFECTIVENESS_GEN != 4
#define EXPANSION_CHANGES_GAME 1
#endif
#if FAIRY_TYPE != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#if EXPANDED_SPECIES != 0
#define EXPANSION_CHANGES_GAME 1
#endif
#ifndef EXPANSION_CHANGES_GAME
#define EXPANSION_CHANGES_GAME 0
#endif

#endif // POKEHEARTGOLD_EXPANSION_CONFIG_H
