program trapstrstr(output);
{ str into a string too short for the number's digits and sign traps STRING. }
var
  short: string[5];
begin
  str(12345, short);
  writeln(short);
  str(-12345, short);
  writeln('not reached')
end.
