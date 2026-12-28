CXX     := g++
CXXSTD  := -std=c++20
WARN    := -Wall -Wextra -Wpedantic -Wshadow
TARGET  := app

.PHONY: all debug release run clean

all: debug

debug:
	$(CXX) $(CXXSTD) $(WARN) -g -O0 main.cpp -o $(TARGET)

release:
	$(CXX) $(CXXSTD) $(WARN) -O2 -DNDEBUG main.cpp -o $(TARGET)

run: debug
	./$(TARGET)

clean:
	rm -f $(TARGET) *.o
