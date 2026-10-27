# EXPANDED_SPECIES (include/expansion_config.h): the species after Arceus listed in species.json.
# With it on, each per-species data file is built from a copy with the new species added
# (tools/scripts/expand_species_data.py); with it off, from the retail file itself.
SPECIES_EXPANSION_JSON := files/species_expansion/species.json
EXPAND_SPECIES_DATA    := tools/scripts/expand_species_data.py
EXPANDED_SPECIES_ON    := $(filter-out 0,$(call expansion_setting,EXPANDED_SPECIES))
SPECIES_DATA_DEPS      := include/expansion_config.h

# $(call species_data,FILE): FILE, or its copy with the new species when EXPANDED_SPECIES is on.
species_data = $(if $(EXPANDED_SPECIES_ON),$(patsubst %.json,%.expanded.json,$(1)),$(1))

ifneq ($(EXPANDED_SPECIES_ON),)
SPECIES_DATA_DEPS += $(SPECIES_EXPANSION_JSON) $(EXPAND_SPECIES_DATA)
endif

%.expanded.json: %.json $(SPECIES_EXPANSION_JSON) $(EXPAND_SPECIES_DATA)
	python3 $(EXPAND_SPECIES_DATA) $(SPECIES_EXPANSION_JSON) $< $@

# The battle sprite animations (a/1/8/0, one record per species in member 0): the retail archive, with the new
# species' records added when EXPANDED_SPECIES is on.
POKEPIC_ANIM_ARC    := files/a/1/8/0
POKEPIC_ANIM_RETAIL := files/species_expansion/a180_retail.dat
$(POKEPIC_ANIM_ARC): $(POKEPIC_ANIM_RETAIL) $(SPECIES_DATA_DEPS)
ifneq ($(EXPANDED_SPECIES_ON),)
	python3 $(EXPAND_SPECIES_DATA) $(SPECIES_EXPANSION_JSON) $< $@
else
	cp $< $@
endif
FS_RULE_OVERRIDES += $(POKEPIC_ANIM_ARC)

# The move animations (a/0/1/0, one member per move): the retail archive, with Relic Song (468, a placeholder in
# retail) given Hyper Voice's animation (304) when EXPANDED_SPECIES is on.
MOVE_ANIM_ARC    := files/a/0/1/0
MOVE_ANIM_RETAIL := files/species_expansion/a010_retail.dat
$(MOVE_ANIM_ARC): $(MOVE_ANIM_RETAIL) include/expansion_config.h tools/scripts/narc_replace.py
ifneq ($(EXPANDED_SPECIES_ON),)
	python3 tools/scripts/narc_replace.py $< $@ 468=:304
else
	cp $< $@
endif
FS_RULE_OVERRIDES += $(MOVE_ANIM_ARC)

# The species each species' eggs hatch as (not an archive: one u16 per species), likewise.
BABY_SPECIES_FILE   := files/poketool/personal/pms.narc
BABY_SPECIES_RETAIL := files/species_expansion/pms_retail.dat
$(BABY_SPECIES_FILE): $(BABY_SPECIES_RETAIL) $(SPECIES_DATA_DEPS)
ifneq ($(EXPANDED_SPECIES_ON),)
	python3 $(EXPAND_SPECIES_DATA) $(SPECIES_EXPANSION_JSON) $< $@
else
	cp $< $@
endif
FS_RULE_OVERRIDES += $(BABY_SPECIES_FILE)

# The sound archive: with EXPANDED_SPECIES, the new species' cries (cries/<species>.swar or .wav) are added after the retail
# banks and wave archives (tools/scripts/sdat_add_cries.py).
SDAT_FILE        := files/data/sound/gs_sound_data.sdat
SDAT_RETAIL      := files/species_expansion/gs_sound_data_retail.sdat
SDAT_ADD_CRIES   := tools/scripts/sdat_add_cries.py
SPECIES_CRIES    := $(wildcard files/species_expansion/cries/*.wav files/species_expansion/cries/*.swar)
ifneq ($(EXPANDED_SPECIES_ON),)
$(SDAT_FILE): $(SDAT_RETAIL) $(SPECIES_EXPANSION_JSON) $(SDAT_ADD_CRIES) $(SPECIES_CRIES) include/expansion_config.h
	python3 $(SDAT_ADD_CRIES) $< $(SPECIES_EXPANSION_JSON) files/species_expansion/cries $@
else
$(SDAT_FILE): $(SDAT_RETAIL) include/expansion_config.h
	cp $< $@
endif
FS_RULE_OVERRIDES += $(SDAT_FILE)

clean-species-expansion:
	$(RM) $(shell find files -name '*.expanded.json' 2>/dev/null)
	$(RM) files/application/zukanlist/zkn_data/zukan_hw_data/zukan_hw_data_1_*_expanded.bin

.PHONY: clean-species-expansion
clean-filesystem: clean-species-expansion
