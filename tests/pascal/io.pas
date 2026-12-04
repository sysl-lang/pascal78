program io(input, output);
{ The console: read of integers, reals and chars, readln, eoln and eof, input^ and get, output^ and
  put, page, and write's field widths for every kind of value. }
var
  i, j, sum: integer;
  x: real;
  c: char;
  b: boolean;
  s: packed array [1..3] of char;
  lines, chars: integer;
begin
  read(i, j);
  readln(x);
  writeln(i + j:1, ' ', x:8:3);
  readln(input, c);
  writeln('[', c, ']');
  { input^ looks at the next character without reading it }
  writeln(input^, input^);
  get(input);
  writeln(input^);
  readln;
  sum := 0;
  while not eoln do
  begin
    read(i);
    sum := sum + i
  end;
  readln;
  writeln('sum ', sum:1);
  lines := 0; chars := 0;
  while not eof(input) do
  begin
    while not eoln(input) do
    begin
      read(c);
      chars := chars + 1
    end;
    readln;
    lines := lines + 1
  end;
  writeln(lines:1, ' lines, ', chars:1, ' chars');
  output^ := '*'; put(output); put(output);
  writeln;
  b := true;
  s := 'abc';
  write(output, 'x':3, 'y', 42:5, -7:3, 123:1, b:6, false:2, s:5, s:2, 2.5:9:2);
  writeln(output);
  page(output);
  writeln('after page')
end.
