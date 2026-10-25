ZUKAN_HW_DATA_DIR := files/application/zukanlist/zkn_data/zukan_hw_data
ZUKAN_HW_DATA_NARC := $(ZUKAN_HW_DATA_DIR)_$(shortname).narc
ZUKAN_HW_DATA_VER_NAIX := $(ZUKAN_HW_DATA_DIR)_$(shortname).naix
ZUKAN_HW_DATA_NAIX := $(ZUKAN_HW_DATA_DIR).naix

# EXPANDED_SPECIES (files/species_expansion/species_expansion.mk) adds the new species to the search areas.
ZUKAN_HW_DATA_AREAS := zukan_hw_data_1_$(shortname)$(if $(EXPANDED_SPECIES_ON),_expanded).bin

$(ZUKAN_HW_DATA_DIR)/zukan_hw_data_1_%_expanded.bin: $(ZUKAN_HW_DATA_DIR)/zukan_hw_data_1_%.bin $(SPECIES_EXPANSION_JSON) $(EXPAND_SPECIES_DATA)
	python3 $(EXPAND_SPECIES_DATA) $(SPECIES_EXPANSION_JSON) $< $@

$(ZUKAN_HW_DATA_NARC): $(ZUKAN_HW_DATA_DIR)/zukan_hw_data_0.bin $(ZUKAN_HW_DATA_DIR)/$(ZUKAN_HW_DATA_AREAS) include/expansion_config.h
	ln -sf $(ZUKAN_HW_DATA_AREAS) $(ZUKAN_HW_DATA_DIR)/zukan_hw_data_1.bin
	$(NARC) -cf $@ --index-namespace --exclude="zukan_hw_data_1_*.bin" $(ZUKAN_HW_DATA_DIR)

# Normalize the NAIX to version-agnostic enums
# naix file is built when narc is built. narc needs to be prerequisite and naix file needs to be specified in the command so that there is no error.
$(ZUKAN_HW_DATA_NAIX): $(ZUKAN_HW_DATA_NARC)
	$(SED) 's/_$(shortname)//g' $(ZUKAN_HW_DATA_VER_NAIX) > $@
filesystem: $(ZUKAN_HW_DATA_NAIX)

clean-zukan-hw-data:
	$(RM) $(ZUKAN_HW_DATA_NARC) $(ZUKAN_HW_DATA_NAIX)

.PHONY: clean-zukan-hw-data
clean-filesystem: clean-zukan-hw-data
