program trapstrcopy0(output);
{ copy from character 0 traps RANGE, even of no characters. }
var
  s: string;
  i: integer;
begin
  s := 'abc';
  i := 1;
  writeln('[', copy(s, i, 0), ']');
  i := 0;
  writeln('[', copy(s, i, 0), ']')
end.
