program trapreadrange(input, output);
{ Reading a value outside the subrange of the variable read. }
var d: 1..9;
begin
  read(d);
  writeln(d:1);
  read(d);
  writeln('never')
end.
