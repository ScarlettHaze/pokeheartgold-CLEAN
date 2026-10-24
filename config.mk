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

BUILD_DIR         := build/$(buildname)
ELFNAME           := main

GF_DEFINES  := -D$(GAME_VERSION) -DGAME_REMASTER=$(GAME_REMASTER) -D$(GAME_LANGUAGE)
ifeq ($(NO_GF_ASSERT),)
GF_DEFINES  += -DPM_KEEP_ASSERTS
endif
GLB_DEFINES := -DSDK_ARM9 -DSDK_CODE_ARM -DSDK_FINALROM

# CLI_DEFINES="-DMY_DEFINE=1 -DMY_OTHER_DEFINE=2 ..."
DEFINES = $(GF_DEFINES) $(GLB_DEFINES) $(CLI_DEFINES)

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

# A setting in include/expansion_config.h away from its retail value changes the game, so the result can't match
# the retail ROM. It is built in its own directory, which keeps the retail objects.
# The repository root, also when a library's Makefile includes this file from its own directory.
EXPANSION_ROOT := $(dir $(lastword $(MAKEFILE_LIST)))
-include binutils.mk
# Any C preprocessor can read the settings; binutils-arm-none-eabi alone has no arm-none-eabi-cpp.
EXPANSION_CPP := $(if $(shell command -v $(PREFIX)cpp 2>/dev/null),$(PREFIX)cpp,cpp)
EXPANSION_ON := $(shell printf '\043include "expansion_config.h"\nEXPANSION_CHANGES_GAME\n' | $(EXPANSION_CPP) -P -I $(EXPANSION_ROOT)include - 2>/dev/null | tr -d ' \n')
ifeq ($(filter 0 1,$(EXPANSION_ON)),)
$(error Could not read EXPANSION_CHANGES_GAME from include/expansion_config.h with $(EXPANSION_CPP))
endif
ifeq ($(EXPANSION_ON),1)
BUILD_DIR := build/$(buildname).expanded
override COMPARE := 0
endif
# The value of one setting, for the build rules that depend on it.
expansion_setting = $(shell printf '\043include "expansion_config.h"\n$(1)\n' | $(EXPANSION_CPP) -P -I $(EXPANSION_ROOT)include - 2>/dev/null | tr -d ' \n')

