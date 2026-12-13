GAME_VERSION       ?= HEARTGOLD
GAME_REMASTER      ?= 0
GAME_LANGUAGE      ?= ENGLISH

ifeq ($(GAME_VERSION),HEARTGOLD)
buildname     := heartgold
shortname     := gold
TITLE_NAME    := POKEMON HG
GAME_CODE     := IPK
else
ifeq ($(GAME_VERSION),SOULSILVER)
buildname     := soulsilver
shortname     := silver
TITLE_NAME    := POKEMON SS
GAME_CODE     := IPG
else
$(error Unrecognized game version: $(GAME_VERSION))
endif
endif

ifneq ($(GAME_REMASTER),0)
buildname := $(buildname).rev$(GAME_REMASTER)
endif

ifeq ($(GAME_LANGUAGE),ENGLISH)
buildname := $(buildname).us
GAME_CODE := $(GAME_CODE)E
else
$(error Unsupported game language: $(GAME_LANGUAGE))
endif

# GEN5_BATTLE=1 builds the port of Black 2's battle engine (docs/bw2_battle_port). Its ROM differs
# from retail, so it goes to its own build directory and is not compared.
GEN5_BATTLE       ?= 0
ifeq ($(GEN5_BATTLE),1)
BUILD_DIR         := build/$(buildname).gen5
COMPARE           ?= 0
else
ifneq ($(GEN5_BATTLE),0)
$(error GEN5_BATTLE must be 0 or 1)
endif
BUILD_DIR         := build/$(buildname)
endif
ELFNAME           := main

GF_DEFINES  := -D$(GAME_VERSION) -DGAME_REMASTER=$(GAME_REMASTER) -D$(GAME_LANGUAGE)
ifeq ($(NO_GF_ASSERT),)
GF_DEFINES  += -DPM_KEEP_ASSERTS
endif
GLB_DEFINES := -DSDK_ARM9 -DSDK_CODE_ARM -DSDK_FINALROM

# CLI_DEFINES="-DMY_DEFINE=1 -DMY_OTHER_DEFINE=2 ..."
# GEN5_DEFINES is set on the game's C objects only (common.mk). The partition tools under tools/
# check the exact command line of the C++ and NitroDWC objects they build, so it stays off those.
DEFINES = $(GF_DEFINES) $(GLB_DEFINES) $(CLI_DEFINES) $(GEN5_DEFINES)

# Secure CRC
ifeq ($(buildname),heartgold.us)
SECURE_CRC := 0xA0FF
endif
ifeq ($(buildname),soulsilver.us)
SECURE_CRC := 0x86A5
endif

ifndef SECURE_CRC
$(error Unsupported ROM: $(GAME_VERSION) $(GAME_LANGUAGE))
endif

# At present this repository only supports the 1.0 US ROMs
SUPPORTED_ROMS   := heartgold.us soulsilver.us
ifneq ($(filter $(buildname),$(SUPPORTED_ROMS)),$(buildname))
$(error $(buildname) is not supported, choose from: $(SUPPORTED_ROMS))
endif
