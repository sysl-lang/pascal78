program trapstrindex0(output);
{ Index 0, the length byte's place, is no character: it traps RANGE, as UCSD's checked strings do. }
var
  s: string;
  i: integer;
  c: char;
begin
  s := 'abc';
  i := 1;
  writeln(s[i]);
  i := 0;
  c := s[i];
  writeln('not reached')
end.
