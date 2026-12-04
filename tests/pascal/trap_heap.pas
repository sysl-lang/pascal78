program traplheap(output);
{ new without end. }
type
  block = array [1..1000] of integer;
  p = ^block;
var
  q: p;
  n: integer;
begin
  n := 0;
  while true do
  begin
    new(q);
    n := n + 1;
    if n mod 10 = 0 then write(n:3)
  end
end.
