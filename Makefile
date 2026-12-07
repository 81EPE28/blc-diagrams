BLC_BIN ?= blc
PNG_BIN ?= blc-png
AIT_DIR ?= .
GHC_FLAGS ?= -O2 -Wall -Wno-x-partial -Wno-unused-imports -isrc

all: $(BLC_BIN) $(PNG_BIN)

$(BLC_BIN): src/blc.hs src/Cli.hs src/Render.hs $(AIT_DIR)/Lambda.lhs $(AIT_DIR)/AIT.lhs
	cp $(AIT_DIR)/Lambda.lhs $(AIT_DIR)/AIT.lhs .
	ghc $(GHC_FLAGS) --make src/blc.hs -o $(BLC_BIN)

$(PNG_BIN): src/png_encode.c
	$(CC) -O3 -Wall -Wextra src/png_encode.c -lz -o $(PNG_BIN)

clean:
	rm -f $(BLC_BIN) $(PNG_BIN) *.o *.hi src/*.o src/*.hi Lambda.lhs AIT.lhs

.PHONY: all clean
