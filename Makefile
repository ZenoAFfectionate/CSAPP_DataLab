#
# Makefile that builds btest and other helper programs for the CS:APP Data Lab
#
# Directory layout:
#   code/  - Core solution (bits.c, bits.h)
#   test/  - Test harness  (btest.c, btest.h, tests.c, decl.c)
#   util/  - Helper tools  (ishow.c, fshow.c)
#

CC = gcc
CFLAGS = -O -Wall -m32
LIBS = -lm
INCLUDES = -Icode -Itest

# Source files
BTEST_SRCS = code/bits.c test/btest.c test/decl.c test/tests.c
BTEST_HDRS = test/btest.h code/bits.h

all: btest fshow ishow

btest: $(BTEST_SRCS) $(BTEST_HDRS)
	$(CC) $(CFLAGS) $(INCLUDES) $(LIBS) -o btest $(BTEST_SRCS)

fshow: util/fshow.c
	$(CC) $(CFLAGS) -o fshow util/fshow.c

ishow: util/ishow.c
	$(CC) $(CFLAGS) -o ishow util/ishow.c

# Forces a recompile. Used by the driver program.
btestexplicit:
	$(CC) $(CFLAGS) $(INCLUDES) $(LIBS) -o btest $(BTEST_SRCS)

# Run all tests
test: btest
	./btest

# Check coding rules using dlc
check: code/bits.c
	./dlc code/bits.c

# Check operator count
count: code/bits.c
	./dlc -e code/bits.c

clean:
	rm -f *.o btest fshow ishow *~
