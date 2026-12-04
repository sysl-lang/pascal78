program intfile(output, nums);
{ A file of integer: written with write and with put, read back with read, and with get and the
  buffer variable, summed until eof, then emptied by rewrite. The external file nums holds integers
  whose little-endian bytes happen to spell text: 16961 is 'AB'. }
var f, nums: file of integer;
    i, x, sum: integer;
begin
  rewrite(f);
  for i := 1 to 5 do write(f, i * i);
  f^ := 100;
  put(f);
  writeln('eof while writing:', eof(f));
  reset(f);
  writeln('first ', f^:1, ' eof ', eof(f));
  sum := 0;
  while not eof(f) do
  begin
    read(f, x);
    sum := sum + x
  end;
  writeln('sum ', sum:1);
  reset(f);
  get(f);
  get(f);
  writeln('third ', f^:1);
  rewrite(f);
  reset(f);
  writeln('emptied:', eof(f));
  rewrite(nums);
  write(nums, 16961, 17475);
  nums^ := 2629;
  put(nums)
end.
