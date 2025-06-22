CC = gcc
CFLAGS = -Wall -Wextra -std=c11 -Iinclude -g
SRC = $(wildcard src/*.c)
OBJ = $(SRC:.c=.o)
TARGET = main

all: $(TARGET)

$(TARGET): $(OBJ)
	$(CC) $(CFLAGS) -o $@ $^

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

test: $(TARGET)
	./test/test_main.sh

clean:
	rm -f src/*.o $(TARGET)

.PHONY: all test clean
