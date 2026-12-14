## GEN5_BATTLE=1 only: Black 2's data for the port of its battle engine (docs/bw2_battle_port) ##

# Black 2 (USA), dumped by the user. Its data is copied into the ROM at build time and never committed.
B2_BASEROM      ?= baserom_b2_us.nds
B2_BASEROM_SHA1 := e51e6dfb8678a3d19dcd2a10691b96a569ca0abb

# Black 2's archives the ported code reads, by their path in Black 2's ROM. They go into HeartGold's file
# system under b2/, where src/battle_gen5/bw2_arc_paths.c points the archive IDs.
B2_ARCHIVES := \
	a/0/0/2 \
	a/0/0/7 \
	a/0/1/6 \
	a/0/1/7 \
	a/0/1/8 \
	a/0/1/9 \
	a/0/2/1 \
	a/0/2/3 \
	a/0/2/4 \
	a/1/6/9

# Black 2's data doesn't fit in the 6.9 MB HeartGold's 1 Gbit card leaves free: a 2 Gbit card, which emulators and
# flash carts take
ROM_SIZE := 2G

B2_FILES := $(addprefix files/b2/,$(B2_ARCHIVES))
NITROFS_FILES += $(B2_FILES)
PROJECT_CLEAN_TARGETS += files/b2

$(BUILD_DIR)/b2_baserom.ok: $(B2_BASEROM)
	@echo "$(B2_BASEROM_SHA1)  $<" | $(SHA1SUM) --quiet -c - || { echo "$<: not Black 2 (USA): see INSTALL.md" >&2; exit 1; }
	@touch $@

$(B2_FILES) &: $(BUILD_DIR)/b2_baserom.ok tools/bw2_port/nds_extract.py
	python3 tools/bw2_port/nds_extract.py $(B2_BASEROM) files/b2 $(B2_ARCHIVES)

$(ROM): $(B2_FILES)
