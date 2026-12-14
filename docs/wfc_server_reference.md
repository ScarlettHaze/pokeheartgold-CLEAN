# Nintendo WFC replacement: what HG/SS expects from the server

Everything below comes from this decomp (US builds, `IPKE` HeartGold and `IPGE` SoulSilver, maker code `01`).
File references point at where each fact lives so it can be re-checked.

## 1. Hostnames and ports the game uses

| Service | Host | Port / proto | Source |
|---|---|---|---|
| Connection test | `http://conntest.nintendowifi.net/` | 80 HTTP | `lib/NitroDWC/asm/dwc_lib_data.s:1098` |
| NAS (login, service locator) | `https://nas.nintendowifi.net/ac` (`nas.test.` / `nas.dev.` for dev builds) | 443 HTTPS | `dwc_lib_data.s:848,1137,1235,1626` |
| Availability check | `pokemondpds.available.gs.nintendowifi.net` (`%s.available.gs...`) | 27900 UDP | `dwc_lib_data.s:1790`, `lib/NitroDWC/src/ap_connect.c:1298` |
| GP connection manager (friends, login) | `gpcm.gs.nintendowifi.net` | 29900 TCP | `dwc_lib_data.s:2242`, `gp_connect.c:289` |
| GP search player | `gpsp.gs.nintendowifi.net` | 29901 TCP | `dwc_lib_data.s:2765`, `gp_search.c:367` |
| QR2 master (hosting / heartbeat) | `pokemondpds.master.gs.nintendowifi.net` | 27900 UDP | `dwc_lib_data.s:3307`, `query_report_init.c:12` |
| Server browser (matchmaking list) | `pokemondpds.ms<N>.gs.nintendowifi.net`, N = hash(gamename) % 20 | 28910 TCP | `dwc_lib_data.s:3617`, `sb_serverlist.c:363-377` |
| NAT negotiation | `natneg1.gs.nintendowifi.net`, `natneg2.gs.nintendowifi.net` | 27901 UDP | `dwc_lib_data.s:3280-3283`, `nat_negotiate.c:353` |
| Peerchat (Wi-Fi Plaza lobby) | `peerchat.gs.nintendowifi.net` | 6667 TCP (IRC + GameSpy crypt) | `src/lobby/lobby_chat_initialize.cpp:212` |
| Game stats (GTS, Battle Tower, Plaza web) | `http://gamestats2.gs.nintendowifi.net/` | 80 HTTP | `src/gts/gts_server.c`, `asm/nintendo_wfc_connect_data.s:224-240` |
| Global Terminal (Battle Videos, Boxes, Dress-up, rankings) | `pkgdsprod.nintendo.co.jp` | **12400 TCP, raw binary** | `asm/global_terminal_socket_data.s:35`, `src/global_terminal/global_terminal_socket.c:731` |
| Mystery Gift download (DLS) | `https://<svchost from NAS>/download` (was `dls1.nintendowifi.net`) | 443 HTTPS | `dwc_lib_data.s:1638`, `lib/NitroDWC/src/net_common.c:839` |

You redirect all of these with DNS (the usual approach is a custom primary DNS in the DS Wi-Fi settings, as AltWFC and Wiimmfi do), or by patching the strings in the ROM.

## 2. Game credentials

| What | Value | Source |
|---|---|---|
| GameSpy game name | `pokemondpds` | `src/wifi_connection.c:243` |
| GameSpy secret key | `1vTlwb` | same |
| GameSpy product ID | `0x29E7` (10727) | same |
| Wi-Fi Plaza lobby game name / key | `pokemonplatds` / `IIup73` | `src/wifi_plaza/wifi_plaza_lobby_client.c:169` |
| Plaza web key string (`StatsUpload_Start`) | `uLMOGEiiJogofchScpXb000244fd00006015100000005b440e7epokemondpds` | `lib/NitroDWC/asm/dwc_lobby_chat_data.s:643` |
| Game stats hash salt | `sAdeqWo3voLeC5r16DYv` | `src/game_stats_request.c` (`GameStats_ResponseCallback`) |
| Mystery Gift DLS gamecd / password | `IPGE` / `K5WfPEw9T3cvqzHa` (the same for both versions) | `src/application/main_menu/mystery_gift_wfc.c:219`, `asm/main_menu_data.s:510-515` |
| Global Terminal SVCLOC service | `0000` (the game passes `""`, DWC substitutes `0000`) | `net_common.c:659-660` |
| DLS SVCLOC service | `9000` | `net_common.c:839` |

The Plaza key string decodes (`src/stats_upload.c:StatsUpload_Start`) as:
secret `uLMOGEiiJogofchScpXb`, LCG multiplier `0x000244fd`, increment `0x00006015`, modulus `0x10000000`,
checksum key `0x5b440e7e`, game name `pokemondpds`.

## 3. NAS (`nas.nintendowifi.net/ac`)

The client sends an HTTPS POST with `application/x-www-form-urlencoded` content. **Every value is Base64-encoded**,
with the alphabet `A-Z a-z 0-9 . -` and `*` as padding (`dwc_lib_data.s:1269`).
Headers: `User-Agent: Nitro WiFi SDK/<maj>.<min>`, `HTTP_X_GAMECD: <gamecd>`.
Builder: `lib/NitroDWC/src/auth_request.c:286-471`.

Request fields:
- `action`: `acctcreate`, `login` or `SVCLOC`
- `gsbrcd` (login), `iswfc=Y`, `ingamesn` (UTF-16LE player name)
- `sdkver`, `userid` (`%013llu`), `passwd` (`%03u`), `bssid`, `apinfo` (`%02d:0000000-00`), `gamecd`, `makercd`,
  `unitcd`, `macadr`, `lang`, `birth`, `devtime` (`%02d%02d%02d%02d%02d%02d`), `devname` (UTF-16), `ssid` (optional)
- SVCLOC also sends `svc` (`0000` or `9000`)

The response is form-encoded with Base64 values, plus the `Date` header. The client reads:
- all actions: `returncd` (`001` login OK, `002` account created); the HTTP status must be 200
- login: `token` (≤300 chars), `locator`, `challenge` (8 chars), `datetime` (`YYYYMMDDhhmmss`) (`auth_request.c:244-273`)
- SVCLOC: `statusdata`, `svchost`, `servicetoken` (`dwc_lib_data.s:1244-1262`)

### HTTPS and the certificate check

The SDK carries its own root list, including `Nintendo CA` (`dwc_lib_data.s:1282-1597`), so a plain modern certificate
won't validate. Your two options are:
1. Patch the NAS URL in the ROM to `http://` or to your own host (easy, since you control this decomp: edit the
   strings in `lib/NitroDWC/asm/dwc_lib_data.s` and `src/application/main_menu/...`).
2. For unmodified carts, use the known DS SSL weakness (the client doesn't check the intermediate's CA flag) with a
   certificate chained off a leaked Nintendo client certificate. That is what AltWFC and Wiimmfi do; reuse their setup.

`conntest.nintendowifi.net` must return HTTP 200, and the body should be the original page, which contains `HTML`
(`auth_netcheck.c`). A 302 or Wayport body is treated as a hotspot login page.

## 4. GameSpy layer

This is the standard GameSpy protocol set: GP (`\login\`, `\challenge\`, `\authtoken\`, `\response\`, `\productid\`,
`\gamename\`, `\namespaceid\`, `\bm\`, `\ka\`, `\status\`, … in `dwc_lib_data.s:1948-2345`), QR2, the server browser
(SBv2 encryption, keyed with `1vTlwb`), NatNeg and Peerchat (`CRYPT des <ver> pokemonplatds`, `src/chat/chat_main.c:301`).
GPCM login uses the NAS `token` as `\authtoken\`, and the response proof uses the NAS `challenge`.

There's nothing HG/SS-specific to invent here. Open implementations (AltWFC/dwc_network_server_emulator) already
handle `pokemondpds`; add the name and key to their game list if they're missing.
The friend roster is 32 entries (`wifi_connection.c:243`).

## 5. Game stats HTTP protocol (GTS, Battle Tower, Wii message profile)

Client: `src/game_stats_request.c`. Each call makes **two HTTP GETs** to the same URL:

1. `GET <url>?pid=<profileId>`: the server replies with **exactly 32 characters** of challenge text. Any other length
   aborts the call.
2. `GET <url>?pid=<pid>&hash=<sha1hex>&data=<payload>`
   - `hash` = lowercase hex `SHA1("sAdeqWo3voLeC5r16DYv" + challenge)`
   - `data` = URL-safe Base64 (`-`, `_`, `=` padding; `gpB64ExtraChars2`, `dwc_lib_rodata.s:862`) of:
     ```
     u32 BE  checksum ^ 0x4A3B2C1D      // checksum = sum of the 4 pid bytes + sum of the payload bytes
     u8[4]   pid bytes (LSB first) XOR rng
     u8[n]   payload XOR rng
     rng: state = checksum | (checksum << 16); next: state = (state*0x45 + 0x1111) & 0x7FFFFFFF; byte = (state >> 16) & 0xFF
     ```
   - The response is **raw binary, not encoded**. Error strings are exactly 22 bytes, for example `error: check sum      `,
     `error: pid            `, `error: data length    `, `error: token not found`, `error: token expired  `,
     `error: incorrect hash `.

A server can skip checking the hash, but it must still send a 32-char challenge and return correctly sized bodies.

### GTS: `/pokemondpds/worldexchange/*.asp` (`src/gts/gts_server.c`, `include/gts/gts_internal.h`)

The record is `GtsRecord`, **0x124 bytes**: an encrypted 236-byte `Pokemon`, a species/gender/level summary, the
wanted species/gender/level range, trainer name/ID/country/city/class/version/language, `exchangeId` and `isTraded`.

| Endpoint | Request payload | Success response | Short-code responses (2 bytes, first byte) |
|---|---|---|---|
| `info.asp` | none | `01` ok | `06`, `07` = other states, `0E` |
| `common/setProfile.asp` | `WifiServerProfile` (`include/save_wii_message.h`) | 8 bytes: `[0]` 0 accepted, 1/2 error; `[1]` 0 fine, 1-3 error (`src/gts/gts_connection.c:623`) | |
| `post.asp` | GtsRecord (0x124) | `01` | `02` `03` `07` `08`-`0D` `0E` |
| `post_finish.asp` | 8-byte friend key | `01` | `02` `03` `05` `0E` |
| `get.asp` | none | 0x124 record (yours) | `03` `05` `0E` |
| `result.asp` | none | 0x124 = traded record, or `04` = still waiting | `03` `05` `0E` |
| `delete.asp` | none | `01` | `03` `05` `0E` |
| `return.asp` | none | `01` | `02` `03` `05` `0E` |
| `search.asp` | 7 bytes (species u16, gender, minLv, maxLv, ?, count) or 8 (extended) | N × 0x124, or empty | |
| `exchange.asp` | your GtsRecord + u32 exchangeId | the 0x124 record you receive | `02` `08`-`0D` `0E` |
| `exchange_finish.asp` | 8-byte friend key | `01` | `02` `0E` |

Code `0E` means "server error / maintenance". Codes `08`-`0D` are the specific refusals (unrecognised or illegal Pokémon,
etc.) mapped in `GtsServer_Update`.

### Battle Tower: `/pokemondpds/battletower/*.asp` (`src/nintendo_wfc_connect.c:503-575`)

| Endpoint | Request | Response |
|---|---|---|
| `info.asp` | none | 2 bytes, status `01` OK (`enum NintendoWfcServerStatus`) |
| `roomnum.asp` | 1 byte: rank-1 | 2 bytes: room count |
| `download.asp` | 2 bytes: rank-1, room-1 | **0xA38 bytes**: the room's 7 trainers + leaders |
| `upload.asp` | 239 bytes: `FrontierWifiUploadRecord` (0xE4), then rank-1, room-1, winCount, 8-byte friend key | 2 bytes status |

### Wi-Fi Plaza web: `http://gamestats2.gs.nintendowifi.net/pokemondpds/web/enc/lobby/*.asp`

These are `getVIP`, `getSchedule`, `checkProfile`, `getQuestionnaire` and `submitQuestionnaire` (`dwc_lobby_chat_data.s:624-639`).
They use the **other** stats client (`src/stats_upload.c`), which has its own encoding:
- URL `%s%s%s?pid=%d&hash=%s&data=` (server + `pokemondpds` + page)
- the payload is prefixed with `{pid, size}`, obfuscated with the LCG from the key string (mul `0x244fd`, inc `0x6015`, mod `0x10000000`),
  checksummed with `0x5b440e7e` and Base64'd
- **responses must end with 40 hex chars**: `SHA1(secret + base64(body) + secret)`, secret `uLMOGEiiJogofchScpXb`
  (`StatsUpload_CheckResponseHash`). Without a valid hash the game rejects the reply.

## 6. Global Terminal socket protocol (`pkgdsprod.nintendo.co.jp:12400`)

Source: `src/global_terminal/global_terminal_socket.c`, `include/global_terminal/global_terminal_net.h`.

- One TCP connection per request. Before connecting, the client fetches a NAS SVCLOC token (service `0000`).
- Request layout (little-endian):
  ```
  0x000 u32 totalSize                 // whole packet, plain
  0x004 u16 command, u16 0            // \
  0x008 GlobalTerminalNetLogin        //  | XOR-encoded
        u32 dwcProfileId, u8 gameVersion, u8 2, u8 token[0x132] //  |
  0x140 payload                       // /
  ```
- Encoding (for responses too, everything after the first 4 bytes): `out[0] = in[0]`, and for `i > 0`
  `out[i] = in[i] ^ cipher[(in[0] + i + len) & 0xFF]`, using the 256-byte table `sGlobalTerminalSocketCipher` in
  `asm/global_terminal_socket_data.s`.
- Response: `u32 totalSize`, then an encoded body whose first u16 is the result code (0 = OK, `GlobalTerminalNet_Check*Result`).

| Cmd | Meaning | Request payload | Response buffer (incl. 8-byte header) |
|---|---|---|---|
| 20000 | Dress-up upload | `GlobalTerminalNetDressUpUpload` | 8 + 8 |
| 20001 | Dress-up download | `{u16 0,u16 0,u64 id}` | 0x93C + 8 |
| 21000 | Box upload | `{int tray, GlobalTerminalNetBoxUpload}` | 8 + 8 |
| 21001 | Box download | `{u16,u16,u64 id}` | 0x2B74 + 8 |
| 22000 | Rankings header | none | 4 + 8 |
| 22001 | Rankings | `GlobalTerminalNetRankingsRequest` | 0x630 + 8 |
| 23000 | Battle Video upload | 7500 bytes | 8 + 8 (video number) |
| 23001 | Battle Video search (kind 0 search / 1 newest / 2 top) | 0x1C bytes | 0x1C24 + 8 |
| 23002 | Battle Video download | `{u64 id, int}` | 0x1D58 + 8 |
| 23003 | Report video saved | `{u64 id}` | 0 + 8 |

The structs are in `include/global_terminal/global_terminal_net.h`. The video, box and dress-up forms carry a CRC16 field
(`GlobalTerminalNet_SealBoxData` etc.) that the client fills in. The server can store blobs as-is.

## 7. Mystery Gift over WFC (DLS)

`src/application/main_menu/mystery_gift_wfc.c` calls `DWC_NdInitAsync` (gamecd `IPGE`, password `K5WfPEw9T3cvqzHa`),
then `GetFileListNum`, `GetFileList(0..10)` and `GetFile`. These are POSTs to `https://<svchost>/download` using the SVCLOC
`9000` token, in the standard DLS form (`action=count|list|contents`, `gamecd`, `passwd`, `token`, `attr1-3`, `offset`,
`num`, `contents`). The file must fit in 0x1000 bytes (`wfcRecvBuffer`) and holds a Wonder Card header + card.
The Nd engine itself isn't decompiled here, so check field names against AltWFC's `dls1` implementation.

## 8. Things to verify / not covered by the decomp

- The exact SBv2 and Peerchat crypto and the GP password hashing live in GameSpy code. Large parts are decompiled
  (`lib/NitroDWC/src/sb_*.c`, `src/chat/`), but reuse a tested implementation rather than re-deriving them.
- The Battle Tower download layout (0xA38) is `BattleRoomDownloadData`; build test data from a real upload.
- Several GTS fields (`unk_0F7`, search byte 5) are still unnamed.

## Fastest route

Fork an existing open WFC emulator (AltWFC's `dwc_network_server_emulator` already does NAS, GP, QR2, SB, NatNeg and
GTS for Gen 4), point DNS at it, and add from this decomp what it lacks: Battle Tower, Plaza web (with the response hash),
and the Global Terminal port-12400 server.
