program trapcase(output);
{ A case statement whose selector matches no label. }
var i: integer;
begin
  for i := 1 to 4 do
    case i of
      1, 2: write('a');
      4: write('b')
    end
end.
