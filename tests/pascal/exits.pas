program exits(output);
{ UCSD Pascal's exit(name): it returns from the most recent activation of the routine it names,
  unwinding every activation above it. Exits from the current routine, from routines several frames
  up, through recursion, and from functions with and without their result assigned; the program
  block's own statements exit the program last, so nothing after it is written. }
var i, n: integer;
    r: real;

procedure early(n: integer);
begin
  write('early ', n:1);
  if n > 0 then exit(early);
  write(' reached its end')
end;

procedure outer;
  procedure middle;
    procedure inner;
    begin
      writeln('inner leaves outer');
      exit(outer);
      writeln('not after exit')
    end;
  begin
    inner;
    writeln('not in middle')
  end;
begin
  middle;
  writeln('not in outer')
end;

{ dive recurses fifty frames deep and leaves search from the bottom. }
procedure search(target: integer);
  procedure dive(n: integer);
  begin
    if n = target then
    begin
      writeln('found at depth ', n:1);
      exit(search)
    end;
    dive(n + 1);
    writeln('dive never returns normally')
  end;
begin
  dive(1);
  writeln('search never ends normally')
end;

{ rec(2)'s leave exits the most recent activation of rec, rec(2), and rec(1) carries on. }
procedure rec(n: integer);
  procedure leave;
  begin
    exit(rec)
  end;
begin
  write(' in', n:2);
  if n < 3 then rec(n + 1);
  if n = 2 then leave;
  write(' out', n:2)
end;

{ A recursive routine exiting itself at every level but the last. }
procedure count(n: integer);
begin
  if n = 0 then exit(count);
  write(n:2);
  count(n - 1);
  write(' back', n:1)
end;

function assigned(n: integer): integer;
begin
  assigned := n * 10;
  if n > 0 then exit(assigned);
  assigned := -1
end;

{ Exited before its result is assigned: the result is the zero its storage starts as. }
function unassigned(n: integer): integer;
begin
  if n > 0 then exit(unassigned);
  unassigned := 5
end;

function half(x: real): real;
begin
  half := x / 2;
  exit(half);
  half := 0
end;

{ The result as the nested routine left it when it exited the function. }
function found(n: integer): integer;
  procedure look(k: integer);
  begin
    if k * k >= n then
    begin
      found := k;
      exit(found)
    end;
    look(k + 1)
  end;
begin
  found := -1;
  look(1);
  found := -2
end;

{ The function exited from within an expression in its own block. }
function sum(n: integer): integer;
  function stop: integer;
  begin
    sum := 100;
    exit(sum);
    stop := 0
  end;
begin
  sum := 1 + stop
end;

procedure deep(n: integer);
begin
  if n = 0 then
  begin
    writeln('leaving the program');
    exit(exits)
  end;
  deep(n - 1);
  writeln('deep never returns')
end;

begin
  early(0);
  writeln;
  early(1);
  writeln;
  outer;
  writeln('after outer');
  search(50);
  writeln('after search');
  rec(1);
  writeln;
  count(3);
  writeln;
  writeln(assigned(4):1, ' ', assigned(0):1);
  writeln(unassigned(1):1, ' ', unassigned(0):1);
  r := half(5);
  writeln(r:4:2);
  writeln(found(10):1, ' ', found(49):1);
  n := 0;
  for i := 1 to 3 do n := n + sum(i);
  writeln(n:1);
  deep(10);
  writeln('the program never reaches this')
end.
