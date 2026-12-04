program trapoverflow(output);
var i: integer;
begin
  i := maxint;
  writeln('before');
  i := i + 1;
  writeln('never')
end.
