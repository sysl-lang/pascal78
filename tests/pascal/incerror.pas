program incerror(output);
{ An error in an included file names that file, its line and its column. }
{$I inc/bad.inc}
begin
  writeln(n)
end.
