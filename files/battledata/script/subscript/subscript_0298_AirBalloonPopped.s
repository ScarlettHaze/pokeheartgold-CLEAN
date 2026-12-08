    .include "macros/btlcmd.inc"

    .data

// GEN5_BATTLE_ITEMS: the defender's Air Balloon bursts when it's hit.
_000:
    // {0}’s {1} popped! (a row that files/expansion_overrides.json adds)
    PrintMessage 1276, TAG_NICKNAME_ITEM, BATTLER_CATEGORY_DEFENDER, BATTLER_CATEGORY_DEFENDER
    Wait 
    WaitButtonABTime 30
    RemoveItem BATTLER_CATEGORY_DEFENDER
    End 
