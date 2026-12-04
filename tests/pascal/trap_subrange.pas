program trapsubrange(output);
{ Assigning a value outside a subrange. }
var
  d: 1..12;
  i: integer;
begin
  for i := 10 to 20 do
  begin
    d := i;
    write(d:3)
  end
end.
