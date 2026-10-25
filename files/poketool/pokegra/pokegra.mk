POKEGRA_DIR := files/poketool/pokegra
POKEGRA_SPRITES_DIR := $(POKEGRA_DIR)/pokegra
POKEGRA_BUILD_DIR := $(POKEGRA_DIR)/build-pokegra
POKEGRA_NARC := $(POKEGRA_DIR)/pokegra.narc

POKEGRA_GFX_FLAGS_SPRITE := -scanfronttoback -handleempty
POKEGRA_GFX_FLAGS_PAL := -bitdepth 8 -nopad -comp 10

# EXPANDED_SPECIES (files/species_expansion/species_expansion.mk) adds the sprites of the new species, which follow
# Arceus's: files/species_expansion/pokegra/ has the same layout.
POKEGRA_SOURCE_DIRS := $(POKEGRA_SPRITES_DIR) $(if $(EXPANDED_SPECIES_ON),files/species_expansion/pokegra)

# $(call pokegra_objs,SPRITE,MEMBER): the build files of SPRITE (female/back.png ...) in every source directory.
pokegra_objs = $(foreach dir,$(POKEGRA_SOURCE_DIRS),$(patsubst $(dir)/%/$(1),$(POKEGRA_BUILD_DIR)/%-$(2),$(wildcard $(dir)/*/$(1))))

# data/graphics/number/female/back.png
POKEGRA_FEMALE_BACK_OBJS := $(call pokegra_objs,female/back.png,00.NCGR)
# data/graphics/number/male/back.png
POKEGRA_MALE_BACK_OBJS := $(call pokegra_objs,male/back.png,01.NCGR)
# data/graphics/number/female/front.png
POKEGRA_FEMALE_FRONT_OBJS := $(call pokegra_objs,female/front.png,02.NCGR)
# data/graphics/number/male/front.png
POKEGRA_MALE_FRONT_OBJS := $(call pokegra_objs,male/front.png,03.NCGR)
# palettes
POKEGRA_NORMAL_PALS := $(call pokegra_objs,female/back.png,04.NCLR)
POKEGRA_SHINY_PALS := $(call pokegra_objs,female/back.png,05.NCLR)

define pokegra_rules
$(POKEGRA_BUILD_DIR)/%-00.NCGR: $(1)/%/female/back.png
	@mkdir -p $(POKEGRA_BUILD_DIR)
	$$(GFX) $$< $$@ $(POKEGRA_GFX_FLAGS_SPRITE)

$(POKEGRA_BUILD_DIR)/%-01.NCGR: $(1)/%/male/back.png
	@mkdir -p $(POKEGRA_BUILD_DIR)
	$$(GFX) $$< $$@ $(POKEGRA_GFX_FLAGS_SPRITE)

$(POKEGRA_BUILD_DIR)/%-02.NCGR: $(1)/%/female/front.png
	@mkdir -p $(POKEGRA_BUILD_DIR)
	$$(GFX) $$< $$@ $(POKEGRA_GFX_FLAGS_SPRITE)

$(POKEGRA_BUILD_DIR)/%-03.NCGR: $(1)/%/male/front.png
	@mkdir -p $(POKEGRA_BUILD_DIR)
	$$(GFX) $$< $$@ $(POKEGRA_GFX_FLAGS_SPRITE)

$(POKEGRA_BUILD_DIR)/%-04.NCLR: $(1)/%/male/front.png
	@mkdir -p $(POKEGRA_BUILD_DIR)
	if test -s $$<; then \
		$$(GFX) $$< $$@ $(POKEGRA_GFX_FLAGS_PAL); \
	elif test -s $$(patsubst $(1)/%/male/front.png,$(1)/%/female/front.png,$$<); then \
		$$(GFX) $$(patsubst $(1)/%/male/front.png,$(1)/%/female/front.png,$$<) $$@ $(POKEGRA_GFX_FLAGS_PAL); \
	fi

$(POKEGRA_BUILD_DIR)/%-05.NCLR: $(1)/%/male/back.png
	@mkdir -p $(POKEGRA_BUILD_DIR)
	if test -s $$<; then \
		$$(GFX) $$< $$@ $(POKEGRA_GFX_FLAGS_PAL); \
	elif test -s $$(patsubst $(1)/%/male/back.png,$(1)/%/female/back.png,$$<); then \
		$$(GFX) $$(patsubst $(1)/%/male/back.png,$(1)/%/female/back.png,$$<) $$@ $(POKEGRA_GFX_FLAGS_PAL); \
	fi
endef
$(foreach dir,$(POKEGRA_SOURCE_DIRS),$(eval $(call pokegra_rules,$(dir))))

POKEGRA_OBJS := $(POKEGRA_FEMALE_BACK_OBJS) $(POKEGRA_MALE_BACK_OBJS) $(POKEGRA_FEMALE_FRONT_OBJS) $(POKEGRA_MALE_FRONT_OBJS) $(POKEGRA_NORMAL_PALS) $(POKEGRA_SHINY_PALS)

# The archive is every file in the build directory: drop the new species' files when EXPANDED_SPECIES is off.
$(POKEGRA_NARC): %.narc: $(POKEGRA_OBJS) include/expansion_config.h
	$(RM) $(filter-out $(POKEGRA_OBJS),$(wildcard $(POKEGRA_BUILD_DIR)/*))
	cp $(POKEGRA_SPRITES_DIR)/0000/4_0004.NCLR $(POKEGRA_BUILD_DIR)/0000-04.NCLR
	cp $(POKEGRA_SPRITES_DIR)/0000/4_0005.NCLR $(POKEGRA_BUILD_DIR)/0000-05.NCLR
	$(NARC) -cf $@ --index-namespace $(POKEGRA_BUILD_DIR)

clean-pokegra:
	$(RM) -r $(POKEGRA_NARC) $(POKEGRA_BUILD_DIR)

.PHONY: clean-pokegra
clean-filesystem: clean-pokegra
