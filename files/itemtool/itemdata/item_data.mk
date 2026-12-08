ITEMDATA_NARC  := files/itemtool/itemdata/item_data.narc
ITEMICON_NARC  := files/itemtool/itemdata/item_icon.narc

$(ITEMDATA_NARC): MANIFEST = $(patsubst %.narc,%.txt,$@)
$(ITEMDATA_NARC): CSV2BINFLAGS += --pad 0xFF

# Compiled from a copy with the rows that settings in include/expansion_config.h change (files/expansion_overrides.json),
# which is the CSV unchanged when every setting is retail.
ITEMDATA_EXPANDED_CSV := files/itemtool/itemdata/expansion/item_data.csv
$(ITEMDATA_NARC): %.narc: %.csv $(MANIFEST) $$(csvdep) files/expansion_overrides.json include/expansion_config.h tools/scripts/expansion_overrides.py
	python3 tools/scripts/expansion_overrides.py csv $(EXPANSION_CPP) include $< files/expansion_overrides.json $(ITEMDATA_EXPANDED_CSV)
	$(CSV2BIN) compile $(ITEMDATA_EXPANDED_CSV) $@ $(MANIFEST) $(CSV2BINFLAGS)

# The icons of the items that settings add (src/item.c), made from files/species_expansion/item_icons/, follow the
# retail members from 797, a character and a palette member for each: EXPANDED_SPECIES's, then GEN5_BATTLE_ITEMS's.
GEN5_BATTLE_ITEMS_ON := $(filter-out 0,$(call expansion_setting,GEN5_BATTLE_ITEMS))
ITEMICON_DIR       := files/itemtool/itemdata/item_icon
ITEMICON_NEW_NAMES := $(if $(EXPANDED_SPECIES_ON),douse_drive shock_drive burn_drive chill_drive reveal_glass dna_splicers) \
                      $(if $(GEN5_BATTLE_ITEMS_ON),prism_scale eviolite float_stone rocky_helmet air_balloon red_card \
                      ring_target binding_band absorb_bulb cell_battery eject_button fire_gem water_gem electric_gem \
                      grass_gem ice_gem fighting_gem poison_gem ground_gem flying_gem psychic_gem bug_gem rock_gem \
                      ghost_gem dragon_gem dark_gem steel_gem normal_gem)
ITEMICON_NEW_COUNT := $(words $(ITEMICON_NEW_NAMES))
ITEMICON_NEW_NCGR  := $(foreach k,$(shell seq 0 $$(($(ITEMICON_NEW_COUNT) - 1))),$(ITEMICON_DIR)/item_icon_$(shell printf %03d $$((797 + 2 * $(k)))).NCGR)
ITEMICON_NEW_NCLR  := $(foreach k,$(shell seq 0 $$(($(ITEMICON_NEW_COUNT) - 1))),$(ITEMICON_DIR)/item_icon_$(shell printf %03d $$((798 + 2 * $(k)))).NCLR)
# Members 797 and up that a build with other settings left behind.
ITEMICON_STALE     := $(filter-out $(ITEMICON_NEW_NCGR) $(ITEMICON_NEW_NCLR),$(wildcard $(ITEMICON_DIR)/item_icon_79[7-9].* $(ITEMICON_DIR)/item_icon_8[0-9][0-9].*))
ITEMICON_RETAIL    := $(filter-out $(ITEMICON_NEW_NCGR) $(ITEMICON_NEW_NCLR) $(ITEMICON_STALE),$(wildcard $(ITEMICON_DIR)/*.NANR $(ITEMICON_DIR)/*.NCLR $(ITEMICON_DIR)/*.NCGR $(ITEMICON_DIR)/*.NCER))
$(foreach k,$(shell seq 1 $(ITEMICON_NEW_COUNT)),$(eval $(word $(k),$(ITEMICON_NEW_NCGR)) $(word $(k),$(ITEMICON_NEW_NCLR)): files/species_expansion/item_icons/$(word $(k),$(ITEMICON_NEW_NAMES)).png include/expansion_config.h))
$(ITEMICON_NEW_NCGR):
	$(GFX) $< $@ -clobbersize -version101 -bitdepth 4
$(ITEMICON_NEW_NCLR):
	$(GFX) $< $@ -ir -bitdepth 4

$(ITEMICON_NARC): $(ITEMICON_RETAIL) $(ITEMICON_NEW_NCGR) $(ITEMICON_NEW_NCLR) include/expansion_config.h
	$(if $(ITEMICON_STALE),$(RM) $(ITEMICON_STALE))
	$(NARC) -cf $@ --index-namespace $(ITEMICON_DIR)

clean-itemdata:
	$(RM) $(ITEMDATA_NARC) $(ITEMICON_NARC) $(ITEMDATA_EXPANDED_CSV)

.PHONY: clean-itemdata
clean-filesystem: clean-itemdata
