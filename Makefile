BLC_BIN ?= blc-diagram
PNG_BIN ?= blc-png
AIT_DIR ?= .
GHC_FLAGS ?= -O2 -Wno-x-partial

all: $(BLC_BIN) $(PNG_BIN)

$(BLC_BIN): src/Main.lhs $(AIT_DIR)/Lambda.lhs $(AIT_DIR)/AIT.lhs
	cp $(AIT_DIR)/Lambda.lhs $(AIT_DIR)/AIT.lhs .
	ghc $(GHC_FLAGS) --make src/Main.lhs -o $(BLC_BIN)

$(PNG_BIN): src/pbm2png.c
	$(CC) -O3 -Wall -Wextra src/pbm2png.c -lz -o $(PNG_BIN)

clean:
	rm -f $(BLC_BIN) $(PNG_BIN) Main.o Main.hi AIT.o AIT.hi Lambda.o Lambda.hi Lambda.lhs AIT.lhs

.PHONY: all clean
