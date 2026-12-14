## Common defines for ARM9 and ARM7 Makefiles ##

COMPARE ?= 1

default: all

PROJECT_ROOT := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))

ifeq ($(OS),Windows_NT)
REALPATH := realpath
else
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
REALPATH ?= grealpath
else
REALPATH := realpath
endif
endif

# Because mwldarm expects absolute paths to be WIN32 paths,
# all paths referring up from BUILD_DIR must be relative.
WORK_DIR   := $(shell $(REALPATH) --relative-to $(CURDIR) $(PROJECT_ROOT))
$(shell mkdir -p $(BUILD_DIR))
BACK_REL   := $(shell $(REALPATH) --relative-to $(BUILD_DIR) $(CURDIR))

# Recursive wildcard function
rwildcard=$(foreach d,$(wildcard $(1:=/*)),$(call rwildcard,$d,$2) $(filter $(subst *,%,$2),$d))

TOOLSDIR     := $(PROJECT_ROOT)/tools
TOOLSREL     := $(BACK_REL)/tools

include $(WORK_DIR)/platform.mk
include $(WORK_DIR)/binutils.mk

# NitroSDK tools
MWCC          = $(TOOLSDIR)/mwccarm/$(MWCCVER)/mwccarm.exe
MWAS          = $(TOOLSDIR)/mwccarm/$(MWCCVER)/mwasmarm.exe
MWLD          = $(TOOLSDIR)/mwccarm/$(MWCCVER)/mwldarm.exe
MAKEROM      := $(TOOLSDIR)/bin/makerom.exe
MAKELCF      := $(TOOLSDIR)/bin/makelcf.exe
MAKEBNR      := $(TOOLSDIR)/bin/makebanner.exe
NTRCOMP      := $(WINE) $(TOOLSDIR)/bin/ntrcomp.exe

export LM_LICENSE_FILE := $(TOOLSDIR)/mwccarm/license.dat

# Native tools
JSONPROC     := $(TOOLSDIR)/jsonproc/jsonproc$(EXE)
GFX          := $(TOOLSDIR)/nitrogfx/nitrogfx$(EXE)
FIXROM       := $(TOOLSDIR)/fixrom/fixrom$(EXE)
NARC         := $(TOOLSDIR)/nitroarc/nitroarc$(EXE)
O2NARC       := $(TOOLSDIR)/o2narc/o2narc$(EXE)
MSGENC       := $(TOOLSDIR)/msgenc/msgenc$(EXE)
ASPATCH      := $(TOOLSDIR)/mwasmarm_patcher/mwasmarm_patcher$(EXE)
CSV2BIN      := $(TOOLSDIR)/csv2bin/csv2bin$(EXE)
MKFXCONST    := $(TOOLSDIR)/gen_fx_consts/gen_fx_consts$(EXE)
ELFCODER     := $(TOOLSDIR)/elfcoder/elfcoder$(EXE)

# Native libraries
LIBNARC      := $(TOOLSDIR)/nitroarc/libnitroarc.a

# Decompiled NitroSDK tools
COMPSTATIC   := $(TOOLSDIR)/compstatic/compstatic$(EXE)

NTRMERGE      := $(TOOLSDIR)/ntr_merge_elf/ntr_merge_elf.sh
ASM_PROCESSOR := $(TOOLSDIR)/asm_processor/compile.sh

NATIVE_TOOLS := \
	$(JSONPROC) \
	$(GFX) \
	$(FIXROM) \
	$(NARC) \
	$(O2NARC) \
	$(MSGENC) \
	$(ASPATCH) \
	$(CSV2BIN) \
	$(MKFXCONST) \
	$(COMPSTATIC) \
	$(ELFCODER)

TOOLDIRS := $(foreach tool,$(NATIVE_TOOLS),$(dir $(tool)))

# Directories
NITROSDK_SRC_SUBDIRS      := os mi fx gx card cp ctrdg fs math pxi rtc snd mb

LIB_SUBDIRS               := cw NitroSDK NitroSystem NitroDWC NitroWiFi libCPS libVCT MSL_C
SRC_SUBDIR                := src
ASM_SUBDIR                := asm
LIB_SRC_SUBDIR            := lib/src $(LIB_SUBDIRS:%=lib/%/src) $(NITROSDK_SRC_SUBDIRS:%=lib/NitroSDK/src/%)
LIB_ASM_SUBDIR            := lib/asm $(LIB_SUBDIRS:%=lib/%/asm)
ALL_SUBDIRS               := $(SRC_SUBDIR) $(ASM_SUBDIR) $(LIB_SRC_SUBDIR) $(LIB_ASM_SUBDIR)

SRC_BUILDDIR              := $(addprefix $(BUILD_DIR)/,$(SRC_SUBDIR))
ASM_BUILDDIR              := $(addprefix $(BUILD_DIR)/,$(ASM_SUBDIR))
LIB_SRC_BUILDDIR          := $(addprefix $(BUILD_DIR)/,$(LIB_SRC_SUBDIR))
LIB_ASM_BUILDDIR          := $(addprefix $(BUILD_DIR)/,$(LIB_ASM_SUBDIR))

C_SRCS                    := $(call rwildcard,src,*.c)
ifneq ($(GEN5_BATTLE),1)
C_SRCS                    := $(filter-out src/battle_gen5/%,$(C_SRCS))
endif
CXX_SRCS                  := $(call rwildcard,src,*.cpp)
ASM_SRCS                  := $(foreach dname,$(ASM_SUBDIR),$(wildcard $(dname)/*.s))
GLOBAL_ASM_SRCS           != grep -rl 'GLOBAL_ASM(' $(C_SRCS)
LIB_C_SRCS                := $(foreach dname,$(LIB_SRC_SUBDIR),$(wildcard $(dname)/*.c))
LIB_CXX_SRCS              := $(foreach dname,$(LIB_SRC_SUBDIR),$(wildcard $(dname)/*.cpp))
LIB_ASM_SRCS              := $(foreach dname,$(LIB_ASM_SUBDIR),$(wildcard $(dname)/*.s))
ALL_SRCS                  := $(C_SRCS) $(CXX_SRCS) $(ASM_SRCS) $(GLOBAL_ASM_SRCS) $(LIB_C_SRCS) $(LIB_CXX_SRCS) $(LIB_ASM_SRCS)

C_OBJS                    = $(C_SRCS:%.c=$(BUILD_DIR)/%.o)
CXX_OBJS                  = $(CXX_SRCS:%.cpp=$(BUILD_DIR)/%.o)
ASM_OBJS                  = $(ASM_SRCS:%.s=$(BUILD_DIR)/%.o)
GLOBAL_ASM_OBJS           = $(GLOBAL_ASM_SRCS:%.c=$(BUILD_DIR)/%.o)
LIB_C_OBJS                = $(LIB_C_SRCS:%.c=$(BUILD_DIR)/%.o)
LIB_CXX_OBJS              = $(LIB_CXX_SRCS:%.cpp=$(BUILD_DIR)/%.o)
LIB_ASM_OBJS              = $(LIB_ASM_SRCS:%.s=$(BUILD_DIR)/%.o)
ALL_GAME_OBJS             = $(C_OBJS) $(CXX_OBJS) $(ASM_OBJS) $(GLOBAL_ASM_OBJS)
ifeq ($(PROC),arm946e)
LIB_ASM_OBJS += $(BUILD_DIR)/lib/NitroSDK/asm/os_exception_work.o $(BUILD_DIR)/lib/NitroSDK/asm/os_exception_handler.o
endif
ALL_LIB_OBJS              = $(LIB_C_OBJS) $(LIB_CXX_OBJS) $(LIB_ASM_OBJS)
ALL_OBJS                  = $(ALL_GAME_OBJS) $(ALL_LIB_OBJS)

$(ALL_LIB_OBJS): DEFINES = $(GLB_DEFINES)

ALL_BUILDDIRS             := $(sort $(ALL_BUILDDIRS) $(foreach obj,$(ALL_OBJS),$(dir $(obj))))

ELF               := $(BUILD_DIR)/$(ELFNAME).elf
LCF               := $(ELF:%.elf=%.lcf)
RESPONSE          := $(ELF:%.elf=%.response)
SBIN              := $(ELF:%.elf=%.sbin)
XMAP              := $(ELF).xMAP

EXCCFLAGS         := -Cpp_exceptions off

MWC_LIB_INCLUDES   = -I$(WORK_DIR)/lib/include -i $(WORK_DIR)/lib/NitroSDK/include -i $(WORK_DIR)/lib/NitroSDK/include-mw -i $(WORK_DIR)/lib/NitroSDK/include-pokediamond
MWC_INCLUDES       = -i ./src -i ./include -i ./include/library -i $(WORK_DIR)/files $(MWC_LIB_INCLUDES)
MWC_WARNFLAGS      = -W all -W pedantic -W noimpl_signedunsigned -W noimplicitconv -W nounusedarg -W nomissingreturn -W error
MWCFLAGS           = $(DEFINES) $(OPTFLAGS) -sym on -enum int -lang c99 $(EXCCFLAGS) -gccext,on -proc $(PROC) -msgstyle gcc -gccinc $(MWC_INCLUDES) -ipa file -interworking -inline on,noauto -char signed $(MWC_WARNFLAGS)

MWASFLAGS          = $(DEFINES) -proc $(PROC_S) -g -gccinc -i . -i ./include -i $(WORK_DIR)/asm/include -i $(WORK_DIR)/files -i $(WORK_DIR)/lib/asm/include -i $(WORK_DIR)/lib/NitroDWC/asm/include -i $(WORK_DIR)/lib/MSL_C/asm/include -i $(WORK_DIR)/lib/NitroSDK/asm/include -i $(WORK_DIR)/lib/syscall/asm/include -i $(WORK_DIR)/asm -i $(WORK_DIR)/files/msgdata -I$(WORK_DIR)/lib/include -DSDK_ASM
MWLDFLAGS         := -proc $(PROC) -sym on -nopic -nopid -interworking -map closure,unused -symtab sort -m _start -msgstyle gcc
ARFLAGS           := rcS

MW_COMPILE = $(WINE) $(MWCC) $(MWCFLAGS)
MW_ASSEMBLE = $(WINE) $(MWAS) $(MWASFLAGS)

export MWCIncludes := lib/include

LSF               := $(addsuffix .lsf,$(ELFNAME))
ifneq ($(LSF),)
OVERLAYS          := $(shell $(GREP) -o "^Overlay \w+" $(LSF) | cut -d' ' -f2)
ifeq ($(GEN5_BATTLE)$(ELFNAME),1main)
$(C_OBJS): GEN5_DEFINES := -DGEN5_BATTLE=1
# The code from pokebw2, and the shims that give it Black 2's API, see only Black 2's headers (in pokebw2's layout)
# and HeartGold's libraries: never HeartGold's own headers, whose names overlap. include/battle_gen5/compat stands in
# for the few of pokebw2's that the libraries replace.
GEN5_BW2_OBJS := $(filter $(BUILD_DIR)/src/battle_gen5/bw2/% $(BUILD_DIR)/src/battle_gen5/shim/% $(BUILD_DIR)/src/battle_gen5/headless/%,$(C_OBJS))
$(GEN5_BW2_OBJS): GEN5_DEFINES := -DGEN5_BATTLE=1 -DBLACK2
$(GEN5_BW2_OBJS): MWC_INCLUDES = -i ./include/battle_gen5/compat -i ./include/battle_gen5/bw2 $(MWC_LIB_INCLUDES)
# BW2's code is Thumb, and pokebw2 compiles it without HeartGold's warnings: only calls to undeclared functions fail
$(GEN5_BW2_OBJS): MWC_WARNFLAGS = -thumb -requireprotos
# GEN5_HEADLESS_TEST=1: the ROM runs the headless battle test at boot (include/battle_gen5/compat/gen5_headless.h).
# Only main.c reads it. The stamp holds the value and is rewritten, remaking main.o, only when it changes. (It can't be
# a file named by the value: under .SECONDARY a missing prerequisite remakes nothing.)
GEN5_HEADLESS_TEST ?= 0
GEN5_HEADLESS_STAMP := $(BUILD_DIR)/gen5_headless_test.stamp
$(BUILD_DIR)/src/main.o: GEN5_DEFINES += -DGEN5_HEADLESS_TEST=$(GEN5_HEADLESS_TEST)
$(BUILD_DIR)/src/main.o: $(GEN5_HEADLESS_STAMP)
.PHONY: gen5_headless_check
$(GEN5_HEADLESS_STAMP): gen5_headless_check
	@mkdir -p $(@D)
	@echo $(GEN5_HEADLESS_TEST) | cmp -s - $@ || echo $(GEN5_HEADLESS_TEST) > $@
# main.lsf, plus the heap probe in the battle overlay, plus OVY_GEN5_BATTLE with the rest of src/battle_gen5. Written
# only when it changes, and remade every run so that it follows the file list.
GEN5_LSF          := $(BUILD_DIR)/$(LSF)
GEN5_PROBE_OBJ    := src/battle_gen5/heap_probe.o
GEN5_OVERLAY_OBJS := $(filter-out $(GEN5_PROBE_OBJ),$(patsubst %.c,%.o,$(filter src/battle_gen5/%,$(C_SRCS))))
# BW2's battle screen (view, move effects, Pokéstar cut-ins and touch menus), or for the headless test the null view
# that stands in for it: both define the view's functions, so each build links one
GEN5_NULL_VIEW_OBJS := src/battle_gen5/headless/null_view.o
GEN5_VIEW_OBJS    := $(filter src/battle_gen5/bw2/battle/view/% src/battle_gen5/bw2/move_effect/% \
                       src/battle_gen5/bw2/battle/battle_pokestar_cutin.o \
                       $(addprefix src/battle_gen5/bw2/battle/select/select_,$(addsuffix .o,app_tool bag_anim bag_bmp \
                         bag_item bag_main bag_obj bag_ui choice_main party_list_anim party_list_bmp party_list_cursor \
                         party_list_main party_list_obj scenario_graphic scenario_main)),$(GEN5_OVERLAY_OBJS))
ifeq ($(GEN5_HEADLESS_TEST),1)
GEN5_OVERLAY_OBJS := $(filter-out $(GEN5_VIEW_OBJS),$(GEN5_OVERLAY_OBJS))
else
GEN5_OVERLAY_OBJS := $(filter-out $(GEN5_NULL_VIEW_OBJS),$(GEN5_OVERLAY_OBJS))
endif
OVERLAYS          += OVY_GEN5_BATTLE
.PHONY: gen5_lsf_check
$(GEN5_LSF): $(LSF) gen5_lsf_check
	{ $(SED) '/^    Object src\/battle\/battle_022378C0\.o$$/a\    Object $(GEN5_PROBE_OBJ)' $<; \
	  printf '\nOverlay OVY_GEN5_BATTLE\n{\n    After main\n'; \
	  for o in $(GEN5_OVERLAY_OBJS); do printf '    Object %s\n' $$o; done; \
	  printf '}\n'; } > $@.tmp
	$(GREP) -q '$(GEN5_PROBE_OBJ)' $@.tmp
	if cmp -s $@.tmp $@; then rm $@.tmp; else mv $@.tmp $@; fi
LSF               := $(GEN5_LSF)
endif
else
OVERLAYS          :=
endif

# Make sure build directories exist before compiling anything
DUMMY := $(shell mkdir -p $(ALL_BUILDDIRS))

.SECONDARY:
.SECONDEXPANSION:
.DELETE_ON_ERROR:
.PHONY: all tidy clean tools clean-tools patch_mwasmarm $(TOOLDIRS)
.PRECIOUS: $(SBIN)

patch_mwasmarm:
	$(ASPATCH) -q $(MWAS)

$(BUILD_DIR)/lib/NitroSDK/%.o: private MWCCVER := 2.0/sp2p3
$(BUILD_DIR)/lib/MSL_C/%.o: private MWCCVER := 2.0/sp2p3

ifeq ($(NODEP),)
ifneq ($(WINPATH),)
PROJECT_ROOT_NT := $(shell $(WINPATH) -w $(PROJECT_ROOT) | $(SED) 's/\\/\//g')
define fixdep
$(SED) -i 's/\r//g; s/\\/\//g; s/\/$$/\\/g; s#$(PROJECT_ROOT_NT)#$(PROJECT_ROOT)#g' $(1)
touch -r $(1:%.d=%.o) $(1)
endef
else
define fixdep
$(SED) -i 's/\r//g; s/\\/\//g; s/\/$$/\\/g' $(1)
touch -r $(1:%.d=%.o) $(1)
endef
endif
DEPFLAGS := -gccdep -MD
DEPFILES := $(ALL_OBJS:%.o=%.d)
MW_COMPILE += $(DEPFLAGS)
$(GLOBAL_ASM_OBJS): private BUILD_C := $(ASM_PROCESSOR) "$(MW_COMPILE)" "$(MW_ASSEMBLE)"
BUILD_C ?= $(MW_COMPILE) -c -o
BUILD_CPP ?= $(subst -lang c99,-lang c++,$(MW_COMPILE)) -c -o

$(DEPFILES):

ifeq ($(PROC),arm946e)

# Derive retained native exception groups from the unchanged SDK producer.
$(BUILD_DIR)/lib/NitroSDK/asm/os_exception_work.o: $(BUILD_DIR)/lib/NitroSDK/src/os/os_exception.o tools/nitro-section-renames/partition_os_exception.py
	@mkdir -p $(dir $@)
	$(PYTHON) tools/nitro-section-renames/partition_os_exception.py $< $@ anchor
$(BUILD_DIR)/lib/NitroSDK/asm/os_exception_handler.o: $(BUILD_DIR)/lib/NitroSDK/src/os/os_exception.o tools/nitro-section-renames/partition_os_exception.py
	@mkdir -p $(dir $@)
	$(PYTHON) tools/nitro-section-renames/partition_os_exception.py $< $@ residual
endif
$(BUILD_DIR)/lib/NitroSDK/src/os/os_thread.o: lib/NitroSDK/src/os/os_thread.os-thread-section-map.json tools/nitro-section-renames/rename_os_thread_sections.py
$(BUILD_DIR)/lib/NitroSDK/src/os/os_reset_core.o: lib/NitroSDK/src/os/os_reset_core.os-reset-section-map.json tools/nitro-section-renames/rename_os_reset_sections.py

$(BUILD_DIR)/%.o: %.c
$(BUILD_DIR)/%.o: %.c $(BUILD_DIR)/%.d
	@echo $(BUILD_C) $@ $<
	@$(BUILD_C) $@ $< || { rm -f $(BUILD_DIR)/%.d; exit 1; }
	@if test -f "$(basename $<).snd-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_snd_sections.py "$@" "$@" "$(basename $<).snd-section-map.json"; fi
	@if test -f "$(basename $<).card-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_card_sections.py "$@" "$@" "$(basename $<).card-section-map.json"; fi
	@if test -f "$(basename $<).os-thread-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_os_thread_sections.py "$@" "$@" "$(basename $<).os-thread-section-map.json"; fi
	@if test -f "$(basename $<).os-reset-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_os_reset_sections.py "$@" "$@" "$(basename $<).os-reset-section-map.json"; fi
	@if test -f "$(basename $<).alias-map.json"; then $(PYTHON) $(WORK_DIR)/tools/object_aliases.py "$@" "$(basename $<).alias-map.json"; fi
	@$(call fixdep,$(BUILD_DIR)/$*.d)

$(BUILD_DIR)/%.o: %.cpp
$(BUILD_DIR)/%.o: %.cpp $(BUILD_DIR)/%.d
	@echo $(BUILD_CPP) $@ $<
	@$(BUILD_CPP) $@ $< || { rm -f $(BUILD_DIR)/%.d; exit 1; }
	@if test -f "$(basename $<).snd-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_snd_sections.py "$@" "$@" "$(basename $<).snd-section-map.json"; fi
	@if test -f "$(basename $<).card-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_card_sections.py "$@" "$@" "$(basename $<).card-section-map.json"; fi
	@if test -f "$(basename $<).os-thread-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_os_thread_sections.py "$@" "$@" "$(basename $<).os-thread-section-map.json"; fi
	@if test -f "$(basename $<).os-reset-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_os_reset_sections.py "$@" "$@" "$(basename $<).os-reset-section-map.json"; fi
	@if test -f "$(basename $<).alias-map.json"; then $(PYTHON) $(WORK_DIR)/tools/object_aliases.py "$@" "$(basename $<).alias-map.json"; fi
	@$(call fixdep,$(BUILD_DIR)/$*.d)

$(BUILD_DIR)/%.o: %.s
$(BUILD_DIR)/%.o: %.s $(BUILD_DIR)/%.d
	@echo $(WINE) $(MWAS) $(MWASFLAGS) $(DEPFLAGS) -o $@ $<
	@$(WINE) $(MWAS) $(MWASFLAGS) $(DEPFLAGS) -o $@ $< || { rm -f $(BUILD_DIR)/%.d; exit 1; }
	@$(call fixdep,$(BUILD_DIR)/$*.d)

include $(wildcard $(DEPFILES))
else
$(GLOBAL_ASM_OBJS): private BUILD_C := $(ASM_PROCESSOR) "$(MW_COMPILE)" "$(MW_ASSEMBLE)"
BUILD_C ?= $(MW_COMPILE) -c -o
BUILD_CPP ?= $(subst -lang c99,-lang c++,$(MW_COMPILE)) -c -o

$(BUILD_DIR)/%.o: %.c
	$(BUILD_C) $@ $<
	if test -f "$(basename $<).snd-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_snd_sections.py "$@" "$@" "$(basename $<).snd-section-map.json"; fi
	if test -f "$(basename $<).card-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_card_sections.py "$@" "$@" "$(basename $<).card-section-map.json"; fi
	if test -f "$(basename $<).os-thread-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_os_thread_sections.py "$@" "$@" "$(basename $<).os-thread-section-map.json"; fi
	if test -f "$(basename $<).os-reset-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_os_reset_sections.py "$@" "$@" "$(basename $<).os-reset-section-map.json"; fi
	if test -f "$(basename $<).alias-map.json"; then $(PYTHON) $(WORK_DIR)/tools/object_aliases.py "$@" "$(basename $<).alias-map.json"; fi

$(BUILD_DIR)/%.o: %.cpp
	$(BUILD_CPP) $@ $<
	if test -f "$(basename $<).snd-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_snd_sections.py "$@" "$@" "$(basename $<).snd-section-map.json"; fi
	if test -f "$(basename $<).card-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_card_sections.py "$@" "$@" "$(basename $<).card-section-map.json"; fi
	if test -f "$(basename $<).os-thread-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_os_thread_sections.py "$@" "$@" "$(basename $<).os-thread-section-map.json"; fi
	if test -f "$(basename $<).os-reset-section-map.json"; then $(PYTHON) tools/nitro-section-renames/rename_os_reset_sections.py "$@" "$@" "$(basename $<).os-reset-section-map.json"; fi
	if test -f "$(basename $<).alias-map.json"; then $(PYTHON) $(WORK_DIR)/tools/object_aliases.py "$@" "$(basename $<).alias-map.json"; fi

$(BUILD_DIR)/%.o: %.s
	$(WINE) $(MWAS) $(MWASFLAGS) -o $@ $<
endif

$(NATIVE_TOOLS): tools

tools: $(TOOLDIRS) $(MWAS)

$(TOOLDIRS):
	@$(MAKE) -C $@

clean-tools:
	$(foreach tool,$(TOOLDIRS),$(MAKE) -C $(tool) clean;)
	$(TOOLSDIR)/asmdiff/asmdiff.sh -c

ifeq ($(PROC),arm946e)
$(LCF): tools/nitro-section-renames/nitro_link_order.json tools/nitro-section-renames/patch_nitro_lcf.py
$(LCF): tools/nitro-section-renames/patch_os_thread_lcf.py lib/NitroSDK/src/os/os_thread.os-thread-section-map.json
$(LCF): tools/nitro-section-renames/patch_os_reset_lcf.py lib/NitroSDK/src/os/os_reset_core.os-reset-section-map.json
endif

$(LCF): $(LSF) $(LCF_TEMPLATE)
ifeq ($(GEN5_BATTLE)$(ELFNAME),1main)
$(LCF): $(addprefix $(BUILD_DIR)/,$(GEN5_OVERLAY_OBJS))
endif
	$(WINE) $(MAKELCF) $(MAKELCF_FLAGS) $(LSF) $(LCF_TEMPLATE) $@
ifeq ($(PROC),arm946e)
	$(SED) -i '1i KEEP_SECTION\n{\n\t.exceptix\n}' $@
# NitroSDK data that nothing references by its own section's symbols: the sound code reads the decibel tables
# through the zero-size alias _0210D750, so without these the linker drops them, as NitroSDK 4.2's template lets it.
# One section per block: mwldarm rejects several in one.
	$(SED) -i '1i KEEP_SECTION\n{\n\t.rodata.unified_00\n}\nKEEP_SECTION\n{\n\t.rodata.snd_decibel\n}\nKEEP_SECTION\n{\n\t.rodata.unified_01\n}\nKEEP_SECTION\n{\n\t.bss.unified_04\n}' $@
	python3 tools/nitro-section-renames/patch_nitro_lcf.py $@
	python3 tools/nitro-section-renames/patch_os_thread_lcf.py $@
	python3 tools/nitro-section-renames/patch_os_reset_lcf.py $@
ifeq ($(GEN5_BATTLE),1)
# Keep every global symbol of OVY_GEN5_BATTLE, though nothing calls most of it yet: the link then fails on anything
# the ported code needs that no shim provides, instead of dropping the code that needs it.
# One symbol per block, as with KEEP_SECTION.
	{ $(PREFIX)nm -g --defined-only $(addprefix $(BUILD_DIR)/,$(GEN5_OVERLAY_OBJS)) \
	  | awk 'NF == 3 && $$2 ~ /^[TDBR]$$/ { print $$3 }' | sort -u | awk '{ print "FORCE_ACTIVE\n{\n\t" $$0 "\n}" }'; \
	  cat $@; } > $@.tmp && mv $@.tmp $@
endif
else
	$(SED) -i '/\} > check\.WORKRAM/a SDK_SUBPRIV_ARENA_LO = SDK_SUBPRIV_ARENA_LO + SDK_AUTOLOAD.EXT_WRAM.SIZE + SDK_AUTOLOAD.EXT_WRAM.BSS_SIZE;' $@
endif

RESPONSE_TEMPLATE    := $(PROJECT_ROOT)/mwldarm.response.template
RESPONSE_TEMPLATE_NT := $(PROJECT_ROOT_NT)/mwldarm.response.template

$(RESPONSE): $(LSF) $(RESPONSE_TEMPLATE)
	$(WINE) $(MAKELCF) $(MAKELCF_FLAGS) $< $(RESPONSE_TEMPLATE_NT) $@

# Locate crt0.o
CRT0_OBJ := lib/asm/crt0.o

.INTERMEDIATE: $(BUILD_DIR)/obj.list

$(SBIN): build/%.sbin: build/%.elf
ifeq ($(COMPARE),1)
	$(SHA1SUM) --quiet -c $*.sha1
endif

$(ELF): $(ALL_OBJS) $(LCF) $(RESPONSE)
	$(MAKE) $(LCF)
	$(MAKE) $(RESPONSE)
	cd $(BUILD_DIR) && LM_LICENSE_FILE=$(BACK_REL)/$(LM_LICENSE_FILE) $(WINE) $(MWLD) $(MWLDFLAGS) $(LIBS) -o $(BACK_REL)/$(ELF) $(LCF:$(BUILD_DIR)/%=%) @$(RESPONSE:$(BUILD_DIR)/%=%) $(CRT0_OBJ)
#	$(NTRMERGE) $*

print-% : ; $(info $* is a $(flavor $*) variable set to [$($*)]) @true
