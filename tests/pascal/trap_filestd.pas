program trapfilestd(input, output);
{ The program heading opens input and output; resetting input through a variable parameter, where
  the compiler cannot see it, traps FILEMODE. }
procedure again(var f: text);
begin
  reset(f)
end;

begin
  writeln('start');
  again(input)
end.
