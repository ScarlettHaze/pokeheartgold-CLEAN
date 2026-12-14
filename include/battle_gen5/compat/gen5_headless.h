#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_GEN5_HEADLESS_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_GEN5_HEADLESS_H

// The headless battle test (make GEN5_BATTLE=1 GEN5_HEADLESS_TEST=1): the ROM runs one battle at boot with no
// graphics, taking the battle from gGen5Headless.scenario and logging what the battle screen would have shown to
// gGen5Headless.log. tools/bw2_port/headless_test.py drives it in an emulator: it waits for GEN5_HEADLESS_WAITING,
// writes the scenario, sets ready, then waits for GEN5_HEADLESS_DONE (or _FAILED) and reads the log.
// Plain types only: both the BW2 code and HeartGold's include this.

#include <nitro/types.h>

#define GEN5_HEADLESS_MAGIC 0x4c483547 // "G5HL"

enum {
    GEN5_HEADLESS_BOOTING,
    GEN5_HEADLESS_WAITING,
    GEN5_HEADLESS_RUNNING,
    GEN5_HEADLESS_DONE,
    GEN5_HEADLESS_FAILED, // an assert: the log ends with GEN5_LOG_ASSERT
};

// A Pokémon of the scenario
typedef struct {
    u16 species;
    u8 level;
    u8 form;
    u16 moves[4];
    u16 item;
    u16 ability; // 0 for the species' first
    u32 personality; // sets the nature (personality % 25) and gender
    u8 ivs[6]; // HP, Attack, Defense, Speed, Sp. Atk, Sp. Def
    u8 evs[6];
} Gen5HeadlessMon;

// A side: the player's (0) or the opponent's (1)
typedef struct {
    u8 count;
    u8 trainer; // the opponent's: a trainer (with trainerClass and aiFlags) rather than a wild Pokémon
    u16 trainerClass; // Black 2's (constants/trainer_classes.h): the rules use Black 2's classes until stage 4
    u32 aiFlags; // Black 2's trainer AI flags (constants/tr_ai.h)
    Gen5HeadlessMon mons[6];
} Gen5HeadlessSide;

// The player's choices, used in order whenever the battle asks the player for one: GEN5_CHOICE(kind, param)
enum {
    GEN5_CHOICE_FIGHT = 1, // param: the move's slot (0-3), and the target's position << 4 in doubles
    GEN5_CHOICE_SWITCH, // param: the party slot to send in
    GEN5_CHOICE_RUN,
    GEN5_CHOICE_YES, // a yes/no question (for instance, to switch after a faint)
    GEN5_CHOICE_NO,
    GEN5_CHOICE_FORGET_MOVE, // param: the slot to forget, 4 to not learn the new move
    GEN5_CHOICE_ITEM, // param: an item from the bag (bits 0-11), and the party slot it is used on << 12
};
#define GEN5_CHOICE_ITEM_ID(param) ((param) & 0xfff)
#define GEN5_CHOICE_ITEM_TARGET(param) ((param) >> 12)
#define GEN5_CHOICE(kind, param) (((u32)(kind) << 16) | (u16)(param))
#define GEN5_HEADLESS_CHOICE_MAX 64

typedef struct {
    u32 seed; // the battle's random seed
    u8 style; // BTL_STYLE_*: 0 single, 1 double, 2 triple, 3 rotation
    u8 weather;
    u8 padding[2];
    Gen5HeadlessSide sides[2];
    u32 choiceCount;
    u32 choices[GEN5_HEADLESS_CHOICE_MAX];
} Gen5HeadlessScenario;

// The log: one word per entry, (kind << 24) | (argument count << 16) | id, followed by its arguments
enum {
    GEN5_LOG_MESSAGE = 1, // id: message; arguments: its type (BATTLE_VIEW_STRING_*), then its first arguments
    GEN5_LOG_MESSAGE_STD, // id: message of the standard file; arguments: its first arguments
    GEN5_LOG_MESSAGE_SET, // id: message of the set file (one per side); arguments: its first arguments
    GEN5_LOG_MESSAGE_MOVE, // id: move; arguments: the user's Pokémon ID
    GEN5_LOG_MOVE_EFFECT, // id: move; arguments: attacker position, target position
    GEN5_LOG_DAMAGE, // id: move; arguments: position, effectiveness
    GEN5_LOG_HP, // id: position; arguments: its HP after the change
    GEN5_LOG_FAINT, // id: position
    GEN5_LOG_SWITCH_IN, // id: position; arguments: client, party slot (once in, the lead's), the Pokémon's ID
    GEN5_LOG_SWITCH_OUT, // id: position
    GEN5_LOG_ABILITY, // id: position
    GEN5_LOG_STAT_UP, // id: position
    GEN5_LOG_STAT_DOWN, // id: position
    GEN5_LOG_CHOICE, // id: the choice's kind; arguments: its parameter
    GEN5_LOG_RESULT, // id: the battle's result (BATTLE_RESULT_*)
    GEN5_LOG_ASSERT, // id: line; arguments: the file's name, four characters a word
    GEN5_LOG_TRAINER_MESSAGE, // id: trainer; arguments: message
    GEN5_LOG_TEXT, // id: GEN5_TEXT_*; arguments: its characters, two a word, the first in the low half
    GEN5_LOG_GRAPHICS, // id: GEN5_GRAPHICS_*; arguments: as each says
};
// The text checks at the start of each test, of the player's lead
enum {
    GEN5_TEXT_SPECIES_NAME, // its species' name, from Black 2's messages
    GEN5_TEXT_NICKNAME, // its nickname, from HeartGold's characters
    GEN5_TEXT_NICKNAME_REWRITTEN, // its nickname, after writing it back
};
// The graphics checks: what Black 2's sprite and icon code reads of the player's lead (through its boxed part), and
// Black 2's VBlank tasks
enum {
    GEN5_GRAPHICS_LEAD, // species, sex and shininess read from the box, sex read from the party Pokémon, its icon
                        // file found from the box, the icon file found from the species, form, sex and egg flag
    GEN5_GRAPHICS_VBLANK, // how many times a VBlank task ran during the battle
};

#define GEN5_HEADLESS_LOG_WORDS 6144

typedef struct {
    u32 magic;
    volatile u32 status;
    volatile u32 ready; // set by the test driver once it has written the scenario
    u32 logWords; // how many words of log hold entries
    u32 logOverflow;
    u32 result;
    Gen5HeadlessScenario scenario;
    u32 log[GEN5_HEADLESS_LOG_WORDS];
} Gen5Headless;

extern Gen5Headless gGen5Headless;

void Gen5Headless_Log(u32 kind, u32 id, u32 argCount, const u32 *args);
void Gen5Headless_Log0(u32 kind, u32 id);
void Gen5Headless_Log1(u32 kind, u32 id, u32 arg);
void Gen5Headless_Log2(u32 kind, u32 id, u32 arg0, u32 arg1);
// The player's next scripted choice, 0 when there are no more
u32 Gen5Headless_NextChoice(void);
// Starts the scenario's battle, once the driver has written it
void Gen5Headless_Begin(void);
// Runs the battle for a frame: TRUE once it has ended (status GEN5_HEADLESS_DONE)
BOOL Gen5Headless_Step(void);

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_GEN5_HEADLESS_H
