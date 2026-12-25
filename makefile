# Folders of the two projects this one uses. Their sources are compiled from there, so that the current versions are verified
RMOBTB ?= ../rmobTB
RMOBPROBE ?= ../rmobProbe

CC = clang-18
CFLAGS = -O3 -std=gnu23 -Wall -Wextra -Wshadow -mbmi -mbmi2 -mpopcnt -mavx2 -flto=full

# Memory for decompressed blocks in MB. 0 keeps all the blocks needed by the table being verified, which is much faster
CACHE_MB ?= 0

GENERATOR = $(addprefix $(RMOBTB)/,board.c movegen.c tb.c types.c)
PROBE = $(RMOBPROBE)/rmobprobe.c

rmob-verify: verify.c $(GENERATOR) $(PROBE) $(wildcard $(RMOBTB)/*.h) $(RMOBPROBE)/rmobprobe.h makefile
	$(CC) $(CFLAGS) -DRMOB_CACHE_MB=$(CACHE_MB) -I$(RMOBTB) -I$(RMOBPROBE) verify.c $(GENERATOR) $(PROBE) -llzma -lnuma -lpthread -o $@

clean:
	rm -f rmob-verify

.PHONY: clean
