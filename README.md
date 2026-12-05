# pascal78

pascal78 is Pascal as Jensen and Wirth's *Pascal User Manual and Report* (2nd edition, 1978)
defines it — the 1978 language, not a modern or Object Pascal — with UCSD Pascal's extensions
(strings, include files, `exit` and `halt`) on top, every one leaving a 1978 program's meaning as it
was. It can also be written in quiet syntax, by indentation ([`docs/quiet.md`](docs/quiet.md)). It
is compiled to p-code and run on a p-machine, for the Mac and for the Bitty 1000, a fictional 1978 home computer with an 8-bit Bitty8
CPU, 56 K of RAM, 8 K of ROM and 5¼" floppies.

The p-machine is in the spirit of the UCSD p-System's — a byte-coded stack machine with swappable
code segments — but its instruction set, frames and code file are this project's own, sized for an
8-bit machine with 56 K: [`docs/pcode.md`](docs/pcode.md) specifies it, precisely enough that two
independent interpreters agree bit for bit.

## Try it

On the Mac, with [sysl](https://github.com/sysl-lang/sysl) installed, build the interpreter (which
compiles Pascal itself) and the compiler from the repository's root:

```
cd pmachine && sysl build . && cd ..
cd compiler && sysl build . && cd ..
```

Then run a program — `p78run` compiles a `.pas` before running it, reading the console from stdin:

```
pmachine/p78run tests/pascal/queens.pas
pmachine/p78run tests/pascal/calc.pas < tests/pascal/calc.in
```

A program's other files are the parameters its heading lists besides `input` and `output`; give
each a host file as `name=path` (one given none is the file of its own name in the current
directory). This copies `copytext.src` line by line into `copy.txt`, then echoes the copy and the
console:

```
pmachine/p78run tests/pascal/copytext.pas src=tests/pascal/copytext.src dst=copy.txt < tests/pascal/copytext.in
```

Or compile a program to a code file and run that (`-S` writes the p-code text instead, as `prog.pa`):

```
compiler/p78c tests/pascal/hanoi.pas -o hanoi.p78
pmachine/p78run hanoi.p78
```

A compile error is printed as `file:line:col: message` and exits 1; a run-time error ends the
program with a trap report (`p-machine trap: RANGE at …`) and exits 2.

### Quiet syntax

A program in a `.qp` file is written in **quiet syntax** ([`docs/quiet.md`](docs/quiet.md)): the
same language, with an indented block standing for `begin … end`, a newline ending a statement, and
`elif` for `else if`. `p78c` and `p78run` take a `.qp` wherever they take a `.pas`:

```pascal
program squares(output)
var i: integer

procedure show(n: integer)
  if odd(n) then
    write(n * n:4)
  elif n = 0 then
    write('zero')
  else
    write(-n * n:4)

for i := 0 to 5 do
  show(i)
writeln
```

```
pmachine/p78run tests/pascal/qqueens.qp
compiler/p78c -P tests/pascal/qcalc.qp -o calc-standard.pas
```

`p78c -P` writes the standard Pascal a quiet program stands for — comments kept, a statement to a
line, indented by block — so a quiet program can always be taken back to the Report's syntax.

The language is the Report's, with the choices it leaves to an implementation made as follows:
integers are 16 bits (`maxint` is 32767), reals are IEEE binary32, a set's elements lie in 0..255,
identifiers and word symbols may be written in either case and every character of a name counts,
`write` with no field width gives a char 1 column, an integer as many as its digits, a boolean 5, a
real 13 (`-1.234568E+03`) and a string its length, `page` writes a form feed, and a program lists
`input` and `output` in its heading when it uses them. Every file the Report defines is there —
`text` and `file of T` anywhere a variable may be, the buffer variable `f^`, `get`, `put`, `reset`,
`rewrite`, `eof`, `eoln`, and `read`, `write`, `readln`, `writeln` and `page` on any textfile; a
line ends with byte 10, a last line without one reads as though it had one, and a file that is not
a program parameter is a scratch file that vanishes with its variable. Two of UCSD Pascal's standard
procedures are there as extensions a 1978 program cannot notice (it may still declare the names
itself): `exit(name)`, which returns from the most recent activation of the program or of a
procedure or function it is inside, and `halt`, which ends the program at once.

UCSD Pascal's include files are there as an extension: a comment `{$I name}` or `(*$I name*)`
stands for the text of the file `name`, read relative to the file holding it (they nest, and an
error in one names that file, its line and its column).

UCSD Pascal's strings are there too, as extensions that leave every 1978 program's meaning as it was:
the type `string[n]` (n in 1..255; `string` is `string[80]`), a length byte then the characters,
assignable between maximum lengths with a run-time check that the value fits; `''` and any string
constant as a string; `s[i]` for i in 1..`length(s)`; comparison by characters, then by length;
`length`, `concat` (of any number of strings), `copy`, `pos`, `delete`, `insert` and `str`; `read`
of a string taking the rest of the line, and `write` of one its current length. An index, place or
count outside the string traps `RANGE`, and a string too long for where it goes traps `STRING`.
`string` and the routines' names are predeclared like the Report's, so a program may declare its own.

## The plan

1. **The p-machine on the Mac**, in sysl: a textual p-code assembler and disassembler, and an
   interpreter that runs a code file, with the console, string and heap standard procedures a
   single-task Pascal program needs.
2. **The compiler**: Pascal (the Report's language) to p-code code files.
3. **Bitty Pascal**: the same p-machine written in Bitty8 assembly for the Bitty 1000.

Both interpreters are held to one set of p-code programs and their expected output under
`tests/pcode/`, so they agree bit for bit.

## Layout

A sysl workspace:

| Directory | What it is |
| --- | --- |
| `pcode/` | the p-code as data — opcodes, the code file written and read — with the assembler and disassembler; `bin/p78as.sysl` (`p78as in.pa [-o out.p78]`) and `bin/p78dis.sysl` |
| `compiler/` | the Pascal compiler; `bin/p78c.sysl` (`p78c prog.pas [-o out.p78] [-S]`, `prog.qp` in quiet syntax, `-P` to write it as standard Pascal) |
| `pmachine/` | the interpreter; `bin/p78run.sysl` (`p78run prog.p78 [name=path …]`, `prog.pa` to assemble first, or `prog.pas` or `prog.qp` to compile first) |
| `tests/pcode/` | the conformance programs: p-code text, with the output each must produce, and the files it reads and must leave |
| `tests/pascal/` | Pascal programs, with their input and files, the output and files each must produce and the trap it must end with, compiled and run end to end |
| `docs/` | the p-machine's specification, and quiet syntax's |

```
sysl test .
sysl build .
```

## Licence

ISC — see [`LICENSE`](LICENSE).
