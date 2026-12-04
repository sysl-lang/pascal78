program trapindex(output);
{ An index outside the array's bounds. }
var
  a: array [1..5] of integer;
  i: integer;
begin
  for i := 0 to 5 do a[i] := i;
  writeln('never')
end.
