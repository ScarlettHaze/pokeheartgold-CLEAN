POKEFOOT_DIR := files/poketool/pokefoot/pokefoot
POKEFOOT_NARC := $(POKEFOOT_DIR).narc

POKEFOOT_PNGS := $(wildcard $(POKEFOOT_DIR)/pokefoot_*.png)
POKEFOOT_NCGRS := $(POKEFOOT_PNGS:%.png=%.NCGR)
POKEFOOT_FILES := \
	pokefoot_00000000.NCLR \
	pokefoot_00000001.NANR.lz \
	pokefoot_00000002.NCER.lz \
	$(notdir $(POKEFOOT_NCGRS:%=%.lz))

# EXPANDED_SPECIES (files/species_expansion/species_expansion.mk): the new species' footprints follow Arceus's, file
# species + 3 (Pokefoot_GetCharFileId), from the Black/White footprints in files/species_expansion/footprints
# (tools/scripts/import_bw_footprints.py).
SPECIES_FOOTPRINT_PNGS := $(wildcard files/species_expansion/footprints/*.png)
pokefoot_new_ncgr = $(POKEFOOT_DIR)/pokefoot_$(shell printf %08d $$(expr $(basename $(notdir $(1))) + 3)).NCGR
POKEFOOT_NEW := $(foreach png,$(SPECIES_FOOTPRINT_PNGS),$(call pokefoot_new_ncgr,$(png)))
ifneq ($(EXPANDED_SPECIES_ON),)
POKEFOOT_FILES += $(notdir $(POKEFOOT_NEW:%=%.lz))
endif
define pokefoot_new_rule
$(call pokefoot_new_ncgr,$(1)): $(1)
	$$(GFX) $$< $$@ $$(GFX_FLAGS)
endef
$(foreach png,$(SPECIES_FOOTPRINT_PNGS),$(eval $(call pokefoot_new_rule,$(png))))

CLOBBER_SIZE_VERSION101_128K_NCGR_FILES += $(POKEFOOT_NCGRS) $(POKEFOOT_NEW)
$(POKEFOOT_NARC): $(addprefix $(POKEFOOT_DIR)/,$(POKEFOOT_FILES)) include/expansion_config.h
	$(if $(EXPANDED_SPECIES_ON),,$(RM) $(POKEFOOT_NEW:%=%.lz))
	$(NARC) -cf $@ --index-namespace $(POKEFOOT_DIR)

.PHONY: clean-pokefoot
clean-filesystem: clean-pokefoot

clean-pokefoot:
	$(RM) $(POKEFOOT_NCGRS) $(POKEFOOT_NEW) $(POKEFOOT_NEW:%=%.lz) $(POKEFOOT_NARC)
