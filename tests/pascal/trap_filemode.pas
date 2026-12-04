program trapfilemode(output);
{ Writing to a file that reset opened for reading traps FILEMODE. }
var f: text;
begin
  rewrite(f);
  writeln(f, 'x');
  reset(f);
  writeln('reading');
  write(f, 'y')
end.
