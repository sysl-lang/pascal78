program sieve(output);
{ The primes below 200 by Eratosthenes' sieve, ten to a line. }
const
  n = 200;
var
  composite: packed array [2..n] of boolean;
  i, j, count: integer;
begin
  for i := 2 to n do composite[i] := false;
  count := 0;
  for i := 2 to n do
    if not composite[i] then
    begin
      write(i:5);
      count := count + 1;
      if count mod 10 = 0 then writeln;
      if i <= n div i then
      begin
        j := i * i;
        while j <= n do
        begin
          composite[j] := true;
          j := j + i
        end
      end
    end;
  writeln;
  writeln(count, ' primes')
end.
