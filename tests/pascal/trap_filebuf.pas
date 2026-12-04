program trapfilebuf(output);
{ The buffer variable of a textfile at its end has no value: looking at it traps EOF. }
var f: text;
    c: char;
begin
  rewrite(f);
  write(f, 'a');
  reset(f);
  c := f^;
  get(f);
  writeln('looked at ', c);
  c := f^
end.
