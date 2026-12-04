program trapstack(output);
{ Recursion without end. }
var depth: integer;

procedure dive;
var pad: array [1..50] of integer;
begin
  depth := depth + 1;
  pad[1] := depth;
  dive
end;

begin
  depth := 0;
  dive
end.
