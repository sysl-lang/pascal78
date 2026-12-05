program trapstrinsert(output);
{ insert into a string that cannot hold the result traps STRING; filling it exactly does not. }
var
  short: string[3];
begin
  short := 'ab';
  insert('c', short, 1);
  writeln(short);
  insert('d', short, 1);
  writeln('not reached')
end.
