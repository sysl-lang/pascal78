program trapnil(output);
{ A field of a record reached through nil. }
type
  p = ^r;
  r = record a, b: integer end;
var q: p;
begin
  new(q);
  q^.b := 3;
  writeln(q^.b:1);
  q := nil;
  writeln(q^.b:1)
end.
