program tempfile(input, output);
{ An internal file: a scratch textfile that no program parameter names, written from the console's
  numbers, read back as numbers running across its lines, and gone at the end; and an internal file
  never written, which reads as empty. }
var t, never: text;
    n, sum: integer;
begin
  rewrite(t);
  while not eof do
  begin
    read(n);
    write(t, n * 2:4);
    if eoln then
    begin
      readln;
      writeln(t)
    end
  end;
  reset(t);
  sum := 0;
  while not eof(t) do
  begin
    read(t, n);
    sum := sum + n;
    if eoln(t) then
    begin
      readln(t);
      writeln('a line ends after ', n:1)
    end
  end;
  writeln('sum ', sum:1);
  reset(never);
  writeln('never written: eof', eof(never))
end.
