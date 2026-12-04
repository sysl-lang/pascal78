program trapcasechain(output);
{ A case statement with labels too sparse for a table, whose selector matches none. }
var i: integer;
begin
  i := 1000;
  while true do
  begin
    case i of
      1000: write('thousand ');
      30000: write('thirty thousand ');
      -30000: write('minus ')
    end;
    if i = 1000 then i := 30000 else if i = 30000 then i := -30000 else i := 5
  end
end.
