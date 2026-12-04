program trapfileinput(output, data);
{ Reading an integer from a textfile whose next item is not a number traps INPUT. }
var data: text;
    n: integer;
begin
  reset(data);
  read(data, n);
  writeln('read ', n:1);
  read(data, n)
end.
