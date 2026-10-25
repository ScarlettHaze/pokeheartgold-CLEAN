PERFORMANCE_NARC := files/poketool/personal/performance.narc
PERFORMANCE_JSON := files/poketool/personal/performance.json
PERFORMANCE_TEMPLATE := files/poketool/personal/performance.json.txt

$(PERFORMANCE_NARC): %.narc: $(call species_data,$(PERFORMANCE_JSON)) $(PERFORMANCE_TEMPLATE) $(SPECIES_DATA_DEPS)
	$(JSONPROC) $< $(PERFORMANCE_TEMPLATE) $*.c
	$(WINE) $(MWCC) $(MWCFLAGS) -c -o $*.o $*.c
	$(O2NARC) $*.o $@ -p 0x00
	@$(RM) $*.o $*.c

$(PERFORMANCE_NARC): MWCFLAGS += -include global.h
$(PERFORMANCE_JSON): | $(WORK_DIR)/include/global.h

clean-performance:
	$(RM) $(PERFORMANCE_NARC)

.PHONY: clean-performance
clean-filesystem: clean-performance
