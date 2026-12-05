program exitfiles(output);
{ exit releases the files of every frame it unwinds, as a return does: the interpreter has thirteen
  handles beside the console, and each exit below unwinds frames holding twelve or thirteen scratch
  files, again and again. Were one handle kept, rewrite would trap FILEIO within two rounds; at the
  end all thirteen are free at once. }
var fs: array [1..13] of text;
    i, n: integer;

procedure opener(round: integer);
var mine: array [1..6] of text;
    k: integer;
  procedure inner;
  var theirs: array [1..6] of text;
      k: integer;
  begin
    for k := 1 to 6 do
    begin
      rewrite(theirs[k]);
      writeln(theirs[k], 'inner ', round:1)
    end;
    exit(opener)
  end;
begin
  for k := 1 to 6 do
  begin
    rewrite(mine[k]);
    writeln(mine[k], 'opener ', round:1)
  end;
  inner
end;

{ Thirteen frames, a scratch file in each, unwound by one exit from the bottom. }
procedure chain(n: integer);
  procedure link(k: integer);
  var t: text;
  begin
    rewrite(t);
    write(t, k:1);
    if k = n then exit(chain);
    link(k + 1)
  end;
begin
  link(1)
end;

{ A function's own scratch file, released when the function is exited with its result. }
function tally(n: integer): integer;
var t: file of integer;
    k, s: integer;
begin
  rewrite(t);
  for k := 1 to n do write(t, k);
  reset(t);
  s := 0;
  while not eof(t) do
  begin
    read(t, k);
    s := s + k
  end;
  tally := s;
  if s > 0 then exit(tally);
  tally := -1
end;

begin
  for i := 1 to 10 do opener(i);
  writeln('ten rounds of twelve files');
  for i := 1 to 5 do chain(13);
  writeln('five chains of thirteen');
  n := 0;
  for i := 1 to 20 do n := n + tally(i);
  writeln('twenty tallies summed ', n:1);
  for i := 1 to 13 do rewrite(fs[i]);
  writeln('thirteen handles free at the end')
end.
