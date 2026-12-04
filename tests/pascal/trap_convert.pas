program trapconvert(output);
var x: real;
begin
  x := 32767.4;
  writeln(round(x):1);
  writeln(trunc(x * 2):1)
end.
