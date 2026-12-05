program trapstrcopy(output);
{ copy reaching past the string's last character traps RANGE; reaching exactly to it does not. }
var
  s: string;
begin
  s := 'abc';
  writeln(copy(s, 2, 2));
  writeln(copy(s, 2, 3))
end.
