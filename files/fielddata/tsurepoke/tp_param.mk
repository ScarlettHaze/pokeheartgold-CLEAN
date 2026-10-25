TP_PARAM_DIR  := files/fielddata/tsurepoke
TP_PARAM_CSV  := $(TP_PARAM_DIR)/tp_param.csv
TP_PARAM_NARC := $(TP_PARAM_CSV:%.csv=%.narc)
TP_PARAM_SPEC := $(TP_PARAM_CSV).txt

# EXPANDED_SPECIES (files/species_expansion/species_expansion.mk) adds rows for the new species' models.
TP_PARAM_SOURCE := $(if $(EXPANDED_SPECIES_ON),$(TP_PARAM_DIR)/tp_param.expanded.csv,$(TP_PARAM_CSV))

$(TP_PARAM_DIR)/tp_param.expanded.csv: $(TP_PARAM_CSV) $(SPECIES_EXPANSION_JSON) $(EXPAND_SPECIES_DATA)
	python3 $(EXPAND_SPECIES_DATA) $(SPECIES_EXPANSION_JSON) $< $@

$(TP_PARAM_NARC): $(TP_PARAM_SOURCE) $(TP_PARAM_SPEC) include/constants/follow_mon_idx.h include/expansion_config.h
	$(CSV2BIN) $(CSV2BINFLAGS) compile $< $@ $(TP_PARAM_SPEC)

clean-tp-param:
	$(RM) $(TP_PARAM_NARC)

.PHONY: clean-tp-param
clean-filesystem: clean-tp-param
