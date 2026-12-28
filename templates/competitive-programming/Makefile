CXX     := g++
CXXSTD  := -std=c++20
WARN    := -Wall -Wextra -Wshadow -Wconversion

.PHONY: debug release run clean

debug:
	$(CXX) $(CXXSTD) $(WARN) -g -O0 -fsanitize=address,undefined solution.cpp -o solution

release:
	$(CXX) $(CXXSTD) $(WARN) -O2 solution.cpp -o solution

run: debug
	./solution < input.txt

clean:
	rm -f solution
