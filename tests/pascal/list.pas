program list(output);
{ A linked list with new and dispose: insertion in order, reversal, deletion, a pointer type declared
  before its target, and new and dispose with variant tags. }
type
  link = ^node;
  node = record
    value: integer;
    next: link
  end;
  kind = (leaf, pair);
  tree = ^cell;
  cell = record
    case k: kind of
      leaf: (n: integer);
      pair: (left, right: tree)
  end;
var
  head, p, q: link;
  i: integer;
  t: tree;

procedure insert(var h: link; v: integer);
var p: link;
begin
  if h = nil then
  begin
    new(p); p^.value := v; p^.next := nil; h := p
  end
  else if v < h^.value then
  begin
    new(p); p^.value := v; p^.next := h; h := p
  end
  else insert(h^.next, v)
end;

procedure print(p: link);
begin
  while p <> nil do
  begin
    write(p^.value:4);
    p := p^.next
  end;
  writeln
end;

function reverse(p: link): link;
var r, n: link;
begin
  r := nil;
  while p <> nil do
  begin
    n := p^.next; p^.next := r; r := p; p := n
  end;
  reverse := r
end;

procedure delete(var h: link; v: integer);
var p: link;
begin
  if h <> nil then
    if h^.value = v then
    begin
      p := h; h := h^.next; dispose(p)
    end
    else delete(h^.next, v)
end;

function leafof(v: integer): tree;
var t: tree;
begin
  new(t, leaf); t^.k := leaf; t^.n := v; leafof := t
end;

function sum(t: tree): integer;
begin
  if t^.k = leaf then sum := t^.n
  else sum := sum(t^.left) + sum(t^.right)
end;

begin
  head := nil;
  insert(head, 30); insert(head, 10); insert(head, 40); insert(head, 20);
  for i := 1 to 3 do insert(head, i * 5);
  print(head);
  head := reverse(head);
  print(head);
  delete(head, 40); delete(head, 5); delete(head, 99);
  print(head);
  while head <> nil do
  begin
    p := head; head := head^.next; dispose(p)
  end;
  print(head);
  new(t, pair); t^.k := pair;
  t^.left := leafof(3);
  new(q);
  t^.right := leafof(4);
  writeln(sum(t):1);
  dispose(t^.left, leaf);
  dispose(t, pair);
  writeln(t = nil)
end.
