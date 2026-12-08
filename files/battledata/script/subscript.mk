#Use the assembler to build the effect scripts
BTL_SUBSCRIPT_SCRIPT_DIR   := files/battledata/script/subscript
BTL_SUBSCRIPT_SCRIPT_NARC  := $(BTL_SUBSCRIPT_SCRIPT_DIR).narc
BTL_SUBSCRIPT_SCRIPT_SRCS  := $(wildcard $(BTL_SUBSCRIPT_SCRIPT_DIR)/*.s)
BTL_SUBSCRIPT_SCRIPT_OBJS  := $(BTL_SUBSCRIPT_SCRIPT_SRCS:%.s=%.o)
BTL_SUBSCRIPT_SCRIPT_BINS  := $(BTL_SUBSCRIPT_SCRIPT_SRCS:%.s=%.bin)
BTL_SUBSCRIPT_SCRIPT_HEADS := $(BTL_SUBSCRIPT_SCRIPT_SRCS:%.s=%.h)

# GEN5_BATTLE_ITEMS: its subscripts (297 on) are only in the archive with the setting on.
BTL_SUBSCRIPT_SCRIPT_GEN5 := $(foreach n,0297_RockyHelmet 0298_AirBalloonPopped 0299_Gem 0300_RedCard 0301_EjectButton,$(BTL_SUBSCRIPT_SCRIPT_DIR)/subscript_$(n).bin)
ifeq ($(filter-out 0,$(call expansion_setting,GEN5_BATTLE_ITEMS)),)
BTL_SUBSCRIPT_SCRIPT_BINS := $(filter-out $(BTL_SUBSCRIPT_SCRIPT_GEN5),$(BTL_SUBSCRIPT_SCRIPT_BINS))
BTL_SUBSCRIPT_SCRIPT_GEN5_OFF := 1
endif

$(BTL_SUBSCRIPT_SCRIPT_BINS): MWASFLAGS += -DPM_ASM
ifeq ($(NODEP),)
BTL_SUBSCRIPT_SCRIPT_DEPS := $(BTL_SUBSCRIPT_SCRIPT_BINS:%.bin=%.d)
$(BTL_SUBSCRIPT_SCRIPT_DEPS):

$(BTL_SUBSCRIPT_SCRIPT_BINS): %.bin: %.s
$(BTL_SUBSCRIPT_SCRIPT_BINS): %.bin: %.s %.d
	@echo $(WINE) $(MWAS) $(MWASFLAGS) $(DEPFLAGS) -o $*.o $<
	@$(WINE) $(MWAS) $(MWASFLAGS) $(DEPFLAGS) -o $*.o $< || { rm -f $*.d; exit 1; }
	@$(call fixdep,$*.d)
	@$(SED) -i 's/\.o/.bin/' $*.d
	$(OBJCOPY) -O binary --file-alignment 4 $*.o $@
include $(wildcard $(BTL_SUBSCRIPT_SCRIPT_DEPS))
else
$(BTL_SUBSCRIPT_SCRIPT_BINS): %.bin: %.s
	$(WINE) $(MWAS) $(MWASFLAGS) -o $*.o $<
	$(OBJCOPY) -O binary --file-alignment 4 $*.o $@
endif

$(BTL_SUBSCRIPT_SCRIPT_NARC): $(BTL_SUBSCRIPT_SCRIPT_BINS) include/expansion_config.h
	$(if $(BTL_SUBSCRIPT_SCRIPT_GEN5_OFF),$(RM) $(BTL_SUBSCRIPT_SCRIPT_GEN5))
	$(NARC) -cf $@ --index-namespace $(BTL_SUBSCRIPT_SCRIPT_DIR)

clean-subscript:
	$(RM) $(BTL_SUBSCRIPT_SCRIPT_NARC) $(BTL_SUBSCRIPT_SCRIPT_BINS) $(BTL_SUBSCRIPT_SCRIPT_OBJS) $(BTL_SUBSCRIPT_SCRIPT_DEPS)

.PHONY: clean-subscript
clean-filesystem: clean-subscript
