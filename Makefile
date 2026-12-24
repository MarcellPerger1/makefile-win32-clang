SHELL=bash

CC = clang
# Remove -Wl,/SUBSYSTEM:WINDOWS is making a CLI app, keep it if making a GUI app
CFLAGS += -g -Wall -Wextra -Wpedantic -Wl,/SUBSYSTEM:WINDOWS

EXE = target/main.exe
# C files to compile will be those corresponding to these target .o files (i.e. foo/bar.c -> target/foo/bar.o)
OBJECTS = target/main.o
# Windows libraries to link with
LINK_WITH = user32.lib

.PHONY: all clean
all: $(EXE)
clean:
	rm -rf target

VC_ENV = target/vc_env.env
WITH_VC_ENV = bash tools/env_f.sh $(VC_ENV)
$(VC_ENV): tools/build_vc_env.sh
	bash tools/build_vc_env.sh > $(VC_ENV)

$(EXE): $(OBJECTS) $(VC_ENV)
	@mkdir -p "target"
	$(WITH_VC_ENV) $(CC) $(CFLAGS) $(OBJECTS) $(addprefix -l,$(LINK_WITH)) -o $(EXE)

target/%.o: %.c
	@mkdir -p "target"
	$(CC) $(CFLAGS) -c $< -o $@
