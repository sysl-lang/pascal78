program trapfileunopened(output);
{ get on a file neither reset nor rewritten traps FILEMODE. }
var f: file of real;
begin
  writeln('start');
  get(f)
end.
