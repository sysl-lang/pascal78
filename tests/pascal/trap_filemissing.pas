program trapfilemissing(output, data);
{ Resetting an external file that does not exist traps FILEIO. }
var data: text;
begin
  writeln('opening');
  reset(data)
end.
