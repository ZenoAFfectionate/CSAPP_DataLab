# CS:APP Data Lab - Experiment Report

## 1. Overview

The **Data Lab** is a programming assignment from *Computer Systems: A Programmer's Perspective* (CS:APP). The goal is to implement a set of bit-manipulation functions using a highly restricted subset of C operators. This enforces a deep understanding of two's complement integer representation, bitwise operations, and IEEE 754 floating-point encoding.

All solutions are implemented in `code/bits.c`. Each function is subject to strict coding rules:

- **Integer puzzles**: Only operators `! ~ & ^ | + << >>` are allowed (some puzzles restrict this further). No control flow (`if`, `while`, `for`), no macros, no function calls, no casting, no data types other than `int`, and constants must fit in 8 bits (`0x00`-`0xFF`).
- **Floating-point puzzles**: Loops and conditionals are allowed. Both `int` and `unsigned` types are permitted with arbitrary constants. No casting, no floating-point types.

## 2. Project Structure

```
CSAPP_DataLab/
├── code/                # Core solution code
│   ├── bits.c           # Student implementations (13 functions)
│   └── bits.h           # Function declarations
├── test/                # Test harness
│   ├── btest.c          # Main test driver program
│   ├── btest.h          # Test harness type definitions
│   ├── tests.c          # Reference implementations for correctness checking
│   └── decl.c           # Test case registration table
├── util/                # Helper utilities
│   ├── ishow.c          # Integer representation display tool
│   └── fshow.c          # Floating-point representation display tool
├── dlc                  # Data Lab Checker (rule compliance compiler)
├── driver.pl            # Autograding driver script
├── Driverhdrs.pm        # Perl module for driver
├── Driverlib.pm         # Perl module for driver
├── Makefile             # Build system
└── README.md            # This file
```

## 3. Function Implementations

### 3.1 Rating 1

#### `bitXor(x, y)` - XOR using only `~` and `&`

| Property | Value |
|----------|-------|
| Legal ops | `~ &` |
| Max ops | 14 |

**Implementation:**

```c
return (~(x & y)) & (~(~x & ~y));
```

**Explanation:**

This applies De Morgan's laws to express XOR purely through NAND-style operations:

- `x ^ y` equals "x and y are not both 1" AND "x and y are not both 0".
- `~(x & y)` gives 1 wherever x and y are **not both 1** (NAND).
- `~(~x & ~y)` gives 1 wherever x and y are **not both 0** (NOR, then negated = OR).
- The AND of these two conditions yields exactly `x ^ y`.

Formally: `x ^ y = ~(x & y) & ~(~x & ~y)` = `~(x & y) & (x | y)`.

---

#### `tmin()` - Return the minimum two's complement integer

| Property | Value |
|----------|-------|
| Legal ops | `! ~ & ^ \| + << >>` |
| Max ops | 4 |

**Implementation:**

```c
return 0x1 << 31;
```

**Explanation:**

In 32-bit two's complement, the minimum value is `0x80000000` (only the sign bit set). This is simply `1` shifted left by 31 positions.

---

### 3.2 Rating 2

#### `isTmax(x)` - Test if x is the maximum two's complement integer

| Property | Value |
|----------|-------|
| Legal ops | `! ~ & ^ \| +` |
| Max ops | 10 |

**Implementation:**

```c
return (!(x ^ ~(x + 1))) & !!(x + 1);
```

**Explanation:**

`Tmax = 0x7FFFFFFF`. A key property: `Tmax + 1 = 0x80000000 = Tmin`, and `~Tmax = Tmin`. So `~(x+1) == x` holds for `Tmax`.

However, `x = -1` (`0xFFFFFFFF`) also satisfies this property since `-1 + 1 = 0` and `~0 = -1`. The second clause `!!(x + 1)` excludes this case: it is 0 when `x = -1` (because `x + 1 = 0`), and 1 otherwise.

---

#### `allOddBits(x)` - Test if all odd-numbered bits are set to 1

| Property | Value |
|----------|-------|
| Legal ops | `! ~ & ^ \| + << >>` |
| Max ops | 12 |

**Implementation:**

```c
int mask = 0xAA;
mask = (mask << 8) | mask;       // 0xAAAA
mask = (mask << 16) | mask;      // 0xAAAAAAAA
return !((x & mask) ^ mask);
```

**Explanation:**

The odd-bit mask `0xAAAAAAAA` has a 1 in every odd position (bits 1, 3, 5, ..., 31). Since constants are limited to 8 bits, the mask is built incrementally by duplication.

`x & mask` extracts only the odd bits of `x`. If all odd bits are set, this equals `mask` itself, so `(x & mask) ^ mask == 0`, and `!0 == 1`.

---

#### `negate(x)` - Return `-x`

| Property | Value |
|----------|-------|
| Legal ops | `! ~ & ^ \| + << >>` |
| Max ops | 5 |

**Implementation:**

```c
return (~x) + 1;
```

**Explanation:**

In two's complement, `-x = ~x + 1`. This is the standard negation identity: flipping all bits gives the one's complement (`-x - 1`), then adding 1 yields the two's complement (`-x`).

---

### 3.3 Rating 3

#### `isAsciiDigit(x)` - Test if `0x30 <= x <= 0x39`

| Property | Value |
|----------|-------|
| Legal ops | `! ~ & ^ \| + << >>` |
| Max ops | 15 |

**Implementation:**

```c
int lower = !((x + ((~0x30) + 1)) >> 31);  // x >= 0x30
int upper = !((0x39 + ((~x) + 1)) >> 31);  // x <= 0x39
return lower & upper;
```

**Explanation:**

The approach computes `x - 0x30` and `0x39 - x` using the negation trick (`-a = ~a + 1`), then checks the sign bit of each result:

- `x - 0x30 >= 0` means x is at least `0x30`. The sign bit (bit 31) is 0 for non-negative, so `!(result >> 31)` gives 1.
- `0x39 - x >= 0` means x is at most `0x39`. Same sign-bit check.

Both conditions must hold simultaneously.

---

#### `conditional(x, y, z)` - Implement `x ? y : z`

| Property | Value |
|----------|-------|
| Legal ops | `! ~ & ^ \| << >>` |
| Max ops | 16 |

**Implementation:**

```c
int mask = (!!x << 31) >> 31;
return (y & mask) | (z & ~mask);
```

**Explanation:**

The key insight is to create an all-ones or all-zeros mask based on whether `x` is nonzero:

1. `!!x` normalizes x to 0 or 1.
2. `!!x << 31` places this bit in the sign position.
3. Arithmetic right shift `>> 31` replicates the sign bit across all 32 bits, producing `0xFFFFFFFF` (if x != 0) or `0x00000000` (if x == 0).

Then `(y & mask) | (z & ~mask)` selects y when the mask is all-ones, or z when all-zeros.

---

#### `isLessOrEqual(x, y)` - Test if `x <= y`

| Property | Value |
|----------|-------|
| Legal ops | `! ~ & ^ \| + << >>` |
| Max ops | 24 |

**Implementation:**

```c
int signx = (x >> 31) & 0x1;
int signy = (y >> 31) & 0x1;
int s1 = (signx ^ (signy ^ 1)) & ((x + (~y)) >> 31);
int s2 = (signx & (signy ^ 1));
return s1 | s2;
```

**Explanation:**

Direct subtraction `x - y` can overflow when x and y have different signs, so two cases are handled separately:

- **Same sign** (`s1`): `signx == signy`. Compute `x - y - 1 = x + ~y` (since `~y = -y - 1`). If the result is negative (sign bit = 1), then `x - y - 1 < 0`, which means `x <= y`. The condition `signx ^ (signy ^ 1)` is 1 when signs are identical.
- **Different sign** (`s2`): If `x` is negative and `y` is non-negative, then `x <= y` trivially. This is `signx & ~signy`.

---

### 3.4 Rating 4

#### `logicalNeg(x)` - Implement `!x` without using `!`

| Property | Value |
|----------|-------|
| Legal ops | `~ & ^ \| + << >>` |
| Max ops | 12 |

**Implementation:**

```c
int pos_sign = (x >> 31) & 0x1;
int neg_sign = (((~x) + 1) >> 31) & 0x1;
return (pos_sign ^ 1) & (neg_sign ^ 1);
```

**Explanation:**

Zero is the only integer where both `x` and `-x` have a sign bit of 0 (since `+0 = -0 = 0`). For any nonzero value, at least one of `x` or `-x` is negative.

- `pos_sign`: sign bit of x.
- `neg_sign`: sign bit of `-x` (computed as `~x + 1`).
- If both are 0, x must be 0, and the result is 1. Otherwise, at least one is 1 and the AND produces 0.

Note: `Tmin` (`0x80000000`) is its own negation, but its sign bit is 1, so it correctly returns 0.

---

#### `howManyBits(x)` - Minimum bits to represent x in two's complement

| Property | Value |
|----------|-------|
| Legal ops | `! ~ & ^ \| + << >>` |
| Max ops | 90 |

**Implementation:**

```c
int b16, b8, b4, b2, b1;
x = (x >> 31) ^ x;
b16 = (!!(x >> 16)) << 4; x >>= b16;
b8  = (!!(x >>  8)) << 3; x >>= b8;
b4  = (!!(x >>  4)) << 2; x >>= b4;
b2  = (!!(x >>  2)) << 1; x >>= b2;
b1  = (!!(x >>  1)) << 0; x >>= b1;
return b16 + b8 + b4 + b2 + b1 + x + 1;
```

**Explanation:**

The idea is to find the position of the highest set bit, then add 1 for the sign bit.

**Step 1 - Normalization:** `x = (x >> 31) ^ x`. For non-negative x, the arithmetic right shift produces 0, so x is unchanged. For negative x, it produces `0xFFFFFFFF`, so `x ^ 0xFFFFFFFF = ~x`. This transforms the problem into: "find the highest set bit position" for both positive and negative numbers uniformly.

**Step 2 - Binary search:** A divide-and-conquer approach finds the highest set bit:

- Check if any bit in the upper 16 bits is set. If yes, `b16 = 16` and shift right by 16 to examine those bits. Otherwise, `b16 = 0`.
- Repeat for the next 8, 4, 2, and 1 bits.
- Accumulate all offsets. Add the remaining bit (`x`) and +1 for the sign bit.

**Example:** `howManyBits(12)`: 12 = `0b01100` needs 5 bits. After normalization, x = 12. Binary search finds highest bit at position 3, total = 3 + 0 + 1 + 0 + 0 + 0 + 1 = 5.

---

### 3.5 Floating-Point Puzzles

#### `floatScale2(uf)` - Return `2 * f`

| Property | Value |
|----------|-------|
| Legal ops | Any integer/unsigned ops, `if`, `while` |
| Max ops | 30 |

**Implementation:**

```c
unsigned s = (uf & 0x80000000);
unsigned e = (uf & 0x7f800000);
unsigned f = (uf & 0x007FFFFF);
uf = uf & 0x7FFFFFFF;

if (e == 0x7f800000 || uf == 0x00000000)
    return s | uf;

if (e == 0) {
    if ((f >> 22) == 1) {
        e = (1 << 23);
        f = (f << 1) & 0x007FFFFF;
        return s | e | f;
    }
    return s | (f << 1);
}

e += (1 << 23);
return s | e | f;
```

**Explanation:**

IEEE 754 single-precision: 1 sign bit, 8 exponent bits, 23 fraction bits.

Three cases for `2 * f`:

1. **Special values (INF, NaN, zero):** Return as-is. If `exp == 0xFF` (INF/NaN) or the value is +/-0, no change.
2. **Denormalized** (`exp == 0`): The value is `(-1)^s * 0.frac * 2^(-126)`. Doubling means left-shifting the fraction. If the leading fraction bit flows into the exponent field (bit 22 is 1), the number transitions to normalized form: set `exp = 1` and shift the fraction left (discarding the overflow bit).
3. **Normalized** (`0 < exp < 0xFF`): Doubling simply increments the exponent by 1. The fraction stays the same.

---

#### `floatFloat2Int(uf)` - Convert float to int via `(int) f`

| Property | Value |
|----------|-------|
| Legal ops | Any integer/unsigned ops, `if`, `while` |
| Max ops | 30 |

**Implementation:**

```c
unsigned s = (uf & 0x80000000);
unsigned e = (uf >> 23) & 0xFF;
unsigned r = (uf & 0x7FFFFF) | (1 << 23);
unsigned t;
uf = uf & 0x7FFFFFFF;

if (e < 127)        return 0x0;

if (e >= 150) {
    t = e - 150;
    if (t < 8) {
        r = r << t;
        return (s == 0) ? +r : -r;
    }
    return 0x80000000;
}

r = r >> (150 - e);
return (s == 0) ? +r : -r;
```

**Explanation:**

The float value is `(-1)^s * 1.frac * 2^(e-127)` (for normalized numbers).

- **|f| < 1.0** (`e < 127`): The exponent is negative, so the value rounds to 0.
- **e >= 150** (i.e., `E = e - 127 >= 23`): The fraction has 23 bits. When E >= 23, all fraction bits contribute to the integer part, and we need to shift left by `E - 23 = e - 150`. If this shift is >= 8 (i.e., the result needs > 31 bits), it overflows, so return `0x80000000`.
- **127 <= e < 150** (i.e., `0 <= E < 23`): Some fraction bits are discarded (truncation). Right-shift the significand `r = 1.frac` by `23 - E = 150 - e`.

Finally, apply the sign.

---

#### `floatPower2(x)` - Return `2.0^x` as a float bit pattern

| Property | Value |
|----------|-------|
| Legal ops | Any integer/unsigned ops, `if`, `while` |
| Max ops | 30 |

**Implementation:**

```c
int e = x + 127;

if (e >= 1 && e <= 254)
    return e << 23;

if (e <= 0) {
    if (x >= -149)
        return 1 << (149 + x);
    return 0;
}

return 0x7F800000;  // +INF
```

**Explanation:**

`2.0^x` has significand 1.0 (fraction = 0), so the bit pattern depends only on the exponent.

- **Normalized range** (`1 <= e <= 254`, i.e., `-126 <= x <= 127`): The biased exponent is `e = x + 127`. The bit pattern is simply `e << 23` with zero fraction.
- **Denormalized range** (`e <= 0`, i.e., `x <= -127`): Denormalized values are `0.frac * 2^(-126)`. To represent `2^x`, we need a single 1-bit at position `x + 126` in the fraction (counting from bit 22 down to bit 0). Equivalently, `1 << (x + 149)`. The minimum representable power is `2^(-149)` (bit 0 of fraction). Below that, return 0 (underflow).
- **Overflow** (`e > 254`, i.e., `x > 127`): Return `+INF = 0x7F800000`.

## 4. Test Results

All 13 functions pass the test suite with a perfect score:

```
Score   Rating  Errors  Function
 1       1       0      bitXor
 1       1       0      tmin
 1       1       0      isTmax
 2       2       0      allOddBits
 2       2       0      negate
 3       3       0      isAsciiDigit
 3       3       0      conditional
 3       3       0      isLessOrEqual
 4       4       0      logicalNeg
 4       4       0      howManyBits
 4       4       0      floatScale2
 4       4       0      floatFloat2Int
 4       4       0      floatPower2
Total points: 36/36
```

## 5. Build and Test Instructions

### Prerequisites

- GCC with 32-bit support (`gcc -m32`). On 64-bit systems, install the multilib package:
  ```bash
  # Ubuntu/Debian
  sudo apt-get install gcc-multilib

  # Fedora
  sudo dnf install glibc-devel.i686
  ```

### Build

```bash
# Build all targets (btest, fshow, ishow)
make

# Build only the test harness
make btest

# Clean all compiled files
make clean
```

### Run Tests

```bash
# Run all tests (builds btest if needed)
make test

# Or manually:
./btest
```

**Test a specific function:**

```bash
./btest -f bitXor
./btest -f howManyBits
./btest -f floatScale2
```

**Test a specific function with specific arguments:**

```bash
./btest -f bitXor -1 4 -2 5
./btest -f conditional -1 2 -2 4 -3 5
```

**Compact output (for grading):**

```bash
./btest -g
```

### Check Coding Rule Compliance

```bash
# Check if solutions conform to coding rules
make check

# Show operator count for each function
make count
```

### Utility Tools

```bash
# Display integer representation
./ishow 0x27
# Output: Hex = 0x00000027, Signed = 39, Unsigned = 39

# Display floating-point representation
./fshow 0x15213243
# Output: Floating point value 3.255334057e-26
#         Bit Representation 0x15213243, sign = 0, exponent = 0x2a, fraction = 0x213243
#         Normalized.  +1.2593463659 X 2^(-85)

./fshow 15213243
# Interprets as decimal and shows its float representation
```
