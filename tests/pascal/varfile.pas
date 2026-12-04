program varfile(output, log);
{ Files as variable parameters, in an array, in a record and on the heap; output passed as a text
  parameter; and a function's own file of integer, released at each return, so that twenty calls
  need no more handles than one. }
type ptext = ^text;
     holder = record
       count: integer;
       f: text
     end;
var log: text;
    files: array [1..3] of text;
    h: holder;
    p: ptext;
    i, n: integer;

procedure say(var f: text; i: integer);
begin
  writeln(f, 'line ', i:1)
end;

function lines(var f: text): integer;
var k: integer;
begin
  reset(f);
  k := 0;
  while not eof(f) do
  begin
    readln(f);
    k := k + 1
  end;
  lines := k
end;

function scratch(n: integer): integer;
var t: file of integer;
    i, s: integer;
begin
  rewrite(t);
  for i := 1 to n do write(t, i);
  reset(t);
  s := 0;
  while not eof(t) do
  begin
    read(t, i);
    s := s + i
  end;
  scratch := s
end;

begin
  rewrite(log);
  for i := 1 to 3 do
  begin
    rewrite(files[i]);
    for n := 1 to i do say(files[i], n)
  end;
  for i := 1 to 3 do writeln('file ', i:1, ' has ', lines(files[i]):1, ' lines');
  rewrite(h.f);
  say(h.f, 7);
  h.count := lines(h.f);
  writeln('the file in the record has ', h.count:1);
  new(p);
  rewrite(p^);
  say(p^, 1);
  say(p^, 2);
  writeln('the file on the heap has ', lines(p^):1);
  dispose(p);
  n := 0;
  for i := 1 to 20 do n := n + scratch(i);
  writeln('twenty scratch files summed ', n:1);
  say(log, 99);
  say(output, 100)
end.
