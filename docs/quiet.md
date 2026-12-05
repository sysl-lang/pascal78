# Quiet syntax

Quiet syntax is a second way of writing pascal78's language: indentation instead of `begin` and
`end`, and newlines instead of `;`. **It changes the syntax only.** Every quiet program stands for
exactly one standard program, compiled and run as that program is, and `p78c -P` writes it out.

A program is in quiet syntax when its file name ends in **`.qp`**; a `.pas` file is standard Pascal,
exactly as before. `p78c` and `p78run` take either. These write the code file `prog.p78`, write the
standard Pascal `prog.pas`, and run the program:

```
compiler/p78c prog.qp
compiler/p78c -P prog.qp
pmachine/p78run prog.qp
```

## The idea

Pascal already has the words after which a block may come. In quiet syntax a block **indented**
under one of them stands for that block's `begin … end`, and a **newline** ends a statement or a
declaration. The one new word is `elif`.

| Context | The words that open an indented block |
| --- | --- |
| statements | `then`, `else`, `elif … then`, `do` (of `while`, `for` and `with`), `case … of`, a case label's `:`, `repeat` |
| declarations | a procedure or function heading, `label`, `const`, `type` and `var`, `record`, a variant's `:` |

A block ends where the indentation returns to that of the line that opened it. `until` closes a
`repeat` at the `repeat`'s indent; an `else` or `elif` line closes the branch before it.

`of` opens a block only in `case … of`; after `array`, `set` and `file` it is the ordinary word.
One-line forms stay as they are: `if a then b else c`, `repeat i := i + 1 until i > 9`,
`while x > 0 do x := x - 1`.

## Statements

### Separators

- A newline ends a statement.
- A `;` within a line separates statements as always: `a := 1; b := 2`.
- A `;` at the end of a line is allowed and changes nothing, so standard code pastes in.
- No `;` is ever written before an `else`.

### Lines that go on

A line goes on to the next when

- it is inside `( )` or `[ ]`,
- it ends with a binary operator, `,`, `:=` or `..`, or
- the next line starts with a binary operator (`and`, `or`, `*`, `/`, `div`, `mod`, `in`, `=`,
  `<>`, `<`, `<=`, `>`, `>=`).

`+` and `-` are signs as well as operators, so a line starting with one goes on from the line above
only where it is indented deeper than that line's statement (and the line above does not end with a
word that opens a block): a case label `-5:` at its arm's indent starts an arm.

The indentation of a line that goes on is not block indentation.

```pascal
total := first +
  second
if (a > 0)
    and (b > 0) then
  writeln('both')
v := 10 * v
  + digit
```

### `if`, `elif`, `else`

`elif c then` is `else if c then`, and `else if c then` may be written too.

```pascal
if d = 0 then
  writeln('origin')
elif d < 100 then
  writeln('near')
  near := near + 1
else
  writeln('far')
```

- An `else` or `elif` on a line of its own pairs with the `if` that **starts a line** at its indent
  (after a label, if it has one). That is how a dangling `else` is settled: by where it is written.

  ```pascal
  if a then
    if b then writeln('a and b')
  else
    writeln('not a')
  ```

  The same holds where the inner `if` is on the outer `if`'s line — `if a then if b then x` with
  `else y` on the next line gives the `else` to `if a`. Within one line the Report's rule stands:
  `if a then if b then x else y` gives it to `if b`.
- An `if` that does not start its line — after `while … do`, or after a case label (`1: if a then
  b`) — has its `else`, if any, on that same line.
- **A statement with an indented block starts its line**, after an optional label (or a case
  arm's labels). `while a do if b then` followed by a block is an error.
- `if a then b` followed by an indented line is an error (unexpected indent).
- A word that opens a block at the end of a line must have one: `if a then` followed by a line at
  the same indent is an error. `while not eof do ;` is the empty statement, as in the Report.

### `case`

Each arm is a line under `case … of`: its labels, `:`, and its statement on the line or as a block
indented under it. An arm with nothing after its `:` is the empty statement.

```pascal
case ch of
  'a', 'e', 'i', 'o', 'u':
    vowels := vowels + 1
    last := ch
  ' ': spaces := spaces + 1
  '.':
```

### `repeat`

```pascal
repeat
  read(ch)
  n := n + 1
until ch = '.'
```

### `while`, `for`, `with`

```pascal
for i := 1 to 8 do
  for c := 1 to 8 do
    if col[c] = i then write(' Q') else write(' .')
  writeln
```

### Labels

Labels are numbers, as the Report has them, so a label never looks like a declaration. `10:` alone
on a line labels an empty statement.

```pascal
1: if eof then goto 2
next
goto 1
2:
```

### `begin … end`

`begin … end` is still an ordinary compound statement — on one line (`begin end`,
`begin a; b end`), or with `begin` ending a line, the block under it, and `end` alone on a line at
the `begin`'s indent. A routine whose statements are one such compound has it as its statement part
as it stands: `begin end` under a heading is an empty body.

```pascal
procedure nothing
  begin end
```

## Declarations

### Sections

`label`, `const`, `type` and `var` take one declaration on their own line, or a block of them
indented under them.

```pascal
label 10
const
  max = 10
  min = 1
type range = min..max
var
  i: range
  c: (red, green)
```

### Procedures and functions

The block — declarations first, then statements — is indented under the heading. There is no
`begin` or `end`.

```pascal
procedure swap(var a, b: integer)
  var t: integer
  t := a
  a := b
  b := t

function twice(x: integer): integer
  function inner(y: integer): integer
    inner := y + y
  twice := inner(x)
```

- A heading with no block under it is declared `forward` — `function f(n: integer): integer forward`,
  with or without the `;` before `forward` — and is otherwise an error. The later declaration that
  gives the block is the name alone (`function f`), as in the Report.
- In a parameter list, a newline between two parameter groups stands for the `;` between them.

  ```pascal
  procedure plot(x, y: integer
                 var ok: boolean)
  ```

### Records

A record's fields are indented under `record`, one declaration to a line, the variant part last.
Each variant's fields are indented under its label list, or written in parentheses on its line as in
the Report; a variant with nothing after its `:` has no fields. An empty record is `record end`, and
the one-line form `record x, y: integer end` stays.

```pascal
type
  shape = (circle, rect, tri)
  figure = record
    at: point
    case kind: shape of
      circle:
        r: integer
      rect: (w, h: integer)
      tri:
```

### The program

The heading, the declarations and the program's statements all start at the left margin. There is
no `begin` and no `end.`

```pascal
program demo(output)
var p: integer

p := 3
writeln(p * p)
```

### Include files

An include directive, `{$I name}` or `(*$I name*)` (UCSD Pascal's), stands alone on its line, and
the file it names is written at column 0. Its text goes in where the directive stands, every line of
it indented as far as the directive's line, and is read as though written there — at the program's
level for declarations, or in the middle of a body at any depth for statements:

```pascal
for i := 1 to limit do
  if odd(i) then
    {$I odd.inc}
  else
    writeln(i, ' even')
```

with `odd.inc` holding `sum := sum + i` and `show(i)` on two lines at column 0. The name is read
relative to the file holding the directive, and includes nest, each adding its own indentation. A
file included from quiet syntax is quiet too, whatever its name; including a `.pas` file is refused,
as including a `.qp` file from standard Pascal is. An error in an included file names that file, and
the line and column as the file itself is written.

## Lexical rules

- Comments are `{ … }` and `(* … *)`, as in the Report. A line holding only comments, and a blank
  line, have no part in the indentation. A compiler option `(*$…*)` other than an include directive
  is a comment.
- A line's indentation is all spaces or all tabs, and a program indented with one never uses the
  other.
- `elif` is a word symbol in a `.qp` file, and may not be a name there. In a `.pas` file it is an
  identifier like any other.

## The errors

Each is reported, like any compile error, as `file:line:col: message` at the place in the quiet text:

| Message | What it means |
| --- | --- |
| `unexpected indent` | a line indented under one that opens no block |
| `this line's indentation matches no line above it` | a line indented less than the one above, but not back to any enclosing line |
| `this line's indentation mixes tabs and spaces` | one line's indentation has both |
| `this line is indented with tabs and an earlier one with spaces` | (or the other way round) |
| `this 'else' has no 'if' starting a line at its indent to pair with` | an `else` or `elif` line with nothing to pair with |
| `this 'until' has no 'repeat' at its indent to close` | |
| `this 'repeat' has no 'until' at its indent` | |
| `this 'begin' has no 'end' at its indent` | a `begin` ending a line, with no `end` line under it |
| `an indented block or a statement is expected after 'then'` | (or `else`, `do`, `of`) |
| `the statement this 'then' opens a block for must start its line` | a block under a statement that does not start its line |
| `the heading of 'p' has neither a block indented under it nor 'forward'` | |
| `'var' has neither a declaration after it nor an indented block of them` | (or `label`, `const`, `type`) |
| `a block's declarations come before its statements` | |
| `this record has no fields indented under it; an empty one is 'record end'` | |
| `the variant part ends the field list` | |
| `'elif' is a word symbol in quiet syntax` | |
| `an include directive in quiet syntax stands on a line of its own` | |
| `a quiet-syntax program cannot include 'x.pas', which is standard Pascal` | |

An error the compiler finds in the program itself points into the quiet text too: a token the filter
supplies stands where the text before it ends.

## `p78c -P`

`p78c -P prog.qp` writes the standard program to `prog.pas` (or to `-o`'s file): the comments kept,
one statement or declaration to a line, each line indented two spaces to a block, and every name,
number and string spelled as the quiet text spells it. The program it writes compiles to exactly the
p-code the quiet text does. Each include file's text is written in place of its directive, so the
standard program stands alone: an included quiet file could not be included from standard Pascal.

## How it works

Only the lexical layer changes. The tokens of a `.qp` text pass through a filter
(`compiler/sh/sysl/pascal78/compiler/quiet.sysl`) that groups them into lines by the text's line
breaks and indentation and gives the parser the standard program's tokens — the `begin`, `end` and
`;` the indentation stands for, `else if` for `elif`, and the program's `begin … end.`. The parser,
the code generator and the error messages are the standard compiler's.
