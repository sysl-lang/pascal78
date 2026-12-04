program trapfileeof(output, log);
{ Reading past the end of a file of integer traps EOF. What was written before the trap reaches
  both the console and the external file log, whose writes the trap completes. }
var f: file of integer;
    log: text;
    x: integer;
begin
  rewrite(log);
  writeln(log, 'before the trap');
  rewrite(f);
  write(f, 1);
  reset(f);
  read(f, x);
  writeln('read ', x:1);
  read(f, x);
  writeln('not reached')
end.
