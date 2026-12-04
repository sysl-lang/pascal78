program withs(output);
{ with over records reached through a pointer, a variable index and a variable parameter, nested
  withs whose inner record hides an outer field, and a with record's address kept while the index
  that chose it changes. }
type
  pair = record a, b: integer end;
  box = record a: integer; inner: pair end;
  link = ^box;
var
  p: link;
  v: array [1..3] of pair;
  i: integer;
  bx: box;

procedure fill(var r: pair; k: integer);
begin
  with r do
  begin
    a := k; b := k * k
  end
end;

begin
  new(p);
  with p^ do
  begin
    a := 1; inner.a := 2; inner.b := 3
  end;
  writeln(p^.a:1, p^.inner.a:2, p^.inner.b:2);
  for i := 1 to 3 do
    with v[i] do
    begin
      a := i; b := 10 * i
    end;
  i := 2;
  with v[i] do
  begin
    i := 3;
    a := a + 100
  end;
  for i := 1 to 3 do write(v[i].a:4, v[i].b:3);
  writeln;
  fill(v[1], 7);
  writeln(v[1].a:1, ' ', v[1].b:1);
  bx.a := 5;
  with bx, inner do
  begin
    a := 9;
    b := 8
  end;
  writeln(bx.a:1, bx.inner.a:2, bx.inner.b:2)
end.
