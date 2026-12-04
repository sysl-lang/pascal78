program eofeoln(output, empty, nonl, blank, nums);
{ eof and eoln at the edges of a textfile: an empty file, a last line with no line end, and empty
  lines, each shown a char at a time with [n] for a line end; then readln at the very end, and
  numbers read across lines, the last with no line end after it. }
var empty, nonl, blank, nums: text;
    n, sum: integer;

procedure show(var f: text);
var c: char;
begin
  reset(f);
  write('eof ', eof(f):1, ' eoln ', eoln(f):1, ': ');
  while not eof(f) do
    if eoln(f) then
    begin
      write('[n]');
      readln(f)
    end
    else
    begin
      read(f, c);
      write(c)
    end;
  writeln('|')
end;

begin
  show(empty);
  show(nonl);
  show(blank);
  reset(nonl);
  readln(nonl);
  writeln('after readln: eof ', eof(nonl):1);
  readln(nonl);
  writeln('readln at the end stays there: eof ', eof(nonl):1);
  reset(nums);
  sum := 0;
  while not eof(nums) do
  begin
    read(nums, n);
    sum := sum + n;
    write(n:1, ' eoln ', eoln(nums):1, '; ')
  end;
  writeln('sum ', sum:1)
end.
