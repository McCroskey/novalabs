OPENSCAD ?= openscad
FSTL     ?= fstl

BIN_DIR := bin
SRCS    := mount.scad fit_test.scad
STLS    := $(SRCS:%.scad=$(BIN_DIR)/%.stl)
DEPS    := $(STLS:.stl=.d)

# Model opened by `make view`, e.g. `make view VIEW=fit_test`
VIEW ?= mount

.PHONY: all view clean

all: $(STLS)

# -d emits a Makefile-style dependency list so changes to include<>/use<>
# files trigger a rebuild.
$(BIN_DIR)/%.stl: %.scad | $(BIN_DIR)
	$(OPENSCAD) -o $@ -d $(@:.stl=.d) $<

$(BIN_DIR):
	mkdir -p $@

view: $(BIN_DIR)/$(VIEW).stl
	$(FSTL) $< &

clean:
	rm -rf $(BIN_DIR)

-include $(DEPS)
