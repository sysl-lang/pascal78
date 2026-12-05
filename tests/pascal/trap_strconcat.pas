program trapstrconcat(output);
{ concat answers at most 255 characters: 255 is made, 256 traps STRING. }
var
  big, t: string[255];
  i: integer;
begin
  big := '';
  for i := 1 to 200 do
    big := concat(big, 'x');
  t := concat(big, copy(big, 1, 55));
  writeln(length(t):1);
  t := concat(big, copy(big, 1, 56));
  writeln('not reached')
end.
