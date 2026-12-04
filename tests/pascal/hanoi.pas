program hanoi(output);
{ The Towers of Hanoi: recursion with value parameters. }
var
  moves: integer;

procedure move(n: integer; source, target, spare: char);
begin
  if n > 0 then
  begin
    move(n - 1, source, spare, target);
    moves := moves + 1;
    if n >= 3 then writeln('disc ', n:1, ': ', source, ' -> ', target);
    move(n - 1, spare, target, source)
  end
end;

begin
  moves := 0;
  move(4, 'A', 'C', 'B');
  writeln(moves:1, ' moves')
end.
