program oldnames(output);
{ A 1978 program naming its own things string, length, copy, pos, insert and concat: UCSD's names
  are predeclared like the Report's, so a program's own declarations hide them. }
type
  string = packed array [1..5] of char;
var
  length, pos: integer;
  s, copy: string;

procedure insert(x: integer);
begin
  writeln('insert ', x:1)
end;

function concat(a, b: integer): integer;
begin
  concat := a + b
end;

begin
  s := 'hello';
  copy := s;
  length := 5;
  pos := concat(2, 3);
  insert(length + pos);
  writeln(copy, ' ', s = 'hello')
end.
