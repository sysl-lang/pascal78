program trapstreof(input, output);
{ Reading a string at the end of the input traps EOF, as reading a char does. }
var
  s: string;
begin
  readln(s);
  writeln(s);
  readln(s);
  writeln('not reached')
end.
