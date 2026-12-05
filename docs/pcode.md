# The pascal78 p-machine

The machine the pascal78 compiler targets and both interpreters run: `pmachine/` in sysl on the Mac, and
Bitty Pascal's interpreter in Bitty8 assembly on the Bitty 1000 (56 K RAM, 8 K ROM, an 8-bit CPU with
16-bit pointers). It is in the spirit of UCSD Pascal's p-System — a stack machine, byte-coded, with
swappable code segments — but the encoding, the frame layout and the file format are this page's own.
The language it serves is the Report's (Jensen and Wirth, *Pascal User Manual and Report*, 2nd
edition, 1978); where the Report leaves a meaning to the implementation (`mod` of a negative, the
case of `TRUE` and `FALSE` when written, the default field widths), this page decides it. UCSD Pascal's
`string[n]` and its routines are served too, as an extension (§ 6, Strings).

**Two interpreters that follow this page agree bit for bit**: on every byte a program writes, on every
value it computes (reals included), and on the trap that ends it, if one does. What is left to an
interpreter is named as such where it occurs (§ What an interpreter chooses), and a conforming program's
output never depends on it. The programs under `tests/pcode/` are the shared oracle.

## 1. Values

| Type | Size | Representation |
| --- | --- | --- |
| integer | 2 bytes | two's complement, −32768..32767, little-endian |
| char | 2 bytes on the stack, 1 in a packed array | its code, 0..255 |
| boolean | 2 bytes on the stack, 1 in a packed array | `false` = 0, `true` = 1; no other value |
| enumeration | as integer | its ordinal, 0.. |
| subrange | as its host type | the host's; range checked by `CHK` |
| real | 4 bytes | IEEE 754 binary32, little-endian (§ 7) |
| pointer | 2 bytes | a data address; `nil` = 0 |
| set | 32 bytes | elements 0..255; element `e` is bit `e mod 8` of byte `e div 8` |
| array, record | their elements in order | no padding and no alignment anywhere |
| packed array of char | 1 byte per element | the Report's string is one of these |
| string[n] | n + 1 bytes | UCSD's string, 1 ≤ n ≤ 255: the length byte L, then n bytes of which the first L are the characters |

**Words are little-endian and need no alignment.** A word may sit at any address.

**Packing** puts a char, a boolean, or a subrange or enumeration within 0..255 in one byte (read with
`LDB`, written with `STB`); nothing is packed into bits.

**A set is always 256 elements wide** (32 bytes on the stack), because `set of char` is the set a
Pascal program uses most and it needs exactly 0..255, and because one fixed size makes every set
operation one loop over 32 bytes with no length words. A set variable may be stored in fewer bytes:
`LDS n` and `STS n` move the first `n` bytes (1..32), so `set of 0..15` costs 2 bytes of storage.

## 2. The machine

**Data space.** One 64 KB byte-addressed space holds the constant pools, the heap, and the stack.
Address 0 is never valid data, which is what makes `nil` = 0 safe. The interpreter chooses the range it
uses (on the Mac 0x0100..0xFF00; on the Bitty 1000 what the system leaves free):

```
 low   ┌──────────────────────────┐
       │ constant pools, by segment│  loaded at program start
       ├──────────────────────────┤
       │ heap ↑                   │  grows up from the pools; NP is its top
       │                          │
       │ stack ↓                  │  grows down from the top; SP is its lowest used byte
 high  └──────────────────────────┘
```

**Code space** is separate: each segment's code is a byte array, and the PC is an offset into the
current segment's code. A program cannot read or write code.

**Registers.**

| Register | Holds |
| --- | --- |
| PC | the offset in the current segment's code of the next instruction |
| SEG, PROC | the current segment and procedure numbers |
| SP | the stack pointer: the lowest byte in use; a push decrements it first |
| MP | the mark pointer: the address of the current frame's mark |
| GP | the program block's MP, for the global opcodes |
| NP | the heap's top: the first byte above every heap block |

**The evaluation stack is the stack**: a push of a word is `SP ← SP − 2; [SP] ← w`, and a value of
n bytes on the stack is exactly its memory image at `SP .. SP+n−1`. So a real is pushed as its four
bytes, low first at SP, and a set as its 32 bytes, byte 0 at SP. Stack effects below are written
`a b → c` with `b` on top (at the lower address).

## 3. Procedures, frames and the static link

**Every procedure has a frame**, the program block included. Its layout, from MP upward:

```
 MP+0          static link   the MP of the frame of the procedure this one is declared in (0 for the program block)
 MP+2          dynamic link  the caller's MP (0 for the program block)
 MP+4          return PC     the caller's PC after the call
 MP+6          PROC          this frame's procedure number   (byte)
 MP+7          SEG           this frame's segment number     (byte)
 MP+8 ..       locals        L bytes (the procedure table's local size), zero-filled by the call
 MP+8+L ..     parameters    P bytes the caller pushed (the table's parameter size)
```

A local or parameter is addressed by its offset from MP, which the compiler knows: the first local is
at 8, the parameters start at 8 + L. Where the parameters sit is the compiler's business; the machine
only knows that the caller pushed P bytes. The program block's locals are the globals, reached through
GP from anywhere.

**Non-local variables are reached through the static link** — a chain walk, not a display. A
variable `d` levels out is found by following the static link `d` times from MP, so `LDI d o` walks d
links. The reasons: a call stores one word, where a display has to be saved and restored on every call
and every return (and is wrong after a non-local `goto` unless that restores it too); a procedure
passed as a parameter is just (static link, procedure number), with nothing to rebuild; and the walk
is rare in practice — locals and globals, the two common cases, have their own opcodes and walk
nothing. On an 8-bit machine the walk is a three-instruction loop.

**Levels.** The program block is at level 1; a procedure declared in a level-n procedure is at level
n+1. The procedure table records each procedure's level, and that is all a call needs: calling a
procedure at level `l` from a frame at level `c` takes the static link `c − l + 1` links up from MP
(0 links: MP itself, for a procedure declared in the caller). A call to a level below 2, or to a level
above `c + 1`, traps `CALL`.

**A call** (`CALL`, `CXP`, `CALLF`): with the arguments already pushed,

1. find the callee (a segment or procedure number that does not exist traps `CALL`) and its static link;
2. check room: if `SP − L − 8 < NP + 512` (computed without wrapping) trap `STACK`;
3. `SP ← SP − L`, zero those L bytes; push the mark (static link, MP, the return PC, PROC, SEG) so
   that it sits at the new SP; `MP ← SP`; `SEG, PROC ← the callee`; `PC ← its entry`.

**A return** `RET n` moves the top n words (the function result, n = 0 for a procedure, 1 for an
ordinal or pointer, 2 for a real) out of the way, sets `SP ← MP + 8 + L + P` (dropping the frame and
the arguments), restores `MP`, `PC`, `SEG` and `PROC` from the mark and the caller's mark, and pushes
the n words back. A return whose dynamic link is 0 — from the program block — **halts** the program
normally. A return, a non-local `goto` and an exit release the file handles of the frames they drop
(§ 9).

**Evaluation-stack headroom.** The call checks for 512 bytes of room beyond the frame; within one
procedure the compiler keeps the evaluation stack under 512 bytes (16 sets). No push checks for room,
so that a push is a push on the 8-bit machine.

**Program start.** The interpreter loads the file (§ 8), places the pools, sets NP to the first byte
above them and SP to the top of its data space, and calls the entry procedure, which must be at
level 1 with no parameters, as a call with static link 0 and dynamic link 0.

**A non-local `goto`** (`LJP d t`) leaves the current frame for the frame `d` static links up, F:
`MP ← F`, `SP ← F` (that frame's evaluation stack is empty at a statement label), `PROC, SEG ← [F+6],
[F+7]`, `PC ← t`. Every frame below F is abandoned.

**An exit** (`XIT p`, UCSD's `exit(name)` and `halt`) makes the most recent activation of procedure
`p` of the current segment the current frame, so that the code after the `XIT` can return from it.
The frame F is found by walking the dynamic chain: F starts at MP; while `[F+6] ≠ p` or `[F+7] ≠
SEG`, `F ← [F+2]`, and an F of 0 — the program block's frame passed without a match — traps `CALL`.
Then `MP ← F`, `SP ← F` (F's evaluation stack is discarded), `PROC ← p`, and the handles of the frames
dropped are released (§ 9). SEG is unchanged and PC is not: execution continues at the instruction
after the `XIT`, in the current segment's code, with F's frame current. Every frame below F is
abandoned. The compiler follows an `XIT` with F's own return sequence — `RET 0`, or the function's
result loaded from F's locals and `RET 1` or `RET 2` — so a function exited this way returns its result
as assigned so far, and an `XIT` to the program block followed by `RET 0` halts.

**Variable parameters** are addresses: the caller pushes the variable's address (`LLA`, `LGA`, `LIA`,
`IXA`, `INCA` …) and the callee reads through it (`LDL o; IND 0`). A value parameter that is an
array or a record is also passed as an address and copied by the callee into a local with `MOV`; a
real is passed as its two words and a set as its sixteen, which the callee uses where they lie — the
compiler's convention, not the machine's.

**A procedure value** — a procedure or function passed as a parameter — is two words, pushed by `LPA`
or `LXPA`: the static link the call will use (below), then `SEG × 256 + PROC` (on top). `CALLF` pops
the pair and calls with that static link, so a procedure passed outwards still sees its own
environment.

## 4. Instruction encoding

An instruction is a one-byte opcode followed by its operands:

| Operand | Bytes | Value |
| --- | --- | --- |
| `ub` | 1 | unsigned byte, 0..255 |
| `B` | 1 or 2 | "big": a first byte under 0x80 is the value (0..127); otherwise the value is `(first & 0x7F) × 256 + second`, 0..32767. The assembler writes the short form whenever it fits, and an interpreter accepts either form for any value |
| `W` | 2 | a word, low byte first |
| `R` | 4 | a binary32, low byte first |
| `J` | 2 | a signed word, low byte first: the jump target is the offset after the instruction plus this |

All address arithmetic (`INCA`, `IXA`, `IND`'s offset, the opcodes that add an offset to MP or GP)
wraps modulo 65536 and never traps. **Every opcode that reads or writes through a popped address traps
`NIL` when that address is 0**, before any offset is added: `IND`, `STO`, `LDB`, `STB`, `LDM`, `STM`,
`MOV` (either address), `LDS`, `STS`, the `…M` comparisons, the string opcodes `SAS` .. `SPLT`, `NEW`,
`DSP`, and the services that read or write memory. An address computed from a valid one never becomes 0 in a conforming program, and
`CHKN` checks a pointer that is about to be offset without being read.

## 5. Traps

A trap ends the program. The interpreter writes one line to the error stream and stops:

```
p-machine trap: RANGE at segment 0 proc 2 pc 0x0013 op 0x1E
```

naming the reason, the segment and procedure, the offset of the trapping instruction's opcode in that
segment's code, and the opcode. Output written before the trap stays written. The Mac interpreter exits
with status 2 after a trap.

| Reason | Name | Raised by |
| --- | --- | --- |
| 1 | `OVERFLOW` | integer arithmetic whose result is outside −32768..32767 |
| 2 | `DIVZERO` | `DVI`, `MODI` or `DVR` by zero |
| 3 | `MODULUS` | `MODI` by a negative divisor |
| 4 | `RANGE` | `CHK`; a string index or position outside the string (`SIX`, `SCPY`, `SDEL`, `SINS`) |
| 5 | `NIL` | an access through address 0; `CHKN`; `DSP` of nil |
| 6 | `SETRANGE` | a set element outside 0..255; `STS` of a set with an element beyond its storage |
| 7 | `CASE` | `XJP` with no matching label |
| 8 | `REALOVERFLOW` | a real operation whose result is an infinity or a NaN |
| 9 | `REALDOMAIN` | `sqrt` of a negative, `ln` of a non-positive |
| 10 | `CONVERT` | `TNC` or `RND` whose result is outside the integer range |
| 11 | `STACK` | a call with no room for its frame and 512 bytes |
| 12 | `HEAP` | `NEW` with no room |
| 13 | `INPUT` | `RDI` or `RDR` finding no number, or one out of range |
| 14 | `EOF` | a read at the end of the input or of a file being inspected (§ 9) |
| 15 | `OPCODE` | an undefined opcode, or an operand outside its range |
| 16 | `CALL` | a call to a procedure or segment that does not exist, or at an impossible level; an `XIT` to a procedure with no activation |
| 17 | `SERVICE` | `CSP` of an undefined service |
| 18 | `DISPOSE` | `DSP` of a pointer that is not a live heap block (where the interpreter can tell) |
| 19 | `FILEMODE` | a file service its file's mode or kind does not allow: `get` or `read` on a file not reset, `put` or `write` on one not rewritten, `eof` or `f^` on one neither, `eoln` or a text service on a file of T, `reset` or `rewrite` of a standard file (§ 9) |
| 20 | `FILEIO` | the host cannot do what a file service asks: read, create or write a host file, or give another handle (§ 9) |
| 21 | `STRING` | a string longer than the string that is to hold it (`SAS`, `SCAT`, `SINS`, `SCVI`) |

Reasons 1–63 are the machine's. `TRP n` raises reason `n` itself; the compiler uses it for errors it
finds in the program's code paths (a `case` table's gaps are `TRP 7`), and a reason with no name here
is reported as `TRAP<n>`.

## 6. Opcodes

Opcodes not listed trap `OPCODE`. Stack effects: `i` an integer (or char, boolean, ordinal) word, `a`
an address, `r` a real (two words), `s` a set (16 words), `b` a boolean; `[x]` is the word at x.

### Constants and the stack

| Hex | Name | Operands | Stack | Semantics |
| --- | --- | --- | --- | --- |
| 00 | `NOP` | | → | nothing |
| 01 | `LDCN` | | → a | push nil (0) |
| 02 | `LDCB` | ub | → i | push the byte, zero-extended |
| 03 | `LDCI` | W | → i | push the word |
| 04 | `LDCR` | R | → r | push the real's four bytes |
| 05 | `LCA` | B | → a | push the address of byte B of the current segment's constant pool; B past the pool traps `OPCODE` |
| 06 | `DUP` | | i → i i | duplicate the top word |
| 07 | `DRP` | | i → | drop the top word |

### Variables

| Hex | Name | Operands | Stack | Semantics |
| --- | --- | --- | --- | --- |
| 08 | `LDL` | B | → i | push `[MP+B]` |
| 09 | `STL` | B | i → | `[MP+B] ← i` |
| 0A | `LLA` | B | → a | push `MP+B` |
| 0B | `LDG` | B | → i | push `[GP+B]` |
| 0C | `STG` | B | i → | `[GP+B] ← i` |
| 0D | `LGA` | B | → a | push `GP+B` |
| 0E | `LDI` | ub B | → i | F = MP followed `ub` static links; push `[F+B]` |
| 0F | `STI` | ub B | i → | `[F+B] ← i` |
| 10 | `LIA` | ub B | → a | push `F+B` |

### Memory through an address

| Hex | Name | Operands | Stack | Semantics |
| --- | --- | --- | --- | --- |
| 14 | `IND` | B | a → i | push `[a+B]` |
| 15 | `STO` | | a i → | `[a] ← i` |
| 16 | `LDB` | | a → i | push the byte at a, zero-extended |
| 17 | `STB` | | a i → | the byte at a ← i's low byte |
| 18 | `LDM` | ub | a → w₁…wₙ | push the n = ub words at a: the stack's top n words become the bytes a .. a+2n−1 |
| 19 | `STM` | ub | a w₁…wₙ → | store the top n words at a (the inverse of `LDM`), then pop a |
| 1A | `MOV` | B | a₁ a₂ → | copy B bytes from a₂ to a₁, as if through a temporary |
| 1B | `INCA` | B | a → a' | push `a+B` (field offset) |
| 1C | `IXA` | B | a i → a' | push `a + i×B` (i signed; the product and sum wrap) |
| 1D | `CHKN` | | a → a | trap `NIL` if a = 0; the address stays |
| 1E | `CHK` | W W | i → i | trap `RANGE` unless lo ≤ i ≤ hi (signed; the first W is lo); i stays |

### Integers and booleans

Every result outside −32768..32767 traps `OVERFLOW`.

| Hex | Name | Operands | Stack | Semantics |
| --- | --- | --- | --- | --- |
| 20 | `ADI` | | i j → k | i + j |
| 21 | `SBI` | | i j → k | i − j |
| 22 | `MPI` | | i j → k | i × j |
| 23 | `DVI` | | i j → k | i div j, truncated toward zero; j = 0 traps `DIVZERO`; −32768 div −1 traps `OVERFLOW` |
| 24 | `MODI` | | i j → k | i mod j as ISO 7185 defines it: the k in 0..j−1 with i − k a multiple of j; j = 0 traps `DIVZERO`, j < 0 traps `MODULUS` |
| 25 | `NGI` | | i → k | −i |
| 26 | `ABI` | | i → k | \|i\| |
| 27 | `SQI` | | i → k | i × i |
| 28 | `ODD` | | i → b | i's low bit |
| 29 | `INCI` | B | i → k | i + B |
| 2A | `DECI` | B | i → k | i − B |
| 2C | `EQUI` | | i j → b | i = j (also chars, booleans, pointers) |
| 2D | `NEQI` | | i j → b | i ≠ j |
| 2E | `LESI` | | i j → b | i < j, signed |
| 2F | `LEQI` | | i j → b | i ≤ j |
| 30 | `GRTI` | | i j → b | i > j |
| 31 | `GEQI` | | i j → b | i ≥ j |
| 32 | `AND` | | i j → k | bitwise and (booleans: and) |
| 33 | `IOR` | | i j → k | bitwise or (booleans: or) |
| 34 | `NOT` | | b → b' | b xor 1 |

### Reals

| Hex | Name | Operands | Stack | Semantics |
| --- | --- | --- | --- | --- |
| 38 | `ADR` | | r₁ r₂ → r | r₁ + r₂ |
| 39 | `SBR` | | r₁ r₂ → r | r₁ − r₂ |
| 3A | `MPR` | | r₁ r₂ → r | r₁ × r₂ |
| 3B | `DVR` | | r₁ r₂ → r | r₁ / r₂; r₂ = ±0 traps `DIVZERO` |
| 3C | `NGR` | | r → r' | the sign bit flipped |
| 3D | `ABR` | | r → r' | the sign bit cleared |
| 3E | `SQR` | | r → r' | r × r |
| 3F | `FLT` | | i → r | the integer as a real (exact) |
| 40 | `FLO` | | i r → r' r | the integer under the top real as a real (for `i + r`) |
| 41 | `TNC` | | r → i | `trunc`: toward zero; outside the integer range traps `CONVERT` |
| 42 | `RND` | | r → i | `round`: the nearest integer, halves away from zero, decided on the exact value; outside the range traps `CONVERT` |
| 44 | `EQUR` | | r₁ r₂ → b | r₁ = r₂ (−0 = +0) |
| 45 | `NEQR` | | r₁ r₂ → b | ≠ |
| 46 | `LESR` | | r₁ r₂ → b | < |
| 47 | `LEQR` | | r₁ r₂ → b | ≤ |
| 48 | `GRTR` | | r₁ r₂ → b | > |
| 49 | `GEQR` | | r₁ r₂ → b | ≥ |

### Sets

| Hex | Name | Operands | Stack | Semantics |
| --- | --- | --- | --- | --- |
| 50 | `LDS` | ub | a → s | push a set whose first n = ub bytes are those at a and whose others are 0; n outside 1..32 traps `OPCODE` |
| 51 | `STS` | ub | a s → | store the set's first n bytes at a; a set with a nonzero byte at n or beyond traps `SETRANGE` |
| 52 | `SGS` | | i → s | the set {i}; i outside 0..255 traps `SETRANGE` |
| 53 | `SRS` | | i j → s | the set {i..j}, empty when i > j; a non-empty range reaching outside 0..255 traps `SETRANGE` |
| 54 | `INN` | | i s → b | i ∈ s; false for i outside 0..255 |
| 55 | `UNI` | | s₁ s₂ → s | s₁ ∪ s₂ |
| 56 | `INT` | | s₁ s₂ → s | s₁ ∩ s₂ |
| 57 | `DIF` | | s₁ s₂ → s | s₁ − s₂ |
| 58 | `EQUS` | | s₁ s₂ → b | s₁ = s₂ |
| 59 | `NEQS` | | s₁ s₂ → b | s₁ ≠ s₂ |
| 5A | `LEQS` | | s₁ s₂ → b | s₁ ⊆ s₂ |
| 5B | `GEQS` | | s₁ s₂ → b | s₁ ⊇ s₂ |

### Packed strings and byte arrays

Each compares the B bytes at two addresses as unsigned bytes, the first difference deciding.

| Hex | Name | Operands | Stack | Semantics |
| --- | --- | --- | --- | --- |
| 60 | `EQUM` | B | a₁ a₂ → b | bytes at a₁ = bytes at a₂ |
| 61 | `NEQM` | B | a₁ a₂ → b | ≠ |
| 62 | `LESM` | B | a₁ a₂ → b | < |
| 63 | `LEQM` | B | a₁ a₂ → b | ≤ |
| 64 | `GRTM` | B | a₁ a₂ → b | > |
| 65 | `GEQM` | B | a₁ a₂ → b | ≥ |

### Strings

UCSD's `string[n]` (§ 1) is worked on through its address: the byte at `a` is its length L, and its
characters are the bytes `a+1 .. a+L`. The machine never knows n except where an opcode's `ub` gives it
(1..255; 0 traps `OPCODE`), and it never reads beyond `a+L` of a source or writes beyond `a+ub` of a
destination (`SCPY`, which has no ub, writes exactly n + 1 bytes). **Every string opcode reads all its operands' bytes before it writes any**, so a source
and a destination may be the same string or overlap. Traps are checked in the order written: first
`NIL` on the popped addresses, then `RANGE`, then `STRING`; a trapping opcode writes nothing. A string
constant is a pool entry holding the length byte and then the characters, pushed with `LCA`.

| Hex | Name | Operands | Stack | Semantics |
| --- | --- | --- | --- | --- |
| 66 | `SAS` | ub | a₁ a₂ → | assign: copy the string at a₂ (L + 1 bytes) to a₁, a `string[ub]`; L > ub traps `STRING` |
| 67 | `SIX` | | a i → a' | index: push a + i, the address of character i; i outside 1..L traps `RANGE` |
| 68 | `SCAT` | ub | a₁ a₂ → | append the string at a₂ to the `string[ub]` at a₁; L₁ + L₂ > ub traps `STRING` |
| 69 | `SCMP` | | a₁ a₂ → i | compare: −1, 0 or 1 as the string at a₁ is less than, equal to or greater than the one at a₂. The characters are compared as unsigned bytes up to the shorter length, the first difference deciding; with none, the shorter is the less, and equal lengths are equal |
| 6A | `SCPY` | | a₁ a₂ i n → | copy: the n characters of the string at a₂ from character i become the string at a₁ (n + 1 bytes written); unless i ≥ 1, n ≥ 0 and i + n − 1 ≤ L₂, traps `RANGE` |
| 6B | `SDEL` | | a i n → | delete n characters of the string at a from character i, those after them moving down; unless i ≥ 1, n ≥ 0 and i + n − 1 ≤ L, traps `RANGE` |
| 6C | `SINS` | ub | a₁ a₂ i → | insert the string at a₁ into the `string[ub]` at a₂ before its character i (i = L₂ + 1 appends); i outside 1..L₂ + 1 traps `RANGE`, then L₁ + L₂ > ub traps `STRING` |
| 6D | `SPOS` | | a₁ a₂ → i | the least k ≥ 1 at which the L₁ characters of the string at a₂ from character k are those of the string at a₁; 0 when there is none or L₁ = 0 |
| 6E | `SCVI` | ub | i a → | the integer i in decimal (a `-` before a negative, no spaces) becomes the `string[ub]` at a; more than ub characters traps `STRING` |
| 6F | `SPLT` | | a → a' n | push a + 1 and L: the string's characters as `WRS` and `FWRS` take them |

**A program's strings, compiled.** `s := e` is `SAS n`, n the destination's maximum length. A value
parameter is passed as its address and copied with `SAS` into the procedure's own local. `concat`,
`copy` and `str` build their result in a 256-byte temporary of the calling frame (`SAS 255` then
`SCAT 255` for each further argument; `SCPY`). `s[i]` is `SIX`, then `LDB` or `STB`. `length(s)` is
`LDB` on the address. `s < t` is `SCMP`, `LDCB 0`, `LESI`, and so for each comparison. `write(s)` is
`SPLT`, `DUP` (the width is the length; `SPLT` and a width with `:w`), then `WRS`.

### Control

| Hex | Name | Operands | Stack | Semantics |
| --- | --- | --- | --- | --- |
| 70 | `UJP` | J | → | jump |
| 71 | `FJP` | J | b → | jump if b = 0 |
| 72 | `XJP` | W W J… | i → | `case`: lo, hi (signed, lo ≤ hi, else `OPCODE`), then hi − lo + 1 J entries, each relative to the offset after the whole table; i outside lo..hi traps `CASE`, else jump by entry i − lo |
| 73 | `LJP` | ub W | → | non-local `goto` (§ 3): F = ub ≥ 1 static links up; the target is offset W in F's segment |
| 74 | `XIT` | ub | → | exit (§ 3): the most recent activation of procedure ub of the current segment, found on the dynamic chain (none traps `CALL`), becomes the current frame with an empty evaluation stack; execution continues at the next instruction |
| 78 | `CALL` | ub | args → | call procedure ub of the current segment (§ 3) |
| 79 | `CXP` | ub ub | args → | call procedure (second) of segment (first) |
| 7A | `LPA` | ub | → sl id | push the procedure value of procedure ub of the current segment: the static link a `CALL` here would use, then SEG × 256 + ub |
| 7B | `LXPA` | ub ub | → sl id | the same for procedure (second) of segment (first) |
| 7C | `CALLF` | | args sl id → | call the procedure value |
| 7D | `RET` | ub | w₁…wₙ → | return with the top n = ub words as the result (§ 3) |
| 89 | `TRP` | ub | → | trap with reason ub |

### The heap and the host

| Hex | Name | Operands | Stack | Semantics |
| --- | --- | --- | --- | --- |
| 80 | `NEW` | B | a → | allocate B bytes (B ≥ 1), zero-filled, and store the block's address at a; no room above NP below `SP − 512` traps `HEAP` |
| 81 | `DSP` | B | a → | dispose of the B-byte block whose address is at a, and store nil at a; nil traps `NIL`. The file handles of variables in the block are released (§ 9) |
| 88 | `CSP` | ub | varies | a host service (§ 9) |

## 7. Reals

**A real is IEEE 754 binary32**, rounded to nearest with ties to even, with subnormals, as every
arithmetic opcode computes it. The reasons: it is the 1978 machines' usual 32-bit real (UCSD's
was 32 bits), it gives Pascal's six or seven digits in two words, and — what makes two interpreters
agree — its every result is defined to the bit by IEEE 754, and the Bitty8 runtime already has
these operations written and checked against host IEEE arithmetic (`bitty8/rt/sf*.s`), so Bitty
Pascal reuses them rather than inventing a format.

- `ADR`, `SBR`, `MPR`, `DVR`, `SQR` give the IEEE result; one that is an infinity or a NaN traps
  `REALOVERFLOW` (so no program ever holds one it did not load with `LDCR`). Underflow to a subnormal
  or a zero is silent.
- `FLT` and `FLO` are exact (every integer fits 24 bits).
- `TNC` and `RND` decide on the exact value (§ 6).
- The standard functions are services (§ 9): `sqrt` is IEEE's correctly rounded square root;
  `sin`, `cos`, `exp`, `ln`, `arctan` are **the correctly rounded value** of the function — the
  binary32 nearest the true result. The Mac interpreter computes them in binary64 and rounds once,
  which is correctly rounded except in rare hard cases (an open question, below).

**Writing a real** (§ 9) uses the exact value of the binary32 — a finite binary fraction — rounded
to the digits asked for, ties to even. **Reading a real** gives the binary32 nearest the decimal
read, ties to even.

## 8. The code file

A code file is little-endian throughout.

```
 0   4 bytes   magic: "P78" and the format version, 0x01
 4   u8        n, the number of segments, 1..255
 5   u8        the entry segment
 6   u8        the entry procedure
 7   u8        0
 8   n × 12    the segment directory, one entry per segment, in segment-number order:
               u16 the segment record's offset in the file
               u16 its length in bytes
               8 bytes its name, ASCII, padded with spaces
```

A **segment record**:

```
 0   u16       C, the code size
 2   u16       K, the constant pool size
 4   u8        m, the number of procedures, 0..255
 5   u8        0
 6   m × 8     the procedure table, procedure 1 first:
               u16 the entry offset in the code (< C)
               u8  the level (≥ 1)
               u8  0
               u16 P, the parameter bytes
               u16 L, the local bytes
 6+8m          the code, C bytes
 6+8m+C        the constant pool, K bytes
```

and its length is exactly `6 + 8m + C + K`. **Procedures are numbered from 1**; 0 names none.
Segments are numbered from 0 in directory order. A file that breaks any of these rules — a bad magic,
a record past the end, an entry at or past C, an entry procedure that is not at level 1 with no
parameters, a nonzero reserved byte — is refused before anything runs.

**Segments.** A segment is the unit of code that can be swapped: everything a call into it needs —
its code, its procedure table, its pool — is in its own record, found through the directory by
number, and nothing in one segment refers to another's bytes except through `CXP`/`LXPA` (segment,
procedure). So an interpreter may keep a segment on disk until a `CXP` names it and drop it when no
frame of it is live (the frame's SEG byte says which are). The Mac interpreter loads every segment at
start. A constant pool, unlike code, is data (a string constant's address is pushed with `LCA`), so
each segment's pool is copied into data space at program start and stays there.

## 9. Host services

`CSP n` calls service n. The console is two byte streams: the input and the output. Lines end with
one byte 10 (LF). Every width is an integer; a width below what the value needs is ignored (the whole
value is written) except where a row says otherwise.

| n | Name | Stack | Semantics |
| --- | --- | --- | --- |
| 0 | `WRC` | c w → | write char c, after w − 1 spaces |
| 1 | `WRI` | i w → | write i in decimal (a `-` before a negative), right-justified in w |
| 2 | `WRS` | a n w → | write the n bytes at a, right-justified in w; when w < n only the first w bytes |
| 3 | `WRB` | b w → | write `TRUE` or `FALSE` as `WRS` would |
| 4 | `WRR` | r w → | write r in floating form in exactly max(w, 8) characters: `-` or a space, a digit, `.`, max(w, 8) − 7 digits, `E`, `+` or `-`, two exponent digits; the digit before the point nonzero unless r is zero. The compiler's default width is 13 (`-1.234568E+03`) |
| 5 | `WRF` | r w d → | write r in fixed form with d ≥ 1 digits after the point (d < 1 traps `RANGE`): `-` if r < 0, the integer part (at least one digit), `.`, d digits, right-justified in w |
| 6 | `WLN` | → | write a line end |
| 7 | `RDC` | → c | read a char: a line end reads as a space; at the end of input traps `EOF` |
| 8 | `RDI` | → i | skip spaces, tabs and line ends; read an optional sign and one or more digits; stop before the first byte that is not one. None traps `INPUT`, a value outside the range traps `INPUT`, the end of input before any digit traps `EOF` |
| 9 | `RDR` | → r | the same for a real: `[sign] digits [. digits] [(E\|e) [sign] digits]`; a value too large for binary32 traps `INPUT` |
| 10 | `RLN` | → | `readln`: skip through the next line end, or to the end of input |
| 11 | `EOF` | → b | true when no byte is left |
| 12 | `EOL` | → b | true when the next byte is a line end or none is left |
| 13 | `PKC` | → c | the next char without reading it (`input^`): a line end is a space; at the end of input traps `EOF` |
| 14 | `RDS` | a m → | read a string (UCSD): take every byte up to the next line end or the end of input, leaving the line end; the first m of them become the string at a, a `string[m]`, and the rest are dropped. At the end of input traps `EOF`; m outside 1..255 traps `OPCODE` |
| 16 | `SQT` | r → r' | `sqrt`; r < 0 traps `REALDOMAIN` (−0 gives −0) |
| 17 | `SIN` | r → r' | `sin` |
| 18 | `COS` | r → r' | `cos` |
| 19 | `EXP` | r → r' | `exp`; a result too large traps `REALOVERFLOW` |
| 20 | `LN` | r → r' | `ln`; r ≤ 0 traps `REALDOMAIN` |
| 21 | `ATN` | r → r' | `arctan` |

Services 32–52 are the file services below; 15, 22–31 and 53–63 are reserved for more console,
arithmetic and file services. Any other n traps `SERVICE`.

**The floating form** rounds r's exact value to max(w, 8) − 6 significant digits, ties to even, then
writes them; a rounding that carries to a new digit moves the exponent (9.9999999 at 7 digits is
`1.000000E+01`). The sign position is a space for r ≥ 0, which includes −0. **The fixed form** rounds
the exact value to d places, ties to even; `-` is written only for r < 0 (so −0.001 at d = 2 is
`-0.00`, and −0 is `0.00`).

### Files

The Report's files — `text` and `file of T`, the buffer variable `f^`, `reset`, `rewrite`, `get`,
`put`, `eof`, `eoln`, and `read`, `write`, `readln`, `writeln` and `page` on any textfile — are a
**file variable** in data space and services 32–51, each of which takes the variable's address `f`.

**The file variable** is a variable like any other — in a frame, a record, an array or a heap block —
of 6 + S bytes, S the size of the component type:

```
 f+0   u8    the handle: the host stream behind f; 0 while it has none
 f+1   u8    the mode: 0 neither reset nor rewritten, 1 inspection (after reset), 2 generation (after rewrite)
 f+2   u8    flags: bit 0 TEXT, bit 1 END (a file of T being inspected has no current component)
 f+3   u8    0
 f+4   u16   n, the bytes one component takes on the file: S for a file of T, 1 for a textfile
 f+6   S     f^, the buffer variable, laid out as a variable of the component type
```

**All zero is a file variable never opened**, and that is what a frame's zero-filled locals and
`NEW`'s zero-filled block hold, so a file variable needs no code to initialise it: `FRST` and `FRWR`
set its mode, flags and n.

**A textfile** is a file whose component type is `char` (`text`, `file of char`). Its components on
the host are bytes, and a line ends with one byte 10; its `f^` is a char, so a word. **A file of T**
holds its components as their memory images (§ 1), n bytes each, one after another.

**Handles.** Handle 1 is the console's input and handle 2 its output; they exist for the whole run.
Others are given out by `FEXT`, `FRST` and `FRWR`. **Services 0–13 are the text services on the
console without an address** — `WRC` is `FWRC` to the output, `RDC` is `FRDC` from the input, `PKC`
the char `FBUF` stores, and so on — and the two may be mixed on one console stream, because a textfile
keeps its look-ahead in the stream, never in the variable.

**Inspection.** A textfile looks at the stream's next byte without taking it: `f^` is that byte (a
line end shows as a space), `eoln(f)` is true when it is a line end or there is none, `eof(f)` when
there is none, and `get(f)` takes it. So a last line with no line end reads as though it had one,
except that `eof` turns true together with `eoln` after its last character. A file of T reads ahead
into `f^`: `FRST` and `FGET` read the next n bytes there or, when fewer than n are left (a trailing
part of a component is never a component), set END.

**Program parameters.** The program block begins by giving each file its heading lists a handle:
`FSTD` for `input` and `output`, `FEXT` with the parameter's name for every other. How a name is bound
to a host file is the interpreter's (§ 10). A file variable that is not a program parameter is
**internal**: `FRST` or `FRWR` gives it a handle on a new, empty file of the interpreter's own, and
nothing of that file outlives the handle.

**Release.** A handle is released — an external file's writes completed on the host, an internal file
discarded — when the storage holding its file variable is: after `RET`, `LJP` or `XIT`, every handle whose
variable lies at or above NP and below the new SP; after `DSP`, every handle whose variable lies in
the freed block; and every handle when the program halts or traps. A release that cannot complete an
external file's writes traps `FILEIO` (at a halt, at the program block's `RET`).

**Every file service** traps `NIL` for f = 0, and `FILEMODE` for a variable whose nonzero handle is not
open for that variable (a copy, or garbage); n below is the component's bytes, **0 for a textfile**.

| n | Name | Stack | Semantics |
| --- | --- | --- | --- |
| 32 | `FSTD` | f k → | f becomes a standard textfile: k = 1 the input (handle 1, inspection), k = 2 the output (handle 2, generation); another k traps `OPCODE` |
| 33 | `FEXT` | f a m → | f becomes the external file named by the m bytes at a: it is given a handle bound to that name, and no host file is touched yet. No handle left traps `FILEIO` |
| 34 | `FRST` | f n → | `reset(f)`. A standard file traps `FILEMODE`. A variable with no handle is given an internal one. An external file being generated has its writes completed; then the file is read from its start (one that does not exist or cannot be read traps `FILEIO`). Mode 1, TEXT as n says; a file of T reads its first component |
| 35 | `FRWR` | f n → | `rewrite(f)`. A standard file traps `FILEMODE`; no handle, an internal one. The file is emptied (an external one created or truncated on the host at once; failing traps `FILEIO`). Mode 2 |
| 36 | `FGET` | f → | `get(f)`: mode ≠ 1 traps `FILEMODE`; at the end traps `EOF`; a textfile takes one byte, a file of T reads the next component |
| 37 | `FPUT` | f → | `put(f)`: mode ≠ 2 traps `FILEMODE`; appends f^ — a textfile's low byte, a file of T's n bytes |
| 38 | `FBUF` | f → a | `f^`: the address f + 6. Mode 0 traps `FILEMODE`. In inspection, at the end traps `EOF`, and a textfile first stores its next byte there as a char (a line end as a space) |
| 39 | `FEOF` | f → b | `eof(f)`: mode 0 traps `FILEMODE`; true in generation; in inspection, as above |
| 40 | `FEOL` | f → b | `eoln(f)`: a file of T, or mode ≠ 1, traps `FILEMODE` |
| 41 | `FWRC` | f c w → | `WRC` to f |
| 42 | `FWRI` | f i w → | `WRI` to f |
| 43 | `FWRS` | f a n w → | `WRS` to f |
| 44 | `FWRB` | f b w → | `WRB` to f |
| 45 | `FWRR` | f r w → | `WRR` to f |
| 46 | `FWRF` | f r w d → | `WRF` to f |
| 47 | `FWLN` | f → | `WLN` to f |
| 48 | `FRDC` | f → c | `RDC` from f |
| 49 | `FRDI` | f → i | `RDI` from f |
| 50 | `FRDR` | f → r | `RDR` from f |
| 51 | `FRLN` | f → | `RLN` from f |
| 52 | `FRDS` | a m f → | `RDS` from f |

Services 41–47 trap `FILEMODE` on a file of T or a mode ≠ 2, and 48–52 on a file of T or a mode ≠ 1;
otherwise each is its console service, traps included, on f's stream.

**A program's file operations, compiled.** `read(f, x)` on a file of T is `x := f^; get(f)`, and
`write(f, e)` is `f^ := e; put(f)`, through `FBUF`'s address; `page(f)` writes char 12 (`FWRC`).

## 10. What an interpreter chooses

- the range of data space it uses, so the depth at which `STACK` and the size at which `HEAP` trap;
- where in data space the pools go and what address `NEW` returns (a program cannot observe an
  address other than nil);
- how it manages freed heap blocks, and whether it can detect `DISPOSE`;
- how a program parameter's name is bound to a host file (`FEXT`). **The Mac**: `p78run prog.pas
  data=in.dat results=out.dat` binds each `name=path`, and a name given no path is the file of that
  name in the current directory;
- how many handles may be open at once, beyond which `FILEIO` traps (the Mac: handles 1–15, so 13 files
  besides the console), and the numbers it gives them;
- where an internal file is kept (the Mac: in memory; the Bitty 1000: a scratch file on its disk).

A conformance program (`tests/pcode/`) does not depend on any of these, and uses at most four files.

## 11. P-code text and the conformance programs

The assembler (`pcode/`, `p78as`) reads p-code one instruction to a line, by the names above:
`.segment NAME`, `.entry PROC`, `.const NAME "text" | bytes … | words … | set e… lo..hi… | real x`,
`.proc NAME LEVEL PARAMS LOCALS`, labels `name:`, `.byte` for raw code, and `;` comments. Its header
comment (`assemble.sysl`) is the full syntax. The disassembler (`p78dis`) writes the same text back,
and assembling it gives the same bytes.

Each conformance program under `tests/pcode/` is `X.pa`, with `X.out` the exact bytes it must write,
`X.in` its input where it reads any, and `X.trap` the exact trap report (§ 5) where it must end by a
trap. A program with external files binds each name `F` to `X.F`, which holds the file's bytes before
the run where it exists (`FRST` of one that does not traps `FILEIO`), and must leave exactly the bytes
of `X.F.out` in every file that has one. An interpreter conforms when every program writes its `.out`,
leaves its files as their `.out`s say, and ends as its `.trap` says (or halts where there is none).

## 12. Open questions

- **The transcendental functions are not yet bit-exact by construction.** Correctly rounded `sin`,
  `cos`, `exp`, `ln` and `arctan` in binary32 are well defined, but the Mac computes them in binary64
  and rounds once, and Bitty Pascal will compute them with its own routines; the two can differ in the
  last bit on a hard case. Either Bitty Pascal's routines become the definition (and the Mac copies
  their algorithm), or both are made correctly rounded. The conformance tests use exact cases only.
- **Sets of fewer than 256 elements on the stack.** Every set on the stack is 32 bytes. A compiler that
  wanted cheaper small sets would need a second family of opcodes.
