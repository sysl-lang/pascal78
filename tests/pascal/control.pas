program control(output);
{ Statements: if with a dangling else, case with ranges of constants, sparse labels and char
  selectors, while, repeat, for in both directions and with an empty range, goto out of loops and
  backward, and a for statement's bounds evaluated once. }
label 1, 2, 3;
var
  i, j, n: integer;
  c: char;

function noisy(x: integer): integer;
begin
  write('<', x:1, '>');
  noisy := x
end;

procedure classify(k: integer);
begin
  case k of
    1: write('one ');
    2, 3: write('two-three ');
    -5: write('minus-five ');
    1000: write('thousand ');
    10000: write('ten-thousand ')
  end
end;

begin
  for i := 1 to 3 do
    if i > 1 then
      if i = 2 then write('two ')
      else write('three ')
    else write('one ');
  writeln;
  for i := -5 to 3 do
    if (i = -5) or (i >= 1) then classify(i);
  classify(1000); classify(10000);
  writeln;
  for c := 'a' to 'f' do
    case c of
      'a', 'e': write('vowel ');
      'b', 'c', 'd': write('consonant ');
      'f': write('last ')
    end;
  writeln;
  n := 0;
  while n < 5 do n := n + 2;
  writeln(n:1);
  repeat n := n - 1 until n <= 0;
  writeln(n:1);
  for i := 5 downto 1 do write(i:1);
  writeln;
  for i := 1 to 0 do writeln('never');
  for i := noisy(1) to noisy(3) do write(i:1);
  writeln;
  i := 0;
1: i := i + 1;
  if i < 4 then goto 1;
  writeln('i ', i:1);
  for i := 1 to 10 do
    for j := 1 to 10 do
      if i * j = 12 then goto 2;
2: writeln(i:1, ' ', j:1);
  goto 3;
  writeln('skipped');
3: begin end;
  if true then else writeln('no');
  case 2 of 1: ; 2: writeln('empty arms') end
end.
