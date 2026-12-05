program trapstrparam(output);
{ A string value parameter takes a string of any maximum length, and its value is checked against
  the parameter's own as it is copied: too long traps STRING. }
type
  three = string[3];
var
  s: string;

procedure p(v: three);
begin
  writeln(v)
end;

begin
  p('abc');
  s := 'xyz';
  p(s);
  s := 'abcd';
  p(s)
end.
