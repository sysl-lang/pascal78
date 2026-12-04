# pascal78

pascal78 is Pascal as Jensen and Wirth's *Pascal User Manual and Report* (2nd edition, 1978)
defines it — the 1978 language, not a modern or Object Pascal — compiled to p-code and run on a
p-machine, for the Mac and for the Bitty 1000, a fictional 1978 home computer with an 8-bit Bitty8
CPU, 56 K of RAM, 8 K of ROM and 5¼" floppies.

The p-machine is the UCSD p-System's, Version IV, as SofTech's *p-System Internal Architecture
Reference Manual* (1983) specifies it: its instruction set, activation records, faults, code file
and segment dictionary. [`docs/pcode.md`](docs/pcode.md) is this project's account of that machine,
with the manual's page for every instruction and every choice the manual leaves open (byte sex
among them) made and written down.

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
| `pmachine/` | the interpreter; `bin/p78run.sysl` (`p78run prog.p78`, or `prog.pa` to assemble first) |
| `tests/pcode/` | the conformance programs: p-code text, with the output each must produce |
| `docs/` | the p-machine's specification |

```
sysl test .
sysl build .
```

## Licence

ISC — see [`LICENSE`](LICENSE).
