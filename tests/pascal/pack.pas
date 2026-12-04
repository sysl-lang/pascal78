program pack(output);
{ pack and unpack between unpacked and packed arrays of chars and of integers, from an offset. }
var
  a: array [1..10] of char;
  z: packed array [1..4] of char;
  n: array [0..5] of integer;
  pn: packed array [1..3] of integer;
  i: integer;
begin
  for i := 1 to 10 do a[i] := chr(ord('a') + i - 1);
  pack(a, 3, z);
  writeln(z);
  z := 'WXYZ';
  unpack(z, a, 7);
  for i := 1 to 10 do write(a[i]);
  writeln;
  for i := 0 to 5 do n[i] := i * 100;
  pack(n, 2, pn);
  writeln(pn[1]:4, pn[2]:4, pn[3]:4);
  pn[2] := -1;
  unpack(pn, n, 0);
  for i := 0 to 5 do write(n[i]:5);
  writeln
end.
