KOWAZA_LIST_NARC := files/fielddata/sodateya/kowaza_list.narc
KOWAZA_LIST_JSON := files/fielddata/sodateya/kowaza_list.json
KOWAZA_LIST_TEMPLATE := files/fielddata/sodateya/kowaza_list.json.txt

$(KOWAZA_LIST_NARC): %.narc: $(call species_data,$(KOWAZA_LIST_JSON)) $(KOWAZA_LIST_TEMPLATE) $(SPECIES_DATA_DEPS) include/constants/moves.h include/constants/species.h
	$(JSONPROC) $< $(KOWAZA_LIST_TEMPLATE) $*.s
	$(WINE) $(MWAS) $(MWASFLAGS) -DPM_ASM -o $*.o $*.s
	$(O2NARC) $*.o $@ -p 0x00
	@$(RM) $*.o $*.s

clean-kowaza-list:
	$(RM) $(KOWAZA_LIST_NARC)

.PHONY: clean-kowaza-list
clean-filesystem: clean-kowaza-list
