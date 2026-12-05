program exitnames(output);
{ exit and halt are standard names, not word symbols: a program may declare its own, as it may
  declare its own write or abs, and its declaration hides the standard one in its scope only. A
  1978 program that uses either name keeps its meaning. }
var calls: integer;

procedure exit(code: integer);
begin
  calls := calls + 1;
  writeln('my exit ', code:1)
end;

procedure p;
var halt: integer;
begin
  halt := 7;
  writeln('my halt holds ', halt:1);
  exit(halt)
end;

begin
  calls := 0;
  exit(3);
  p;
  writeln('calls ', calls:1);
  halt;
  writeln('the standard halt ended the program')
end.
