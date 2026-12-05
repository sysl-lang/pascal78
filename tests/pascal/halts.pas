program halts(output, log);
{ UCSD Pascal's halt, from a routine three levels down with a scratch file open in every frame:
  the program ends at once and normally, the output written before it appears (the last line
  unfinished), and the external file log, being written, is completed on the host as at a normal end. }
var log: text;
    i: integer;

procedure a;
var t: text;
  procedure b;
  var u: text;
    procedure c;
    begin
      writeln(log, 'c halts');
      write('halting with this line unfinished');
      halt;
      writeln('not after halt')
    end;
  begin
    rewrite(u);
    writeln(u, 'scratch in b');
    c;
    writeln('not in b')
  end;
begin
  rewrite(t);
  writeln(t, 'scratch in a');
  b;
  writeln('not in a')
end;

begin
  rewrite(log);
  for i := 1 to 3 do writeln(log, 'line ', i:1);
  writeln('calling a');
  a;
  writeln('the program never reaches this')
end.
