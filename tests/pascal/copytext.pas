program copytext(input, output, src, dst);
{ Textfiles: one copied line by line by a procedure taking both files as variable parameters (the
  Report's schema), the copy read back, and the console copied by the same procedure. The source's
  last line has no line end; the copy's has one. }
var src, dst: text;
    lines: integer;

procedure copy(var x, y: text);
var c: char;
begin
  while not eof(x) do
  begin
    while not eoln(x) do
    begin
      read(x, c);
      write(y, c)
    end;
    readln(x);
    writeln(y);
    lines := lines + 1
  end
end;

begin
  lines := 0;
  reset(src);
  rewrite(dst);
  copy(src, dst);
  writeln('copied ', lines:1, ' lines');
  reset(dst);
  copy(dst, output);
  lines := 0;
  copy(input, output);
  writeln(lines:1, ' line from input')
end.
