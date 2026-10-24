# a/1/2/7, the slot machine graphics. The international releases keep the file but blank its tiles, so with
# SLOT_MACHINES on (include/expansion_config.h) it is the Japanese one, which has to be supplied (README.md).
SLOT_MACHINE_GFX    := files/a/1/2/7
SLOT_MACHINE_GFX_US := files/slot_machine/gfx_us.dat
SLOT_MACHINE_GFX_JP := files/slot_machine/gfx_jp.dat

ifneq ($(call expansion_setting,SLOT_MACHINES),0)
SLOT_MACHINE_GFX_SRC := $(SLOT_MACHINE_GFX_JP)
else
SLOT_MACHINE_GFX_SRC := $(SLOT_MACHINE_GFX_US)
endif

$(SLOT_MACHINE_GFX): $(wildcard $(SLOT_MACHINE_GFX_SRC)) include/expansion_config.h
	@test -f $(SLOT_MACHINE_GFX_SRC) || { echo "SLOT_MACHINES needs the Japanese a/1/2/7 as $(SLOT_MACHINE_GFX_SRC), see files/slot_machine/README.md" >&2; exit 1; }
	cp $(SLOT_MACHINE_GFX_SRC) $@

FS_RULE_OVERRIDES += $(SLOT_MACHINE_GFX)
