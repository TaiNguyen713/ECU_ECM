CC       = gcc
CFLAGS   = -std=c17 -Wall -Wextra -Wpedantic -Wconversion -Wshadow -Werror -g -Iinclude
BUILD    = build
BIN      = $(BUILD)/vdiag
CORE_SRC = $(wildcard src/core/*.c)
PC_SRC   = $(wildcard src/pc/*.c)
HDRS     = $(wildcard include/*.h src/pc/*.h)

all: $(BIN)

$(BIN): $(CORE_SRC) $(PC_SRC) $(HDRS)
	@mkdir -p $(BUILD)
	$(CC) $(CFLAGS) $(CORE_SRC) $(PC_SRC) -o $@

run: $(BIN)
	./$(BIN)

test: $(BIN)
	CC="$(CC)" CFLAGS="$(CFLAGS)" sh tests/run.sh $(BIN)

asan:
	$(MAKE) clean
	$(MAKE) test CFLAGS="$(CFLAGS) -fsanitize=address,undefined -fno-sanitize-recover=all"
	$(MAKE) clean

clean:
	rm -rf $(BUILD)

.PHONY: all run test asan clean
