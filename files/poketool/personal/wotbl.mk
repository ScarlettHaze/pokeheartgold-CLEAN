WOTBL_NARC := files/poketool/personal/wotbl.narc
WOTBL_JSON := files/poketool/personal/wotbl.json
WOTBL_TEMPLATE := files/poketool/personal/wotbl.json.txt

# EXPANDED_SPECIES: the new species' learnsets are cut to the 20 moves a learnset holds.
files/poketool/personal/wotbl.expanded.json: $(WOTBL_JSON) $(SPECIES_EXPANSION_JSON) $(EXPAND_SPECIES_DATA) include/expansion_config.h
	python3 $(EXPAND_SPECIES_DATA) $(SPECIES_EXPANSION_JSON) $< $@ 20

$(WOTBL_NARC): %.narc: $(call species_data,$(WOTBL_JSON)) $(WOTBL_TEMPLATE) $(SPECIES_DATA_DEPS) include/constants/moves.h include/constants/species.h include/expansion_config.h
	$(JSONPROC) $< $(WOTBL_TEMPLATE) $*.s
	$(WINE) $(MWAS) $(MWASFLAGS) -DPM_ASM -o $*.o $*.s
	$(O2NARC) $*.o $@ -p 0x00
	@$(RM) $*.o $*.s

clean-wotbl:
	$(RM) $(WOTBL_NARC)

.PHONY: clean-wotbl
clean-filesystem: clean-wotbl
