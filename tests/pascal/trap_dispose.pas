program trapdispose(output);
{ Disposing of a block twice, through a second pointer. }
type p = ^integer;
var a, b: p;
begin
  new(a);
  b := a;
  dispose(a);
  writeln(a = nil);
  dispose(b)
end.
