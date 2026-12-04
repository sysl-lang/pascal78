program procs(output);
{ Procedures and functions: nesting and the static link, procedure and function parameters (passed
  on, and nested ones seeing their own environment), forward declarations and mutual recursion,
  variable parameters aliasing, functions of every result type. }
type
  ptr = ^integer;
var
  g, total: integer;
  r: real;
  p: ptr;

function twice(function f: integer; x: integer): integer;
begin
  twice := f(f(x))
end;

function inc(x: integer): integer;
begin
  inc := x + 1
end;

procedure apply(procedure q; n: integer);
var i: integer;
begin
  for i := 1 to n do q
end;

procedure bump;
begin
  g := g + 1
end;

procedure outer(k: integer);
var local: integer;

  procedure addk;
  begin
    local := local + k
  end;

  function scaled(x: integer): integer;
  begin
    scaled := x * k + local
  end;

  procedure middle;
    procedure inner;
    begin
      local := local * 2;
      g := g + local
    end;
  begin
    inner;
    apply(addk, 2)
  end;

begin
  local := 1;
  apply(addk, 3);
  writeln('local ', local:1);
  middle;
  writeln('local ', local:1, ' g ', g:1);
  writeln('twice scaled ', twice(scaled, 1):1)
end;

function odd2(n: integer): boolean; forward;

function even2(n: integer): boolean;
begin
  if n = 0 then even2 := true else even2 := odd2(n - 1)
end;

function odd2;
begin
  if n = 0 then odd2 := false else odd2 := even2(n - 1)
end;

procedure swap(var a, b: integer);
var t: integer;
begin
  t := a; a := b; b := t
end;

procedure alias(var a, b: integer);
begin
  a := a + 1;
  b := b + 10
end;

function half(x: real): real;
begin
  half := x / 2
end;

function cell(v: integer): ptr;
var q: ptr;
begin
  new(q); q^ := v; cell := q
end;

function fact(n: integer): integer;
begin
  if n <= 1 then fact := 1 else fact := n * fact(n - 1)
end;

function letter(i: integer): char;
begin
  letter := chr(ord('a') + i)
end;

begin
  g := 0;
  writeln(twice(inc, 5):1);
  apply(bump, 4);
  writeln('g ', g:1);
  outer(5);
  writeln(even2(10), odd2(7), even2(3));
  total := 1; g := 2;
  swap(total, g);
  writeln(total:1, ' ', g:1);
  alias(g, g);
  writeln(g:1);
  r := half(7);
  writeln(r:5:2);
  p := cell(42);
  writeln(p^:1, ' ', fact(7):1, ' ', letter(3))
end.
