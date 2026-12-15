# WFC server for Pokémon HeartGold / SoulSilver

A Nintendo Wi-Fi Connection replacement in pure Python (3.9+, standard library only) with an HTML admin
panel. Every protocol was taken from this decomp; `docs/wfc_server_reference.md` lists the source of each
detail.

| Service | Port | What it does in the game |
|---|---|---|
| HTTP: NAS `/ac` | 80 | Wi-Fi login, account creation, service locator |
| HTTP: conntest | 80 | connection test |
| HTTP: gamestats2 | 80 | GTS, Battle Tower Wi-Fi rooms, `setProfile`, Wi-Fi Plaza web pages |
| HTTP: DLS `/download` | 80 | Mystery Gift over Wi-Fi |
| GPCM / GPSP | 29900 / 29901 | Friend roster, presence, buddy messages |
| QR2 master | 27900/udp | hosting matches, availability check |
| Server browser | 28910 | finding friends' and random matches (with the SQL-like filters) |
| NatNeg | 27901/udp | NAT punch-through between two DSes |
| Peerchat | 6667 | the Wi-Fi Plaza lobby (IRC with GameSpy's cipher and key commands) |
| Global Terminal | 12400 | battle videos, dress-up photos, boxes, rankings |
| DNS | 53/udp | sends the WFC hostnames to this server, forwards the rest |
| Admin panel | 9009 | dashboard, players, bans, GTS, videos, Mystery Gift uploads, logs |

## Running it

```bash
cd wfc_server
cp config.example.json config.json   # then set admin_password
sudo python3 -m wfcserver
```

Ports 53 and 80 need root on Linux. Instead of `sudo` you can grant the capability once:

```bash
sudo setcap 'cap_net_bind_service=+ep' "$(readlink -f "$(which python3)")"
```

Open `http://<server-ip>:9009/` and log in with `admin_password`.

Options: `-c FILE` (config path), `--public-ip ADDR` (the address the DS should reach; default is the
machine's LAN address), `--no-dns`, `--debug`.

## Pointing a DS at it

1. **Get rid of HTTPS.** The game sends NAS logins and Mystery Gift downloads over HTTPS. Nintendo's
   certificate is gone, so the simplest fix is to build the game with plain-HTTP URLs. DWC's HTTP client
   accepts both:

   ```bash
   python3 wfc_server/tools/patch_decomp_http.py
   ```

   ```bash
   make COMPARE=0
   ```

   For SoulSilver, build with `make soulsilver COMPARE=0` instead. `--revert` restores the original
   URLs so you can go back to a matching build. All other services already use plain HTTP or raw sockets.

   If you need unmodified cartridges to connect, keep HTTPS on instead of patching. Set `https_port`
   (443) and point `https_cert` at your certificate. Two forms are accepted:

   - a PEM certificate, with `https_key` the PEM private key; or
   - a PKCS#12 / PFX bundle (cert + key in one file): set `https_cert` to the `.p12` and
     `https_p12_password` to its password. `https_key` is then ignored.

   The TLS listener drops the security level and allows TLS 1.0 and legacy ciphers, because the DS's SSL
   stack is old (1024-bit RSA, SHA-1, TLS 1.0). That is handled in `wfcserver/tls.py`; no external proxy
   is needed. Reading a `.p12` uses the `openssl` command (or the `cryptography` package if it is
   installed); converting it with `openssl pkcs12` by hand works too.

   For an unmodified console to complete the handshake, the certificate has to be one it already trusts
   for the Nintendo hostnames. Obtaining such a certificate is outside this project; the AltWFC and
   Wiimmfi projects document how the console-trust path works. Never commit your certificate or key to a
   repository — `.p12`, `.pfx` and `.pem` are in `.gitignore` for that reason.

2. **DNS.** On the DS, open Nintendo WFC Settings → connection → Change Settings → Auto-obtain DNS: No.
   Set Primary DNS to the server's IP and Secondary DNS to the same IP. The built-in DNS server answers
   `*.nintendowifi.net`, `*.gamespy.com` and `pkgdsprod.nintendo.co.jp` with `public_ip` and forwards
   everything else to `dns_upstream`. Run with `--no-dns` if you use your own DNS server.

   If the panel shows `dns` as *Address already in use*, another program owns port 53. Find it with
   `sudo lsof -nP -iUDP:53` (macOS) or `sudo ss -ulpn 'sport = :53'` (Linux). Either stop that program,
   or set `dns_bind` to this machine's LAN IP so the WFC DNS listens only on that address.

3. **Network.** For play outside your LAN, forward TCP 80, 6667, 12400, 28910, 29900 and 29901, plus
   UDP 27900 and 27901. Set `public_ip` to the address the DS can reach.

The DS only supports WEP or open Wi-Fi networks.

## Panel

- **Dashboard:** uptime, counts, which listeners are up, request counters
- **Online:** players connected to GPCM (with a kick button), hosted matches, Plaza channels
- **Players:** search, ban or unban profiles and consoles (a banned console is refused at NAS login)
- **GTS:** deposited Pokémon with species names (read from the decomp), trade history, removal
- **Battle Tower / Global Terminal:** uploads, battle-video numbers, removal
- **Mystery Gift:** upload a gift file per game code, enable/disable it
- **Settings:** this week's ranking records, Wi-Fi Plaza session length, Plaza questionnaire
- **Logs:** live log with a filter

## Tests

```bash
cd wfc_server
python3 -m unittest discover -s tests -v
```

The smoke test starts every service on free ports and acts as a DS against each one. It covers the NAS
login, the GPCM login hash and proof, the gamestats challenge and hash, a GTS request, the Global Terminal
cipher with a video upload/search/download, a DNS lookup, a QR2 availability check, the Peerchat key
exchange, the panel API, and a DLS gift count.

## What is verified and what isn't

The ciphers, hashes and binary layouts come from the decomp, with file references in the code. The QR2
challenge response, gamestats and stats-upload encodings, the Global Terminal cipher and its response
sizes all match the client code. What hasn't been tested is a real DS against this server. The parts most
likely to need adjustment on hardware:

- **DLS (Mystery Gift):** the Nd download library isn't decompiled. The `count`/`list`/`contents` replies
  follow the format other open servers use.
- **Global Terminal rankings:** the record ids for each week are configurable. The scoring rules for each
  record (sums of the reported values) are a guess.
- **Battle video search:** returns the newest videos. Filtering by species, facility and region needs the
  layout of the video header's data block.
- **Wi-Fi Plaza schedule:** a simple fixed timeline (fireworks, parade, close). Its event ids come from
  `include/constants/wifi_plaza.h`.

## Layout

```
wfcserver/
  main.py            starts every listener
  codecs.py          all ciphers and encodings (NAS base64, gamestats, stats-upload, GOA, Peerchat, GT, GP, QR2)
  http_service.py    NAS, conntest, gamestats2 routing, DLS
  gts.py  battle_tower.py  plaza_web.py   gamestats2 pages
  gamespy.py         GPCM + GPSP
  master.py  sbfilter.py                  QR2 master + server browser
  natneg.py  peerchat.py  global_terminal.py  dns.py
  admin.py  panel/   HTML panel and its JSON API
  db.py  state.py  config.py  gamedata.py  httpd.py
tools/patch_decomp_http.py               https -> http in the decomp build
tests/test_smoke.py
```
