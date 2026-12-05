program trapstrinspos(output);
{ insert places its string before a character or just after the last one: one place further traps
  RANGE. }
var
  s: string[10];
begin
  s := 'ab';
  insert('c', s, 3);
  writeln(s);
  insert('d', s, 5);
  writeln('not reached')
end.
