program trapstrassign(output);
{ Assigning a string longer than the destination's maximum length traps STRING; one exactly as long
  does not. }
var
  s: string;
  short: string[3];
begin
  s := 'abc';
  short := s;
  writeln(short);
  s := 'abcd';
  short := s;
  writeln('not reached')
end.
