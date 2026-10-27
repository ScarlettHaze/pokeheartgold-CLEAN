HEIGHT_O_NARC := files/poketool/pokegra/height_o.narc
HEIGHT_O_JSON := files/poketool/pokegra/height_o.json
HEIGHT_O_TEMPLATE := files/poketool/pokegra/height_o.json.txt

$(HEIGHT_O_NARC): %.narc: $(call species_data,$(HEIGHT_O_JSON)) $(HEIGHT_O_TEMPLATE) $(SPECIES_DATA_DEPS)
	$(JSONPROC) $< $(HEIGHT_O_TEMPLATE) $*.s
	$(WINE) $(MWAS) $(MWASFLAGS) -DPM_ASM -o $*.o $*.s
	$(O2NARC) $*.o $@
	@$(RM) $*.o $*.s

clean-height-o:
	$(RM) $(HEIGHT_O_NARC)

.PHONY: clean-height-o
clean-filesystem: clean-height-o
