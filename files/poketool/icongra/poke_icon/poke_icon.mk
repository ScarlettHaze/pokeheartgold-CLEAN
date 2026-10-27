POKE_ICON_DIR := files/poketool/icongra/poke_icon
POKE_ICON_NARC := $(POKE_ICON_DIR)/poke_icon.narc

POKE_ICON_GFX_FLAGS_ICON := -clobbersize -version101
POKE_ICON_GFX_FLAGS_PAL := -bitdepth 4

POKE_ICON_PAL_FILES := $(wildcard $(POKE_ICON_DIR)/*.pal)
POKE_ICON_PAL_OBJS := $(patsubst $(POKE_ICON_DIR)/%.pal,$(POKE_ICON_DIR)/%.NCLR,$(POKE_ICON_PAL_FILES))
POKE_ICON_ANIM_FILES := $(POKE_ICON_DIR)/poke_icon_00000001.json $(POKE_ICON_DIR)/poke_icon_00000003.json $(POKE_ICON_DIR)/poke_icon_00000005.json
POKE_ICON_ANIM_OBJS := $(patsubst $(POKE_ICON_DIR)/%.json,$(POKE_ICON_DIR)/%.NANR,$(POKE_ICON_ANIM_FILES))
POKE_ICON_CELL_FILES := $(POKE_ICON_DIR)/poke_icon_00000002.json $(POKE_ICON_DIR)/poke_icon_00000004.json $(POKE_ICON_DIR)/poke_icon_00000006.json
POKE_ICON_CELL_OBJS := $(patsubst $(POKE_ICON_DIR)/%.json,$(POKE_ICON_DIR)/%.NCER,$(POKE_ICON_CELL_FILES))
POKE_ICON_ICON_FILES := $(wildcard $(POKE_ICON_DIR)/*.png)
POKE_ICON_ICON_OBJS := $(patsubst $(POKE_ICON_DIR)/%.png,$(POKE_ICON_DIR)/%.NCGR,$(POKE_ICON_ICON_FILES))

$(POKE_ICON_DIR)/%.NCLR: $(POKE_ICON_DIR)/%.pal
	$(GFX) $< $@ $(POKE_ICON_GFX_FLAGS_PAL)

$(POKE_ICON_DIR)/%.NCER: $(POKE_ICON_DIR)/%.json
	$(GFX) $< $@

$(POKE_ICON_DIR)/%.NANR: $(POKE_ICON_DIR)/%.json
	$(GFX) $< $@

$(POKE_ICON_DIR)/%.NCGR: $(POKE_ICON_DIR)/%.png
	$(GFX) $< $@ $(POKE_ICON_GFX_FLAGS_ICON)

# EXPANDED_SPECIES (files/species_expansion/species_expansion.mk): the icons of the new species, from
# files/species_expansion/icons/<species>.png, follow the retail ones from member 551 (GetMonIconNaixEx).
ifneq ($(EXPANDED_SPECIES_ON),)
POKE_ICON_NEW_PAIRS := $(shell python3 -c "import glob, os; print(' '.join('$(POKE_ICON_DIR)/poke_icon_%08d.NCGR:%s' % (int(os.path.basename(f)[:4]) - 494 + 551, f) for f in sorted(glob.glob('files/species_expansion/icons/*.png'))))")
# The icons of the new forms, from files/species_expansion/form_icons/<form ID>.png, follow those of the new species.
POKE_ICON_NEW_PAIRS += $(shell python3 -c "import glob, os; n = len(glob.glob('files/species_expansion/icons/*.png')); print(' '.join('$(POKE_ICON_DIR)/poke_icon_%08d.NCGR:%s' % (551 + n + k, f) for k, f in enumerate(sorted(glob.glob('files/species_expansion/form_icons/*.png')))))")
POKE_ICON_NEW_OBJS := $(foreach pair,$(POKE_ICON_NEW_PAIRS),$(word 1,$(subst :, ,$(pair))))
$(foreach pair,$(POKE_ICON_NEW_PAIRS),$(eval $(word 1,$(subst :, ,$(pair))): $(word 2,$(subst :, ,$(pair)))))
$(POKE_ICON_NEW_OBJS):
	$(GFX) $< $@ $(POKE_ICON_GFX_FLAGS_ICON)
endif

# The archive is every built file in the directory: drop the new species' icons when EXPANDED_SPECIES is off.
$(POKE_ICON_NARC): %.narc: $(POKE_ICON_PAL_OBJS) $(POKE_ICON_ANIM_OBJS) $(POKE_ICON_CELL_OBJS) $(POKE_ICON_ICON_OBJS) $(POKE_ICON_NEW_OBJS) include/expansion_config.h
	$(RM) $(filter-out $(POKE_ICON_ICON_OBJS) $(POKE_ICON_NEW_OBJS),$(wildcard $(POKE_ICON_DIR)/*.NCGR))
	$(NARC) -cf $@ --index-namespace $(POKE_ICON_DIR)

clean-poke-icon:
	$(RM) $(POKE_ICON_NARC) $(POKE_ICON_PAL_OBJS) $(POKE_ICON_ANIM_OBJS) $(POKE_ICON_CELL_OBJS) $(POKE_ICON_ICON_OBJS)

.PHONY: clean-poke-icon
clean-filesystem: clean-poke-icon
