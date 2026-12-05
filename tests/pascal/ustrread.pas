program ustrread(input, output);
{ Reading UCSD strings: read takes the rest of the line and leaves its line end, an empty line reads
  as the empty string, characters beyond the string's maximum length are dropped, and a last line
  with no line end reads whole. }
var
  s: string;
  ten: string[10];
  c: char;
  i: integer;
begin
  readln(s);
  writeln('[', s, ']');
  readln(s);
  writeln('[', s, ']');
  readln(s);
  writeln('[', s, '] ', length(s):1);
  read(ten);
  writeln('[', ten, '] ', length(ten):1);
  writeln(eoln);
  readln;
  read(i);
  readln(s);
  writeln(i:1, '[', s, ']');
  read(c, s);
  writeln(c, '[', s, ']');
  readln;
  readln(s);
  writeln('[', s, ']', eof)
end.
