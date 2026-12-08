    .include "macros/btlcmd.inc"

    .data

// GEN5_BATTLE_ITEMS: the attacker's Gem, which strengthened its move, is used up.
_000:
    PlayBattleAnimation BATTLER_CATEGORY_ATTACKER, BATTLE_ANIMATION_HELD_ITEM
    Wait 
    // The {1} strengthened {0}’s power! (a row that files/expansion_overrides.json adds)
    PrintMessage 1279, TAG_NICKNAME_ITEM, BATTLER_CATEGORY_ATTACKER, BATTLER_CATEGORY_ATTACKER
    Wait 
    WaitButtonABTime 30
    RemoveItem BATTLER_CATEGORY_ATTACKER
    End 
