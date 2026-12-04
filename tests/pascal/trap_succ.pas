program trapsucc(output);
{ succ of an enumeration's last value. }
type color = (red, green, blue);
var c: color;
begin
  c := red;
  while true do
  begin
    write(ord(c):2);
    c := succ(c)
  end
end.
