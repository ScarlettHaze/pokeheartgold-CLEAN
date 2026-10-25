POKEFOOT_DIR := files/poketool/pokefoot/pokefoot
POKEFOOT_NARC := $(POKEFOOT_DIR).narc

POKEFOOT_PNGS := $(wildcard $(POKEFOOT_DIR)/pokefoot_*.png)
POKEFOOT_NCGRS := $(POKEFOOT_PNGS:%.png=%.NCGR)
POKEFOOT_FILES := \
	pokefoot_00000000.NCLR \
	pokefoot_00000001.NANR.lz \
	pokefoot_00000002.NCER.lz \
	$(notdir $(POKEFOOT_NCGRS:%=%.lz))

# EXPANDED_SPECIES (files/species_expansion/species_expansion.mk): the new species have no footprints, and show the
# blank one added after Arceus's (Pokefoot_GetCharFileId).
POKEFOOT_BLANK := $(POKEFOOT_DIR)/pokefoot_00000497.NCGR
ifneq ($(EXPANDED_SPECIES_ON),)
POKEFOOT_FILES += $(notdir $(POKEFOOT_BLANK)).lz
endif
$(POKEFOOT_BLANK): files/species_expansion/pokefoot_blank.png
	$(GFX) $< $@ $(GFX_FLAGS)

CLOBBER_SIZE_VERSION101_128K_NCGR_FILES += $(POKEFOOT_NCGRS) $(POKEFOOT_BLANK)
$(POKEFOOT_NARC): $(addprefix $(POKEFOOT_DIR)/,$(POKEFOOT_FILES)) include/expansion_config.h
	$(if $(EXPANDED_SPECIES_ON),,$(RM) $(POKEFOOT_BLANK).lz)
	$(NARC) -cf $@ --index-namespace $(POKEFOOT_DIR)

.PHONY: clean-pokefoot
clean-filesystem: clean-pokefoot

clean-pokefoot:
	$(RM) $(POKEFOOT_NCGRS) $(POKEFOOT_BLANK) $(POKEFOOT_BLANK).lz $(POKEFOOT_NARC)
