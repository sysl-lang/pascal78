program queens(output);
{ The eight queens by backtracking: the first solution in full, then how many there are. }
var
  col: array [1..8] of integer;
  rowfree: array [1..8] of boolean;
  up: array [2..16] of boolean;
  down: array [-7..7] of boolean;
  i, solutions: integer;
  shown: boolean;

procedure print;
var r, c: integer;
begin
  for r := 1 to 8 do
  begin
    for c := 1 to 8 do
      if col[c] = r then write(' Q') else write(' .');
    writeln
  end
end;

procedure place(c: integer);
var r: integer;
begin
  for r := 1 to 8 do
    if rowfree[r] and up[r + c] and down[r - c] then
    begin
      col[c] := r;
      rowfree[r] := false; up[r + c] := false; down[r - c] := false;
      if c < 8 then place(c + 1)
      else
      begin
        solutions := solutions + 1;
        if not shown then
        begin
          print; shown := true
        end
      end;
      rowfree[r] := true; up[r + c] := true; down[r - c] := true
    end
end;

begin
  for i := 1 to 8 do rowfree[i] := true;
  for i := 2 to 16 do up[i] := true;
  for i := -7 to 7 do down[i] := true;
  solutions := 0;
  shown := false;
  place(1);
  writeln(solutions:1, ' solutions')
end.
