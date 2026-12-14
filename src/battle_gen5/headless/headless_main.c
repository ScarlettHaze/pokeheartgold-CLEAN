// The headless battle test's battle (gen5_headless.h): makes the scenario's parties and BattleSetup, as Black 2's
// BattleSetup_SetWildNormal and BattleSetup_SetTrainer1v1Single would, and runs the battle's proc functions on it.
// headless_hg.c starts it at boot in the GEN5_HEADLESS_TEST build.

#include "types.h"
#include "battle/battle_main.h"
#include "battle/battle_result.h"
#include "constants/pokemon.h"
#include "constants/version.h"
#include "gen5_headless.h"
#include "gen5_shim.h"
#include "gfl/heap/heap.h"
#include "gfl/task/task_proc_system.h"
#include "gfl/task/task_tcb.h"
#include "gfl/text/text_string_buffer.h"
#include "gfl/text/text_message_data.h"
#include "pml/pml_species_names.h"
#include "hg_bridge.h"
#include "pml/pml_pokemon_icon.h"
#include "pml/pml_pokemon_party.h"
#include "system/battle/battle_setup.h"
#include "system/game/game_config.h"
#include "system/player/player_my_status.h"

// How many times a frame the battle's proc runs: the null view finishes everything at once
#define STEPS_PER_FRAME 64

enum {
    PHASE_INIT,
    PHASE_MAIN,
    PHASE_EXIT,
    PHASE_DONE,
};

static struct {
    BattleSetup setup;
    BattleSetupTrainer trainer;
    PlayerInfo player;
    Config config;
    GameProc proc;
    u32 phase;
    u32 state;
    TCB *vblankTcb;
    u32 vblankCount;
} sTest;

// The player's name, "TEST" (Black 2's text is Unicode)
static const u16 sPlayerName[8] = { 0x0054, 0x0045, 0x0053, 0x0054, 0xFFFF };

static void SetMonParam(PartyPkm *mon, u32 field, u32 value) {
    PokemonParty_SetParam(mon, (PkmField)field, value);
}

static PokemonParty *CreateParty(const Gen5HeadlessSide *side) {
    PokemonParty *party = PokemonParty_Create(HEAPID_USER);
    void *mon = HGBridge_MonNew(Gen5Shim_MapHeap(HEAPID_USER));
    u32 i;
    u32 j;

    for (i = 0; i < side->count && i < 6; i++) {
        const Gen5HeadlessMon *src = &side->mons[i];

        HGBridge_MonCreate(mon, src->species, src->level, 0, TRUE, src->personality, 0x12345678);
        for (j = 0; j < 6; j++) {
            SetMonParam(mon, PKM_PARAM_IV_HP + j, src->ivs[j]);
            SetMonParam(mon, PKM_PARAM_EV_HP + j, src->evs[j]);
        }
        for (j = 0; j < 4; j++) {
            PokemonParty_SetMove(mon, src->moves[j], j);
        }
        SetMonParam(mon, PKM_PARAM_ITEM, src->item);
        if (src->ability != 0) {
            SetMonParam(mon, PKM_PARAM_ABILITY, src->ability);
        }
        if (src->form != 0) {
            SetMonParam(mon, PKM_PARAM_FORM, src->form);
        }
        PokemonParty_RecalcStats(mon);
        PokemonParty_AddPkm(party, mon);
    }
    HGBridge_HeapFree(mon);
    return party;
}

#define TEXT_LOG_WORDS 8

static void LogText(u32 id, const StringBuf *stringBuffer) {
    const u16 *chars = GFL_StringBufGetStringPtr(stringBuffer);
    u32 words[TEXT_LOG_WORDS];
    u32 n = GFL_StringBufGetCharCount(stringBuffer);
    u32 i;

    if (n > TEXT_LOG_WORDS * 2) {
        n = TEXT_LOG_WORDS * 2;
    }
    for (i = 0; i < TEXT_LOG_WORDS; i++) {
        words[i] = 0;
    }
    for (i = 0; i < n; i++) {
        words[i / 2] |= (u32)chars[i] << (16 * (i % 2));
    }
    Gen5Headless_Log(GEN5_LOG_TEXT, id, (n + 1) / 2, words);
}

// Black 2's text, and HeartGold's names converted to it: the lead's species name and nickname, and the nickname again
// after a round trip back to HeartGold's characters
static void CheckText(PokemonParty *party) {
    PartyPkm *mon = PokemonParty_GetPkm(party, 0);
    StringBuf *name = GFL_MessageDataLoadStringBufferNew(g_PMLSpeciesNamesResident,
                                                         PokemonParty_GetParam(mon, PKM_PARAM_SPECIES, NULL));
    StringBuf *nickname = GFL_StringBufCreate(16, HEAPID_USER);

    LogText(GEN5_TEXT_SPECIES_NAME, name);
    PokemonParty_GetParam(mon, PKM_PARAM_NICKNAME, nickname);
    LogText(GEN5_TEXT_NICKNAME, nickname);
    PokemonParty_SetParam(mon, PKM_PARAM_NICKNAME, (u32)nickname);
    GFL_StringBufClear(nickname);
    PokemonParty_GetParam(mon, PKM_PARAM_NICKNAME, nickname);
    LogText(GEN5_TEXT_NICKNAME_REWRITTEN, nickname);
    GFL_StringBufFree(nickname);
    GFL_StringBufFree(name);
}

// What Black 2's sprite and icon code (MCSS, pml_pokemon_icon.c) reads of the lead: it goes through the boxed part
static void CheckGraphics(PokemonParty *party) {
    PartyPkm *mon = PokemonParty_GetPkm(party, 0);
    BoxPkm *box = PokemonParty_ToBoxPkm(mon);
    u32 words[6];
    BOOL wasEncrypted = PML_PkmDecrypt(box);

    words[0] = PML_PkmGetParam(box, PKM_PARAM_SPECIES, NULL);
    words[1] = PML_PkmGetParam(box, PKM_PARAM_SEX, NULL);
    words[2] = PML_PkmIsRare(box);
    PML_PkmReEncrypt(box, wasEncrypted);
    words[3] = PokemonParty_GetSex(mon);
    words[4] = PokemonIcon_GetFileOfPkm(box);
    words[5] = PokemonParty_GetIconIndex(PokemonParty_GetParam(mon, PKM_PARAM_SPECIES, NULL),
                                         PokemonParty_GetParam(mon, PKM_PARAM_FORM, NULL), words[3], FALSE);
    Gen5Headless_Log(GEN5_LOG_GRAPHICS, GEN5_GRAPHICS_LEAD, 6, words);
}

static void CountVBlank(TCB *tcb, void *data) {
    sTest.vblankCount++;
}

void Gen5Headless_Begin(void) {
    const Gen5HeadlessScenario *scenario = &gGen5Headless.scenario;
    BattleSetup *setup = &sTest.setup;
    u32 i;

    Gen5Shim_ArcInit();
    PML_PersonalInit(HEAPID_USER);
    PML_SpeciesNamesResidentInit(HEAPID_USER);
    Gen5Shim_TCBInit(HEAPID_USER);
    Gen5Shim_SeedRandom(scenario->seed);

    sTest.player.id = 0x12345678;
    sTest.player.version = VERSION_BLACK2;
    for (i = 0; i < 8; i++) {
        sTest.player.name[i] = sPlayerName[i];
    }
    // Fast text, the battle scene on, and the "set" style: no offer to switch after a faint
    sTest.config.textSpeed = 2;
    sTest.config.battleScene = TRUE;
    sTest.config.battleStyle = 1;

    setup->battleType = scenario->sides[1].trainer ? 1 : 0;
    setup->battleStyle = scenario->style;
    setup->fieldSituation.env.hour = 10;
    setup->fieldSituation.env.weather = scenario->weather;
    setup->netClientMask = 0xffff;
    setup->party[0] = CreateParty(&scenario->sides[0]);
    setup->party[1] = CreateParty(&scenario->sides[1]);
    CheckText(setup->party[0]);
    CheckGraphics(setup->party[0]);
    sTest.vblankCount = 0;
    sTest.vblankTcb = GFL_VBlankTCBAdd(CountVBlank, NULL, 0);
    setup->playerInfo[0] = &sTest.player;
    setup->config = &sTest.config;
    setup->badgeCount = 8;
    setup->result = BATTLE_RESULT_VICTORY;
    if (scenario->sides[1].trainer) {
        sTest.trainer.trainerId = 1;
        sTest.trainer.trainerClass = scenario->sides[1].trainerClass;
        sTest.trainer.aiFlags = scenario->sides[1].aiFlags;
        sTest.trainer.name = GFL_StringBufCreate(16, HEAPID_USER);
        setup->trainers[1] = &sTest.trainer;
    }
    sTest.phase = PHASE_INIT;
    sTest.state = 0;
}

BOOL Gen5Headless_Step(void) {
    u32 i;

    for (i = 0; i < STEPS_PER_FRAME; i++) {
        switch (sTest.phase) {
        case PHASE_INIT:
            if (BattleMain_ProcInit(&sTest.proc, &sTest.state, &sTest.setup, sTest.proc.work)) {
                sTest.phase = PHASE_MAIN;
                sTest.state = 0;
            }
            break;
        case PHASE_MAIN:
            if (BattleMain_ProcMain(&sTest.proc, &sTest.state, &sTest.setup, sTest.proc.work)) {
                sTest.phase = PHASE_EXIT;
                sTest.state = 0;
            }
            break;
        case PHASE_EXIT:
            if (BattleMain_ProcExit(&sTest.proc, &sTest.state, &sTest.setup, sTest.proc.work)) {
                sTest.phase = PHASE_DONE;
                GFL_TCBRemove(sTest.vblankTcb);
                Gen5Headless_Log1(GEN5_LOG_GRAPHICS, GEN5_GRAPHICS_VBLANK, sTest.vblankCount);
                Gen5Shim_TCBExit();
                gGen5Headless.result = sTest.setup.result;
                Gen5Headless_Log0(GEN5_LOG_RESULT, sTest.setup.result);
            }
            break;
        case PHASE_DONE:
            return TRUE;
        }
    }
    return FALSE;
}
