program ordinals(output);
{ Enumerations, subranges, char and boolean as ordinals: ord, succ, pred, chr, for over each. }
type
  day = (mon, tue, wed, thu, fri, sat, sun);
  weekday = mon..fri;
  digit = '0'..'9';
  small = -3..3;
var
  d: day;
  w: weekday;
  c: char;
  g: digit;
  s: small;
  b: boolean;
  n: integer;
begin
  for d := mon to sun do write(ord(d):2);
  writeln;
  w := succ(tue);
  writeln(ord(w):1, ' ', ord(pred(sun)):1, ' ', ord(succ(mon)):1);
  n := 0;
  for w := mon to fri do n := n + 1;
  writeln(n:1, ' weekdays');
  for d := sun downto fri do write(ord(d):2);
  writeln;
  g := '7';
  c := succ(g);
  writeln(c, pred(c), chr(ord('A') + 2), ord('a'):4);
  for c := 'a' to 'e' do write(c);
  writeln;
  for s := -3 to 3 do write(s:3);
  writeln;
  b := false;
  writeln(b, succ(b), ord(true):2, false < true);
  writeln(odd(3), odd(-3), odd(0), odd(-maxint - 1));
  if d = fri then writeln('d stays at fri after the loop');
  case d of
    mon, tue: writeln('early');
    wed, thu: writeln('mid');
    fri, sat, sun: writeln('late')
  end
end.
