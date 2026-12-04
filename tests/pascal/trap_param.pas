program trapparam(output);
{ A value parameter of a subrange type given a value outside it. }
type digit = 0..9;
var i: integer;

procedure show(d: digit);
begin
  write(d:2)
end;

begin
  for i := 7 to 12 do show(i)
end.
