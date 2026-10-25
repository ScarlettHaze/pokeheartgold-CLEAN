ZUKAN_DATA_PREF := files/application/zukanlist/zkn_data/zukan_data
ZUKAN_DATA_NARC := $(ZUKAN_DATA_PREF).narc
ZUKAN_DATA_GIRA_NARC := $(ZUKAN_DATA_PREF)_gira.narc
ZUKAN_DATA_JSON := $(ZUKAN_DATA_PREF).json
ZUKAN_DATA_JSON_TXT := $(ZUKAN_DATA_PREF).json.txt

# FAIRY_TYPE: the search-by-type lists are made again with the Fairy types, and a Fairy list
# (tools/scripts/zukan_type_lists.py), after EXPANDED_SPECIES has added its species.
ZUKAN_DATA_SPECIES := $(call species_data,$(ZUKAN_DATA_JSON))
ifneq ($(call expansion_setting,FAIRY_TYPE),0)
ZUKAN_DATA_SOURCE := $(ZUKAN_DATA_PREF).fairy.json
ZUKAN_DATA_PERSONAL := $(call species_data,files/poketool/personal/personal.json)
$(ZUKAN_DATA_SOURCE): $(ZUKAN_DATA_SPECIES) $(ZUKAN_DATA_PERSONAL) tools/scripts/zukan_type_lists.py
	python3 tools/scripts/zukan_type_lists.py $(ZUKAN_DATA_PERSONAL) $< $@
else
ZUKAN_DATA_SOURCE := $(ZUKAN_DATA_SPECIES)
endif

$(ZUKAN_DATA_GIRA_NARC): %_gira.narc: %.narc ;
$(ZUKAN_DATA_NARC): %.narc: $(ZUKAN_DATA_SOURCE) $(ZUKAN_DATA_JSON_TXT) $(SPECIES_DATA_DEPS) include/expansion_config.h
	$(JSONPROC) $< $(ZUKAN_DATA_JSON_TXT) $*.s
	$(WINE) $(MWAS) $(MWASFLAGS) -DPM_ASM -o $*.o $*.s
	$(O2NARC) $*.o $@ -N -p 0xFF
	$(WINE) $(MWAS) $(MWASFLAGS) -DGIRA -DPM_ASM -o $*_gira.o $*.s
	$(O2NARC) $*_gira.o $*_gira.narc -N -p 0xFF
	@$(RM) $*.o $*_gira.o $*.s

clean-zukan-data:
	$(RM) $(ZUKAN_DATA_NARC) $(ZUKAN_DATA_GIRA_NARC) $(ZUKAN_DATA_PREF).fairy.json
.PHONY: clean-zukan-data
clean-filesystem: clean-zukan-data
