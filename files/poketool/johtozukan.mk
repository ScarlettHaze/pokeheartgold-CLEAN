JOHTOZUKAN_NARC := files/poketool/johtozukan.narc
JOHTOZUKAN_JSON := files/poketool/johtozukan.json
JOHTOZUKAN_TEMPLATE := files/poketool/johtozukan.json.txt

$(JOHTOZUKAN_NARC): %.narc: $(call species_data,$(JOHTOZUKAN_JSON)) $(JOHTOZUKAN_TEMPLATE) $(SPECIES_DATA_DEPS)
	$(JSONPROC) $< $(JOHTOZUKAN_TEMPLATE) $*.s
	$(WINE) $(MWAS) $(MWASFLAGS) -DPM_ASM -o $*.o $*.s
	$(O2NARC) $*.o $@ -p 0x00
	@$(RM) $*.o $*.s

clean-johtozukan:
	$(RM) $(JOHTOZUKAN_NARC)

.PHONY: clean-johtozukan
clean-filesystem: clean-johtozukan
