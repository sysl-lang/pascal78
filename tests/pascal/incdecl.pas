program incdecl(output);
{ Include files, a UCSD extension: declarations from inc/decls.inc, which includes types.inc beside
  it, and statements from inc/show.inc. }
(*$I inc/decls.inc*)
var
  s: shape;
  total: integer;
begin
  total := 0;
  for s := circle to square do
  begin
    {$I inc/show.inc}
  end;
  writeln('total ', total:1)
end.
