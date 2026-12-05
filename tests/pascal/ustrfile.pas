program ustrfile(output);
{ UCSD strings on files: written to and read from a textfile, with field widths and a line longer
  than the string; and a file of string[12], whose components are the strings' memory images. }
type
  line = string[12];
var
  t: text;
  f: file of line;
  s: line;
  k: integer;
begin
  rewrite(t);
  writeln(t, 'first');
  s := 'second line';
  writeln(t, s:14);
  writeln(t, s, '|', s:3);
  reset(t);
  while not eof(t) do
  begin
    readln(t, s);
    writeln('[', s, ']')
  end;
  rewrite(f);
  s := 'one';
  write(f, s);
  write(f, 'two');
  s := '';
  write(f, s);
  write(f, concat('th', 'ree'));
  reset(f);
  writeln(f^);
  k := 0;
  while not eof(f) do
  begin
    read(f, s);
    k := k + 1;
    writeln(k:1, ' [', s, '] ', length(s):1)
  end
end.
