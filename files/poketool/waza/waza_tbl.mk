WAZA_TBL_NARC := files/poketool/waza/waza_tbl.narc
WAZA_TBL_JSON := files/poketool/waza/waza_tbl.json
WAZA_TBL_TEMPLATE := files/poketool/waza/waza_tbl.json.txt

$(WAZA_TBL_NARC): %.narc: $(WAZA_TBL_JSON) $(WAZA_TBL_TEMPLATE) include/move.h include/constants/moves.h include/constants/move_effects.h include/expansion_config.h
	$(JSONPROC) $(WAZA_TBL_JSON) $(WAZA_TBL_TEMPLATE) $*.c
	$(WINE) $(MWCC) $(MWCFLAGS) -c -o $*.o $*.c
	$(O2NARC) $*.o $@ -p 0x00
	@$(RM) $*.o $*.c

$(WAZA_TBL_NARC): MWCFLAGS += -include global.h
$(WAZA_TBL_JSON): | $(WORK_DIR)/include/global.h

clean-waza-tbl:
	$(RM) $(WAZA_TBL_NARC)

.PHONY: clean-waza-tbl
clean-filesystem: clean-waza-tbl
