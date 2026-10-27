POKEGRA_DIR := files/poketool/pokegra
OTHERPOKE_SPRITES_DIR := $(POKEGRA_DIR)/otherpoke
OTHERPOKE_BUILD_DIR := $(POKEGRA_DIR)/build-otherpoke
OTHERPOKE_NARC := $(POKEGRA_DIR)/otherpoke.narc

OTHERPOKE_MAP_TXT := $(POKEGRA_DIR)/otherpoke.txt

OTHERPOKE_PIC_FILES := $(find $(OTHERPOKE_SPRITES_DIR) -name '*.png')

# EXPANDED_SPECIES adds the pictures of the new forms after the retail ones (tools/scripts/otherpoke_forms.py).
OTHERPOKE_FORMS := tools/scripts/otherpoke_forms.py

$(OTHERPOKE_NARC): %.narc: $(OTHERPOKE_PIC_FILES) include/expansion_config.h $(if $(EXPANDED_SPECIES_ON),$(SPECIES_EXPANSION_JSON) $(OTHERPOKE_FORMS))
	$(RM) -r $(OTHERPOKE_BUILD_DIR)
	mkdir -p $(OTHERPOKE_BUILD_DIR)
	while read -r line; do $(GFX) $$line; done < $(OTHERPOKE_MAP_TXT)
ifneq ($(EXPANDED_SPECIES_ON),)
	python3 $(OTHERPOKE_FORMS) $(SPECIES_EXPANSION_JSON) $(OTHERPOKE_BUILD_DIR) | while read -r line; do $(GFX) $$line; done
endif
	$(NARC) -cf $@ --index-namespace $(OTHERPOKE_BUILD_DIR)

clean-otherpoke:
	$(RM) -r $(OTHERPOKE_NARC) $(OTHERPOKE_BUILD_DIR)

.PHONY: clean-otherpoke
clean-filesystem: clean-otherpoke
