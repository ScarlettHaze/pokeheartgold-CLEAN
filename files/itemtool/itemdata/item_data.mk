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

$(ITEMICON_NARC): $(wildcard files/itemtool/itemdata/item_icon/*.{NANR,NCLR,NCGR,NCER})

clean-itemdata:
	$(RM) $(ITEMDATA_NARC) $(ITEMICON_NARC) $(ITEMDATA_EXPANDED_CSV)

.PHONY: clean-itemdata
clean-filesystem: clean-itemdata
