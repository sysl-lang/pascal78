program trapsetrange(output);
{ A set element outside 0..255, and then one outside a small set's storage. }
var
  s: set of 0..15;
  i: integer;
begin
  i := 15;
  s := [i];
  writeln(15 in s);
  i := 200;
  s := [i];
  writeln('never')
end.
