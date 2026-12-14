#ifndef POKEHEARTGOLD_BATTLE_GEN5_HG_CHARSET_H
#define POKEHEARTGOLD_BATTLE_GEN5_HG_CHARSET_H

// HeartGold's character codes and Black 2's Unicode characters (tools/bw2_port/gen_hg_charset.py)
#define HG_CHARSET_LAST_CODE 0x1E2
#define HG_CHARSET_NUM_UNICODE 480

extern const u16 gHGCharsetToUnicode[HG_CHARSET_LAST_CODE + 1];
// Pairs of a Unicode character and its HeartGold code, by the character
extern const u16 gHGCharsetFromUnicode[HG_CHARSET_NUM_UNICODE][2];

#endif // POKEHEARTGOLD_BATTLE_GEN5_HG_CHARSET_H
