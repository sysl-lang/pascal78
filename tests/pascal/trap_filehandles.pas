program trapfilehandles(output);
{ Every file open at once holds a handle; the fourteenth beside the console is one too many, and
  traps FILEIO. }
var fs: array [1..14] of text;
    i: integer;
begin
  for i := 1 to 14 do
  begin
    rewrite(fs[i]);
    write(i:3)
  end
end.
