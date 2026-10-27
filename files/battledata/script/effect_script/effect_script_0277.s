    .include "macros/btlcmd.inc"

    .data

// EXPANDED_SPECIES: Relic Song. It may put the target to sleep; Meloetta changes form after using it
// (BattleSystem_CheckMoveFormChange).
_000:
    UpdateVar OPCODE_SET, BSCRIPT_VAR_SIDE_EFFECT_FLAGS_INDIRECT, MOVE_SIDE_EFFECT_TO_DEFENDER|MOVE_SUBSCRIPT_PTR_SLEEP
    CalcCrit 
    CalcDamage 
    End 
