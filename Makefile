SHELL=bash

CC = clang
CFLAGS += -g -Wall -Wextra -Wpedantic -Wl,/SUBSYSTEM:WINDOWS
OBJECTS = target/main.o
LINK_WITH = user32.lib

.PHONY: all clean
all: target/emulate_trackpad_zoom.exe
clean:
	rm -rf target

VC_ENV = target/vc_env.env
WITH_VC_ENV = bash tools/env_f.sh $(VC_ENV)
$(VC_ENV): tools/build_vc_env.sh
	./buildutil.sh > $@

target/emulate_trackpad_zoom.exe: $(OBJECTS) $(VC_ENV)
	@mkdir -p "target"
	$(WITH_VC_ENV) $(CC) $(CFLAGS) $(filter-out $(VC_ENV),$^) $(addprefix -l,$(LINK_WITH)) -o $@

target/%.o: %.c
	@mkdir -p "target"
	$(CC) $(CFLAGS) -c $< -o $@
