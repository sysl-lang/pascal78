program trapforbound(output);
{ A for statement whose final value lies outside its control variable's type: the check comes
  before the body runs at all. An empty range checks nothing. }
var
  d: 1..5;
  n: integer;
begin
  n := 0;
  for d := 3 to n do writeln('never');
  writeln('empty range');
  n := 7;
  for d := 1 to n do write(d:2)
end.
