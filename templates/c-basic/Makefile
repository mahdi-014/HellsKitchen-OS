CC      := gcc
CSTD    := -std=c17
WARN    := -Wall -Wextra -Wpedantic -Wshadow
TARGET  := app

.PHONY: all debug release run clean

all: debug

debug:
	$(CC) $(CSTD) $(WARN) -g -O0 main.c -o $(TARGET)

release:
	$(CC) $(CSTD) $(WARN) -O2 -DNDEBUG main.c -o $(TARGET)

run: debug
	./$(TARGET)

clean:
	rm -f $(TARGET) *.o
