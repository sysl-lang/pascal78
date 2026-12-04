program reals(output);
{ Reals: arithmetic, an integer meeting a real on either side, the floating and fixed forms with
  widths, trunc and round (halves away from zero), and the standard functions on exact cases. }
var
  x, y: real;
  i: integer;
begin
  x := 1.5;
  y := x * 4 + 1;
  writeln(y);
  writeln(y:10);
  writeln(y:1);
  writeln(y:8:3, x:6:1, -x:6:1);
  writeln(7 / 2:6:2, 1 / 4:6:3, 10 / 4 * 2:6:1);
  i := 3;
  writeln(i + x:5:1, x + i:5:1, i * x:5:1, x - i:5:1, i - x:5:1);
  writeln(i < x, x < i, i = 3.0, 1.5 = x);
  writeln(trunc(2.7):3, trunc(-2.7):3, round(2.5):3, round(-2.5):3, round(2.4999):3);
  writeln(sqrt(16.0):6:2, sqrt(2):10:6, abs(-2.25):6:2, sqr(1.5):6:2);
  writeln(sin(0):5:1, cos(0):5:1, exp(0):5:1, ln(1):5:1, arctan(0):5:1);
  writeln(0.1 + 0.2:12:9);
  writeln(1e10:13, -1.0e-5:13, 0.0:13);
  writeln(123456.7:12:1, 2.5e-3:10:4);
  x := -0.001;
  writeln(x:6:2);
  writeln(maxint * 1.0:10:1, -maxint - 1.0:10:1)
end.
