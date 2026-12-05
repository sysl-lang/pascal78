program trapstrindex(output);
{ A string's characters are 1..its current length: the index just past it traps RANGE, though it is
  within the string's maximum length. }
var
  s: string;
  i: integer;
begin
  s := 'abc';
  i := 3;
  writeln(s[i]);
  i := 4;
  writeln(s[i])
end.
