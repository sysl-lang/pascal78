program sets(output);
{ Sets: constructors with ranges and variables, union, intersection, difference, membership,
  equality and inclusion, small sets stored in fewer bytes, sets as value and variable parameters. }
type
  digits = set of 0..9;
  letters = set of 'a'..'z';
  fruit = (apple, pear, plum, fig);
  basket = set of fruit;
var
  d, e: digits;
  l: letters;
  b: basket;
  f: fruit;
  i, lo, hi: integer;
  cs: set of char;

procedure show(s: digits);
var i: integer;
begin
  write('[');
  for i := 0 to 9 do
    if i in s then write(i:1);
  writeln(']')
end;

procedure add(var s: digits; x: integer);
begin
  s := s + [x]
end;

begin
  d := [1, 3, 5..7];
  show(d);
  e := [0..4];
  show(d + e);
  show(d * e);
  show(d - e);
  show([]);
  lo := 2; hi := 4;
  show([lo..hi, 9]);
  show([hi..lo]);
  add(d, 9);
  show(d);
  writeln(d = [1, 3, 5, 6, 7, 9], d <> e, [1, 3] <= d, d >= [5..7], [2] <= d);
  writeln(3 in d, 4 in d, 0 in [], 9 in [0..9]);
  l := ['a', 'e', 'i', 'o', 'u'];
  i := 0;
  cs := ['a'..'z'];
  for i := ord('a') to ord('z') do
    if chr(i) in l then write(chr(i));
  writeln;
  writeln('q' in cs - l, 'e' in cs - l);
  b := [apple, plum];
  b := b + [fig];
  for f := apple to fig do
    if f in b then write(ord(f):2);
  writeln;
  writeln(b = [apple, plum, fig], [] = b - b)
end.
