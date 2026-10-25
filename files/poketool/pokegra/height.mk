HEIGHT_NARC := files/poketool/pokegra/height.narc
HEIGHT_JSON := files/poketool/pokegra/height.json
HEIGHT_TEMPLATE := files/poketool/pokegra/height.json.txt

$(HEIGHT_NARC): %.narc: $(call species_data,$(HEIGHT_JSON)) $(HEIGHT_TEMPLATE) $(SPECIES_DATA_DEPS)
	$(JSONPROC) $< $(HEIGHT_TEMPLATE) $*.s
	$(WINE) $(MWAS) $(MWASFLAGS) -DPM_ASM -o $*.o $*.s
	$(O2NARC) $*.o $@
	@$(RM) $*.o $*.s

clean-height:
	$(RM) $(HEIGHT_NARC)

.PHONY: clean-height
clean-filesystem: clean-height
