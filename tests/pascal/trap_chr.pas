program trapchr(output);
var i: integer;
begin
  i := 255;
  write(ord(chr(i)):1);
  writeln(chr(i + 1))
end.
