program trapstrdelete(output);
{ delete reaching past the string's last character traps RANGE; reaching exactly to it does not. }
var
  t: string;
begin
  t := 'abc';
  delete(t, 3, 1);
  writeln(t);
  delete(t, 2, 2);
  writeln('not reached')
end.
