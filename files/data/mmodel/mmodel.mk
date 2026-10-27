# TODO: reverse the bins to more primitive types
MMODEL_ROOT := $(WORK_DIR)/files/data/mmodel/mmodel
MMODEL_JSONS := $(wildcard $(MMODEL_ROOT)/*.json)
MMODEL_BINS := $(MMODEL_JSONS:%.json=%.bin)
MMODEL_NSBMD := $(wildcard $(MMODEL_ROOT)/*.NSBMD)
MMODEL_NSBTX := $(wildcard $(MMODEL_ROOT)/*.NSBTX)
MMODEL_NARC := $(MMODEL_ROOT).narc

# EXPANDED_SPECIES (files/species_expansion/species_expansion.mk): the following Pokemon models of the new species,
# made from files/species_expansion/overworlds/, follow the retail members from 863 (FollowMon_GetSpriteID), and
# those of the new forms with their own (form_overworlds/) come after them.
MMODEL_FOLLOWER_TOOL := tools/scripts/make_follower_model.py
MMODEL_FOLLOWER_TEMPLATES := $(MMODEL_ROOT)/mmodel_00000297.NSBTX $(MMODEL_ROOT)/mmodel_00000579.NSBTX
ifneq ($(EXPANDED_SPECIES_ON),)
MMODEL_NEW_PAIRS := $(shell python3 -c "import glob; print(' '.join('$(MMODEL_ROOT)/mmodel_%08d.NSBTX:%s' % (863 + k, f[:-4]) for k, f in enumerate(sorted(glob.glob('files/species_expansion/overworlds/[0-9][0-9][0-9][0-9].png')) + sorted(glob.glob('files/species_expansion/form_overworlds/[0-9][0-9][0-9][0-9].png')))))")
MMODEL_NEW_NSBTX := $(foreach pair,$(MMODEL_NEW_PAIRS),$(word 1,$(subst :, ,$(pair))))
$(foreach pair,$(MMODEL_NEW_PAIRS),$(eval $(word 1,$(subst :, ,$(pair))): $(addprefix $(word 2,$(subst :, ,$(pair))),.png _normal.pal _shiny.pal)))
$(MMODEL_NEW_NSBTX): $(MMODEL_FOLLOWER_TOOL) $(MMODEL_FOLLOWER_TEMPLATES)
	python3 $(MMODEL_FOLLOWER_TOOL) $(MMODEL_FOLLOWER_TEMPLATES) $(filter %.png,$^) $(filter %_normal.pal,$^) $(filter %_shiny.pal,$^) $@
endif
# The retail models are members 0-862; any later ones in the directory were made above.
MMODEL_MADE_NSBTX := $(shell python3 -c "import glob; print(' '.join(f for f in glob.glob('$(MMODEL_ROOT)/*.NSBTX') if int(f[-14:-6]) >= 863))")
MMODEL_NSBTX := $(filter-out $(MMODEL_MADE_NSBTX) $(MMODEL_NEW_NSBTX),$(MMODEL_NSBTX))

# The archive is every model in the directory: drop the new species' models when EXPANDED_SPECIES is off.
$(MMODEL_NARC): $(MMODEL_BINS) $(MMODEL_NSBTX) $(MMODEL_NSBMD) $(MMODEL_NEW_NSBTX) include/expansion_config.h
	$(RM) $(filter-out $(MMODEL_NSBTX) $(MMODEL_NEW_NSBTX),$(wildcard $(MMODEL_ROOT)/*.NSBTX))
	$(NARC) -cf $@ --index-namespace $(MMODEL_ROOT)

$(MMODEL_BINS): %.bin: %.json $(MMODEL_ROOT).json.txt
	$(JSONPROC) $^ $*.s
	$(WINE) $(MWAS) $(MWASFLAGS) -c -o $*.o $*.s
	$(OBJCOPY) -O binary $*.o $@
	@$(RM) $*.o $*.s

clean-mmodel:
	$(RM) $(MMODEL_NARC) $(MMODEL_BINS) $(MMODEL_NEW_NSBTX)

.PHONY: clean-mmodel
clean-filesystem: clean-mmodel
