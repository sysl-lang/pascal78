program records(output);
{ Records: nested, in arrays, packed, with variant parts; with statements, whole-record assignment,
  and records passed by value (copied) and by reference. }
type
  point = record x, y: integer end;
  shape = (circle, rect, tri);
  figure = record
    name: packed array [1..6] of char;
    at: point;
    case kind: shape of
      circle: (radius: integer);
      rect: (w, h: integer);
      tri: (a, b, c: integer)
  end;
  flags = packed record
    on, off: boolean;
    level: 0..200;
    code: char
  end;
var
  p, q: point;
  f: array [1..3] of figure;
  i, total: integer;
  fl: flags;

procedure shift(var r: point; dx, dy: integer);
begin
  r.x := r.x + dx;
  r.y := r.y + dy
end;

procedure try(r: point);
begin
  r.x := 999;
  writeln('inside: ', r.x:1, ',', r.y:1)
end;

function area(var g: figure): integer;
begin
  with g do
    case kind of
      circle: area := 3 * radius * radius;
      rect: area := w * h;
      tri: area := (a * b) div 2
    end
end;

begin
  p.x := 1; p.y := 2;
  q := p;
  shift(q, 10, 20);
  writeln(p.x:1, ',', p.y:1, ' ', q.x:1, ',', q.y:1);
  try(q);
  writeln('after: ', q.x:1, ',', q.y:1);
  with f[1] do
  begin
    name := 'disc  '; at := p; kind := circle; radius := 5
  end;
  with f[2], at do
  begin
    name := 'square'; x := 7; y := 8; kind := rect; w := 4; h := 6
  end;
  f[3].name := 'wedge '; f[3].kind := tri;
  f[3].a := 3; f[3].b := 5; f[3].c := 0;
  total := 0;
  for i := 1 to 3 do
  begin
    writeln(f[i].name, area(f[i]):5, f[i].at.x:3, f[i].at.y:3);
    total := total + area(f[i])
  end;
  writeln('total ', total:1);
  with fl do
  begin
    on := true; off := false; level := 200; code := 'z'
  end;
  writeln(fl.on, fl.off, fl.level:4, fl.code:2);
  if f[1].name < f[2].name then writeln('disc   < square');
  if f[2].name = 'square' then writeln('equal names')
end.
