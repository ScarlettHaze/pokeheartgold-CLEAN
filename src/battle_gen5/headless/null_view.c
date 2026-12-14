// GEN5 PORT: the battle screen with nothing on it, for the headless battle test (stage 2) until BW2's own screen comes
// in stage 3. Every animation is done at once; every message, and what the screen would have shown of the battle, goes
// to the test's log (gen5_headless.h); the player's choices come from the test's script.

#include "types.h"
#include "battle/battle_action.h"
#include "battle/battle_main.h"
#include "battle/battle_pokemon_param.h"
#include "battle/battle_pokestar_cutin.h"
#include "battle/battle_string.h"
#include "battle/select/select_pokemon_select.h"
#include "battle/view/view_core.h"
#include "battle/view/view_multi_cell_sprite.h"
#include "gen5_headless.h"
#include "gfl/heap/heap.h"
#include "move_effect/move_effect_battle_view_effect.h"

// What BattleViewCore_Create gives the client
typedef struct {
    BattleMainModule *mainModule;
    BattleClient *client;
    BattlePokemonCon *pokemonCon;
    BattleMon *mon;
    BattleAction *action;
    // The choice being acted on, and the command it chose
    u32 choice;
    u32 command;
} NullView;

// How many arguments of a message the log keeps: the server sends a message with as many as its text needs, and the
// rest of the buffer holds what earlier commands left
#define LOGGED_MESSAGE_ARGS 3

static void LogStringParam(const BattleViewStringParam *param) {
    u32 args[1 + LOGGED_MESSAGE_ARGS];
    u32 i;
    u32 count = param->count < LOGGED_MESSAGE_ARGS ? param->count : LOGGED_MESSAGE_ARGS;

    args[0] = param->type;
    for (i = 0; i < count; i++) {
        args[1 + i] = param->args[i];
    }
    Gen5Headless_Log(GEN5_LOG_MESSAGE, param->message, 1 + count, args);
}

static void LogMessageArgs(u32 kind, u16 message, const u32 *args) {
    if (args == NULL) {
        Gen5Headless_Log0(kind, message);
    } else {
        Gen5Headless_Log(kind, message, LOGGED_MESSAGE_ARGS, args);
    }
}

// The party slot a switch sends in when the script does not say: the first Pokémon not out and not fainted
static u32 FirstSwitchableSlot(const BattleViewPokemonListCommand *cmd) {
    u32 i;
    u32 count = GetNumberMonsInParty(cmd->party);

    for (i = 0; i < count; i++) {
        BattleMon *mon = BattleParty_GetMon(cmd->party, i);
        if (cmd->slotState[i] != 2 && mon != NULL && !IsFainted(mon)) {
            return i;
        }
    }
    return 0;
}

void BattleClientCommand_ForceQuitInputNotify(BattleViewCore *core) {
    // nothing to show
}

BOOL BattleClientCommand_ForceQuitInputWait(BattleViewCore *core) {
    return TRUE;
}

void BattleClientCommand_QuitPokemonSelect(BattleViewCore *core) {
    // nothing to show
}

void BattleClientCommand_StartItemSelect(BattleViewCore *core, u32 mode, u8 shooterEnergy, u8 shooterSpent, u8 canUseItems, u8 targetHiding) {
    // nothing to show
}

void BattleClientCommand_StartMoveInfoView(BattleViewCore *core, u8 partyIndex, u8 slot) {
    // nothing to show
}

void BattleClientCommand_StartPokemonList(BattleViewCore *core, const BattleViewPokemonListCommand *cmd, s32 partyIndex, u16 move, BattleViewPokemonSelectParam *select) {
    NullView *view = (NullView *)core;
    u32 choice = view->choice;
    u32 slot;

    // The choice that chose to switch, or the next one when the battle asks (after a faint)
    if (choice >> 16 != GEN5_CHOICE_SWITCH) {
        choice = Gen5Headless_NextChoice();
    }
    view->choice = 0;
    slot = choice >> 16 == GEN5_CHOICE_SWITCH ? (u16)choice : FirstSwitchableSlot(cmd);
    select->selecting = FALSE;
    PokemonSelect_Push(select, 0, slot);
}

BOOL BattleClientCommand_WaitPokemonSelect(BattleViewCore *core) {
    return TRUE;
}

void BattleString_FormatMovieScriptMessage(StringBuf *stringBuffer, u32 message) {
    // nothing to show
}

void BattleString_SetStudioWords(void) {
    // nothing to show
}

u32 BattleViewCore_CheckRecorderInput(BattleViewCore *core) {
    return 0;
}

void BattleViewCore_CopyMessageString(BattleViewCore *core, const StringBuf *src) {
    // nothing to show
}

BattleViewCore * BattleViewCore_Create(BattleMainModule *mainModule, BattleClient *client, BattlePokemonCon *pokemonCon, u32 commCompetitor, HeapID heapId) {
    NullView *core = GFL_HeapAllocate(heapId, sizeof(NullView), TRUE, __FILE__, __LINE__);

    core->mainModule = mainModule;
    core->client = client;
    core->pokemonCon = pokemonCon;
    return (BattleViewCore *)core;
}

void BattleViewCore_Delete(BattleViewCore *viewCore) {
    GFL_HeapFree(viewCore);
}

void BattleViewCore_EndWaitMessage(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_ExitSystem(void) {
    // nothing to show
}

u8 BattleViewCore_GetItemCost(BattleViewCore *core) {
    return 0;
}

// The bag: the item choice that chose it, or none (back to the commands, which take the next choice)
u16 BattleViewCore_GetSelectedItem(BattleViewCore *core) {
    NullView *view = (NullView *)core;

    return view->choice >> 16 == GEN5_CHOICE_ITEM ? GEN5_CHOICE_ITEM_ID((u16)view->choice) : 0;
}

u8 BattleViewCore_GetSelectedMoveSlot(BattleViewCore *core) {
    return 0;
}

u8 BattleViewCore_GetSelectedPartyIndex(BattleViewCore *core) {
    NullView *view = (NullView *)core;

    return view->choice >> 16 == GEN5_CHOICE_ITEM ? GEN5_CHOICE_ITEM_TARGET((u16)view->choice) : 0;
}

u32 BattleViewCore_GetTypeMask(BattleViewCore *core) {
    return 0;
}

void BattleViewCore_HideAbilityWindow(BattleViewCore *core, u8 pos) {
    // nothing to show
}

void BattleViewCore_HideRotationScreen(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_InitSystem(HeapID heapId) {
    // nothing to show
}

BOOL BattleViewCore_IsCellActorPopupShowing(BattleViewCore *core) {
    return FALSE;
}

BOOL BattleViewCore_IsMessageJustDone(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_IsScreenIdle(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_IsWaitMessageDone(BattleViewCore *core) {
    return TRUE;
}

void BattleViewCore_MakeMessage(BattleViewCore *core, const BattleViewStringParam *param) {
    LogStringParam(param);
}

BOOL BattleViewCore_PollRotationInput(BattleViewCore *core, u8 *out) {
    *out = 0;
    return TRUE;
}

BOOL BattleViewCore_PollYesNumber(BattleViewCore *core, u32 *answer) {
    u32 choice = Gen5Headless_NextChoice();

    *answer = choice >> 16 == GEN5_CHOICE_YES ? 0 : 1;
    return TRUE;
}

void BattleViewCore_PrintMessage(BattleViewCore *core, const BattleViewStringParam *param) {
    LogStringParam(param);
}

void BattleViewCore_QuitItemSelect(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_QuitScenario(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_ResetGraphics(HeapID heapId) {
    // nothing to show
}

void BattleViewCore_ResetScreen(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_ResetScreenIfShown(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_ResumeMoveSelect(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_SaveBagCursor(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_SetCellActorGauge(BattleViewCore *core, u32 count, u32 pos) {
    // nothing to show
}

void BattleViewCore_SetChoiceString(BattleViewCore *core, u32 index, StringBuf *value) {
    // nothing to show
}

void BattleViewCore_SetMonVisible(BattleViewCore *core, u8 pos, u32 visible) {
    // nothing to show
}

void BattleViewCore_SetTypeIconVisible(BattleViewCore *core, u32 visible, u32 index, u32 sequence) {
    // nothing to show
}

void BattleViewCore_SetupChoice(BattleViewCore *core, u32 count, u32 *result) {
    *result = 0;
}

void BattleViewCore_ShowAbilityWindow(BattleViewCore *core, u8 pos, BOOL flash) {
    Gen5Headless_Log0(GEN5_LOG_ABILITY, pos);
}

void BattleViewCore_ShowCellActorPopup(BattleViewCore *core, u32 number) {
    // nothing to show
}

void BattleViewCore_ShowRecorderChapter(BattleViewCore *core, u16 chapter, u16 targetChapter) {
    // nothing to show
}

void BattleViewCore_ShowRecorderMessage(BattleViewCore *core, u32 chapter, u32 mode) {
    // nothing to show
}

void BattleViewCore_ShowRecorderSkipping(BattleViewCore *core, u16 chapter) {
    // nothing to show
}

void BattleViewCore_ShowRotationScreen(BattleViewCore *core, u8 dir) {
    // nothing to show
}

void BattleViewCore_ShowYesNumber(BattleViewCore *core, const BattleViewStringParam *yes, const BattleViewStringParam *no, u32 canCancel) {
    // nothing to show
}

void BattleViewCore_StartAtkDefEffect(BattleViewCore *core, u32 atkPosition, u32 defPosition, u16 effect) {
    // nothing to show
}

void BattleViewCore_StartChoice(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_StartCloseLevelUpWindow(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_StartCommand(BattleViewCore *core, u32 cmd) {
    // nothing to show
}

void BattleViewCore_StartCommandSelect(BattleViewCore *core, BattleMon *mon, u32 laterMon, BattleAction *action) {
    NullView *view = (NullView *)core;
    u32 choice = Gen5Headless_NextChoice();

    view->action = action;
    view->mon = mon;
    switch (choice >> 16) {
    case GEN5_CHOICE_SWITCH:
        view->command = BATTLE_VIEW_COMMAND_POKEMON;
        break;
    case GEN5_CHOICE_RUN:
        view->command = BATTLE_VIEW_COMMAND_RUN;
        break;
    case GEN5_CHOICE_ITEM:
        view->command = BATTLE_VIEW_COMMAND_BAG;
        break;
    default:
        view->command = BATTLE_VIEW_COMMAND_FIGHT;
        break;
    }
    view->choice = choice;
}

void BattleViewCore_StartDamage(BattleViewCore *core, u16 move, u8 pos, u8 type) {
    Gen5Headless_Log2(GEN5_LOG_DAMAGE, move, pos, type);
}

void BattleViewCore_StartDamageEffect(BattleViewCore *core, u16 move, u8 pos, u32 type) {
    // nothing to show
}

void BattleViewCore_StartFadeIn(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_StartFadeOut(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_StartFaint(BattleViewCore *core, u8 pos) {
    Gen5Headless_Log0(GEN5_LOG_FAINT, pos);
}

void BattleViewCore_StartForgetMoveSelect(BattleViewCore *core, u8 partyIndex, u16 move) {
    // nothing to show
}

void BattleViewCore_StartFormChange(BattleViewCore *core, u32 pos) {
    // nothing to show
}

void BattleViewCore_StartGaugeHP(BattleViewCore *core, u8 pos) {
    NullView *view = (NullView *)core;
    BattleMon *mon = PokemonCon_GetPositionMon(view->pokemonCon, pos);

    Gen5Headless_Log1(GEN5_LOG_HP, pos, mon != NULL ? mon->core.hp : 0xffff);
}

void BattleViewCore_StartHideMessageWindow(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_StartIllusionBreak(BattleViewCore *core, u8 pos, u32 skip) {
    // nothing to show
}

void BattleViewCore_StartLevelUpStats(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_StartLevelUpWindow(BattleViewCore *core, BattleMon *mon, const BattleMonLevelUp *levelUp) {
    // nothing to show
}

void BattleViewCore_StartMadeMessage(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_StartMessage(BattleViewCore *core, const BattleViewStringParam *param) {
    LogStringParam(param);
}

void BattleViewCore_StartMessageCallback(BattleViewCore *core, const BattleViewStringParam *param, BattleViewMessageCallback callback) {
    LogStringParam(param);
}

void BattleViewCore_StartMessageMove(BattleViewCore *core, u8 monId, u16 move) {
    Gen5Headless_Log1(GEN5_LOG_MESSAGE_MOVE, move, monId);
}

void BattleViewCore_StartMessageSet(BattleViewCore *core, u16 message, const u32 *args) {
    LogMessageArgs(GEN5_LOG_MESSAGE_SET, message, args);
}

void BattleViewCore_StartMessageStd(BattleViewCore *core, u16 message, const u32 *args) {
    LogMessageArgs(GEN5_LOG_MESSAGE_STD, message, args);
}

BOOL BattleViewCore_StartMessageTrainer(BattleViewCore *core, u32 trainerId, u32 messageId) {
    Gen5Headless_Log1(GEN5_LOG_TRAINER_MESSAGE, trainerId, messageId);
    return TRUE;
}

void BattleViewCore_StartMoveEffect(BattleViewCore *core, u8 attackerPosition, u8 targetPosition, u16 move, s32 moveTarget, u32 variant, u8 effectParam2) {
    Gen5Headless_Log2(GEN5_LOG_MOVE_EFFECT, move, attackerPosition, targetPosition);
}

void BattleViewCore_StartMoveSelect(BattleViewCore *core, BattleMon *mon, BattleAction *action) {
    NullView *view = (NullView *)core;
    u32 param = (u16)view->choice;
    u32 slot = param & 0xf;

    if (view->choice >> 16 != GEN5_CHOICE_FIGHT || slot >= GetBattleMonMoveCount(mon)) {
        slot = 0;
    }
    BattleAction_SetFightParam(action, MoveGetID(mon, slot), param >> 4);
}

void BattleViewCore_StartMultiDamage(BattleViewCore *core, u16 count, u32 type, const u8 *monIds, u16 move) {
    u32 i;

    for (i = 0; i < count; i++) {
        Gen5Headless_Log2(GEN5_LOG_DAMAGE, move, monIds[i], type);
    }
}

void BattleViewCore_StartPositionEffect(BattleViewCore *core, u32 pos, u16 effect) {
    // nothing to show
}

void BattleViewCore_StartRankDownEffect(BattleViewCore *core, u32 pos) {
    Gen5Headless_Log0(GEN5_LOG_STAT_DOWN, pos);
}

void BattleViewCore_StartRankUpEffect(BattleViewCore *core, u32 pos) {
    Gen5Headless_Log0(GEN5_LOG_STAT_UP, pos);
}

void BattleViewCore_StartRotation(BattleViewCore *core, u8 clientId, u8 dir) {
    // nothing to show
}

void BattleViewCore_StartRotationSelect(BattleViewCore *core, BattleViewSelectTargetParam *param, BattleAction *action) {
    BattleAction_SetFightParam(action, MoveGetID(param->mons[0].mon, 0), 0);
}

void BattleViewCore_StartScenario(BattleViewCore *core, u32 scene) {
    // nothing to show
}

void BattleViewCore_StartShowMon(BattleViewCore *core, u8 pos) {
    // nothing to show
}

void BattleViewCore_StartSwapPokemon(BattleViewCore *core, u8 clientId, u8 viewPosition1, u8 viewPosition2, u8 slot1, u8 slot2) {
    // nothing to show
}

void BattleViewCore_StartSwitchIn(BattleViewCore *core, u8 pos, u8 clientId, u8 slot) {
    NullView *view = (NullView *)core;
    BattleMon *mon = PokemonCon_GetPositionMon(view->pokemonCon, pos);
    u32 args[3];

    args[0] = clientId;
    args[1] = slot;
    args[2] = mon != NULL ? GetMonID(mon) : 0xff;
    Gen5Headless_Log(GEN5_LOG_SWITCH_IN, pos, 3, args);
}

void BattleViewCore_StartSwitchOut(BattleViewCore *core, u8 pos, u16 effect) {
    Gen5Headless_Log0(GEN5_LOG_SWITCH_OUT, pos);
}

void BattleViewCore_StartTargetSelect(BattleViewCore *core, BattleMon *mon, BattleAction *action) {
    // The target came with the move (BattleViewCore_StartMoveSelect)
}

void BattleViewCore_StartTransform(BattleViewCore *core, u32 pos, u32 targetPosition) {
    // nothing to show
}

void BattleViewCore_StartTypeIconAnim(BattleViewCore *core, u32 index) {
    // nothing to show
}

void BattleViewCore_StartUseItemEffect(BattleViewCore *core, u8 pos) {
    // nothing to show
}

void BattleViewCore_StartWaitMessage(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_StopCommandSelect(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_StopMoveSelect(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_StopTargetSelect(BattleViewCore *core) {
    // nothing to show
}

void BattleViewCore_Update(BattleViewCore *viewCore) {
    // nothing to show
}

void BattleViewCore_UpdateAbilityWindow(BattleViewCore *core, u8 pos) {
    // nothing to show
}

BOOL BattleViewCore_WaitAtkDefEffect(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitChoice(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitCloseLevelUpWindow(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitCommand(BattleViewCore *core) {
    return TRUE;
}

u32 BattleViewCore_WaitCommandSelect(BattleViewCore *core) {
    return ((NullView *)core)->command;
}

BOOL BattleViewCore_WaitDamage(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitDamageEffect(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitFadeIn(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitFadeOut(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitFaint(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitForgetMoveSelect(BattleViewCore *core, u8 *slot) {
    u32 choice = Gen5Headless_NextChoice();

    *slot = choice >> 16 == GEN5_CHOICE_FORGET_MOVE ? (u8)choice : 4;
    return TRUE;
}

BOOL BattleViewCore_WaitFormChange(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitGaugeHP(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitHideAbilityWindow(BattleViewCore *core, u8 pos) {
    return TRUE;
}

BOOL BattleViewCore_WaitHideMessageWindow(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitIllusionBreak(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitItemSelect(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitLevelUpStats(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitLevelUpWindow(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitMessage(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitMoveEffect(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitMoveSelect(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitMultiDamage(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitPositionEffect(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitRankEffect(BattleViewCore *core, u32 pos) {
    return TRUE;
}

BOOL BattleViewCore_WaitRotation(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitScenario(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitShowAbilityWindow(BattleViewCore *core, u8 pos) {
    return TRUE;
}

BOOL BattleViewCore_WaitShowMon(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitSwapPokemon(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitSwitchIn(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitSwitchOut(BattleViewCore *core) {
    return TRUE;
}

u32 BattleViewCore_WaitTargetSelect(BattleViewCore *core) {
    return BATTLE_VIEW_TARGET_SELECT_CHOSEN;
}

BOOL BattleViewCore_WaitTransform(BattleViewCore *core) {
    return TRUE;
}

BOOL BattleViewCore_WaitUpdateAbilityWindow(BattleViewCore *core, u8 pos) {
    return TRUE;
}

BOOL BattleViewCore_WaitUseItemEffect(BattleViewCore *core, u8 pos) {
    return TRUE;
}

void BattleViewEffect_CalculationGaugeExp(u32 viewPosition, s32 exp, BattleMon *mon) {
    // nothing to show
}

void BattleViewEffect_CalculationGaugeExpLevelUp(u32 viewPosition, BattleMon *mon) {
    // nothing to show
}

BOOL BattleViewEffect_CheckExecuteGauge(void) {
    return FALSE;
}

BOOL BattleViewEffect_CheckGaugeExist(u32 viewPosition) {
    return FALSE;
}

void BattleViewEffect_CreateTimer(u16 gameLimitTime, u16 commandLimitTime) {
    // nothing to show
}

u32 BattleViewEffect_GetAbility(u8 viewPosition) {
    // What the screen shows of the Pokémon's ability: nothing, with no screen
    return 0;
}

BattleViewMultiCellSprite * BattleViewEffect_GetMultiCellSprite(void) {
    return NULL;
}

BattleViewEffect * BattleViewEffect_GetWork(void) {
    return NULL;
}

BOOL BattleViewEffect_IsBusy(void) {
    return FALSE;
}

BOOL BattleViewEffect_IsPaletteFading(u32 target) {
    return FALSE;
}

BOOL BattleViewEffect_IsPinchBgm(void) {
    return FALSE;
}

BOOL BattleViewEffect_IsTimeUp(int which) {
    return FALSE;
}

void BattleViewEffect_PlayBgm(u32 bgm) {
    // nothing to show
}

void BattleViewEffect_PlayBgmNoPinch(u32 bgm) {
    // nothing to show
}

void BattleViewEffect_ReleaseVoices(void) {
    // nothing to show
}

void BattleViewEffect_ReloadField(s32 fieldParam) {
    // nothing to show
}

void BattleViewEffect_ReserveBgm(u32 bgm) {
    // nothing to show
}

void BattleViewEffect_Resume(void) {
    // nothing to show
}

void BattleViewEffect_SetGaugeStatus(u32 status, u8 pos) {
    // nothing to show
}

void BattleViewEffect_SetMuteSE(u32 mute) {
    // nothing to show
}

void BattleViewEffect_SetTimerVisible(int which, BOOL visible, BOOL restart) {
    // nothing to show
}

void BattleViewEffect_SetTrainer(s32 trainerType, BattleViewMultiCellSpritePosition pos, fx32 x, fx32 y, fx32 z) {
    // nothing to show
}

void BattleViewEffect_SetVanish(u32 target, BOOL hide) {
    // nothing to show
}

void BattleViewEffect_Start(u32 effectNumber) {
    // nothing to show
}

void BattleViewEffect_StartBallThrow(u8 pos, u16 itemNumber, u8 shakes, u32 caught, u32 critical) {
    // nothing to show
}

void BattleViewEffect_StartEffect23D(u8 pos, u16 itemNumber) {
    // nothing to show
}

void BattleViewEffect_StartEffect26E(u8 pos) {
    // nothing to show
}

void BattleViewEffect_StartEffect26F(u8 pos) {
    // nothing to show
}

void BattleViewEffect_StartPaletteFade(u32 target, u8 evy, u8 targetEvy, u8 wait, u16 color) {
    // nothing to show
}

BOOL BattleViewMultiCellSprite_SetAnimation(BattleViewMultiCellSprite *work, int pos, int anim) {
    return FALSE;
}

void BattleView_StringParam_AddArg(BattleViewStringParam *param, u32 arg) {
    u8 count = param->count;

    if (count < 9) {
        param->count = count + 1;
        param->args[count] = arg;
    }
}

void BattleView_StringParam_SetWait(BattleViewStringParam *param, u8 mode) {
    param->mode = mode;
}

void BattleView_StringParam_Setup(BattleViewStringParam *param, u32 type, u16 message) {
    u32 i;

    for (i = 0; i < 9; i++) {
        param->args[i] = 0;
    }
    param->count = 0;
    param->message = message;
    param->type = type;
    param->mode = 0x50;
}

PokestarCutin * PokestarCutin_Create(HeapID heapId) {
    return NULL;
}

void PokestarCutin_Delete(PokestarCutin *cutin) {
    // nothing to show
}

BOOL PokestarCutin_HasCutin(const BattleScriptedRules *rules, s8 scene, u8 result, u32 unused) {
    return FALSE;
}

BOOL PokestarCutin_IsDone(PokestarCutin *cutin) {
    return TRUE;
}

void PokestarCutin_Main(PokestarCutin *cutin) {
    // nothing to show
}

void PokestarCutin_SetViewCore(PokestarCutin *cutin, BattleViewCore *viewCore) {
    // nothing to show
}

void PokestarCutin_Start(PokestarCutin *cutin, const BattleScriptedRules *rules, s8 scene, u16 choice, u32 gender) {
    // nothing to show
}

