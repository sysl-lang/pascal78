program integers(output);
{ Integer edge values: maxint and -maxint-1, div truncating toward zero, mod as ISO defines it,
  abs, sqr, and the widths of the extreme values. }
var
  i, j, lo: integer;
begin
  lo := -maxint - 1;
  writeln(maxint:1, ' ', lo:1, ' ', -maxint:1);
  writeln(maxint:8, lo:8);
  writeln(7 div 2:3, -7 div 2:3, 7 div (-2):3, -7 div (-2):3);
  writeln(7 mod 2:3, -7 mod 2:3, 0 mod 5:3, -10 mod 5:3, 32767 mod 10:3);
  writeln(abs(-5):3, abs(5):3, sqr(-12):5, sqr(181):7);
  writeln(lo div 1:7, lo mod 7:3, lo + 1 + maxint:3);
  i := 1000; j := 32;
  writeln(i * j:1);
  writeln(ord(maxint = 32767), ord(lo < -maxint));
  i := 0;
  for j := 1 to 1000 do i := i + j mod 7;
  writeln(i:1);
  writeln(-(-3):1, - 3 + 5:3, 2 - (-3):3)
end.
