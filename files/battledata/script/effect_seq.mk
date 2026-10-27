#Use the assembler to build the effect scripts
EFFECT_SCRIPT_DIR   := files/battledata/script/effect_script
EFFECT_SCRIPT_NARC  := $(EFFECT_SCRIPT_DIR).narc
EFFECT_SCRIPT_SRCS  := $(wildcard $(EFFECT_SCRIPT_DIR)/*.s)
EFFECT_SCRIPT_OBJS  := $(EFFECT_SCRIPT_SRCS:%.s=%.o)
EFFECT_SCRIPT_BINS  := $(EFFECT_SCRIPT_SRCS:%.s=%.bin)
EFFECT_SCRIPT_HEADS := $(EFFECT_SCRIPT_SRCS:%.s=%.h)

# EXPANDED_SPECIES: Relic Song's effect script is only in the archive with the setting on.
EFFECT_SCRIPT_EXPANDED := $(EFFECT_SCRIPT_DIR)/effect_script_0277.bin
ifeq ($(EXPANDED_SPECIES_ON),)
EFFECT_SCRIPT_BINS := $(filter-out $(EFFECT_SCRIPT_EXPANDED),$(EFFECT_SCRIPT_BINS))
endif

$(EFFECT_SCRIPT_BINS): MWASFLAGS += -DPM_ASM
ifeq ($(NODEP),)
EFFECT_SCRIPT_DEPS := $(EFFECT_SCRIPT_BINS:%.bin=%.d)
$(EFFECT_SCRIPT_DEPS):

$(EFFECT_SCRIPT_BINS): %.bin: %.s
$(EFFECT_SCRIPT_BINS): %.bin: %.s %.d
	@echo $(WINE) $(MWAS) $(MWASFLAGS) $(DEPFLAGS) -o $*.o $<
	@$(WINE) $(MWAS) $(MWASFLAGS) $(DEPFLAGS) -o $*.o $< || { rm -f $*.d; exit 1; }
	@$(call fixdep,$*.d)
	@$(SED) -i 's/\.o/.bin/' $*.d
	$(OBJCOPY) -O binary --file-alignment 4 $*.o $@
include $(wildcard $(EFFECT_SCRIPT_DEPS))
else
$(EFFECT_SCRIPT_BINS): %.bin: %.s
	$(WINE) $(MWAS) $(MWASFLAGS) -o $*.o $<
	$(OBJCOPY) -O binary --file-alignment 4 $*.o $@
endif

$(EFFECT_SCRIPT_NARC): $(EFFECT_SCRIPT_BINS) include/expansion_config.h
	$(if $(EXPANDED_SPECIES_ON),,$(RM) $(EFFECT_SCRIPT_EXPANDED))
	$(NARC) -cf $@ --index-namespace $(EFFECT_SCRIPT_DIR)

clean-effect-seq:
	$(RM) $(EFFECT_SCRIPT_NARC) $(EFFECT_SCRIPT_BINS) $(EFFECT_SCRIPT_OBJS) $(EFFECT_SCRIPT_DEPS)

.PHONY: clean-effect-seq
clean-filesystem: clean-effect-seq
