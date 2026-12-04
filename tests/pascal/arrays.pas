program arrays(output);
{ Arrays: several dimensions, enumeration and char indices, negative bounds, whole-array assignment,
  value parameters copied and variable parameters shared, strings compared and assigned. }
type
  color = (red, green, blue);
  matrix = array [1..3, 1..3] of integer;
  name = packed array [1..5] of char;
var
  m, t: matrix;
  i, j, k: integer;
  count: array [color] of integer;
  freq: array ['a'..'e'] of integer;
  v: array [-2..2] of integer;
  c: color;
  ch: char;
  a, b: name;
  grid: array [1..2] of array [1..2] of char;

procedure transpose(src: matrix; var dst: matrix);
var i, j: integer;
begin
  for i := 1 to 3 do
    for j := 1 to 3 do
      dst[j, i] := src[i, j];
  src[1, 1] := -1
end;

function trace(x: matrix): integer;
var i, s: integer;
begin
  s := 0;
  for i := 1 to 3 do s := s + x[i][i];
  trace := s
end;

begin
  k := 0;
  for i := 1 to 3 do
    for j := 1 to 3 do
    begin
      k := k + 1;
      m[i, j] := k
    end;
  transpose(m, t);
  for i := 1 to 3 do
  begin
    for j := 1 to 3 do write(t[i, j]:3);
    writeln
  end;
  writeln('m[1,1] still ', m[1, 1]:1, ', trace ', trace(m):1);
  t := m;
  t[2, 2] := 0;
  writeln(m[2, 2]:1, ' ', t[2, 2]:1);
  for c := red to blue do count[c] := ord(c) * 10;
  writeln(count[red]:1, ' ', count[green]:1, ' ', count[blue]:1);
  for ch := 'a' to 'e' do freq[ch] := 0;
  freq['c'] := freq['c'] + 2;
  writeln(freq['c']:1, freq['a']:2);
  for i := -2 to 2 do v[i] := i * i;
  for i := 2 downto -2 do write(v[i]:2);
  writeln;
  a := 'apple'; b := 'apply';
  writeln(a, ' ', b, ' ', a < b, a = b, a <> b);
  b := a;
  b[5] := 's';
  writeln(a, ' ', b);
  grid[1][1] := 'x'; grid[1, 2] := 'o'; grid[2] := grid[1];
  writeln(grid[2, 1], grid[2][2])
end.
