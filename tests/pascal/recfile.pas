program recfile(output);
{ A file of records: written through the buffer variable's fields, with write, and with a with over
  the buffer variable; read back with a with over f^ and get, and with read. }
type person = record
       name: packed array [1..5] of char;
       age: integer;
       member: boolean
     end;
var club: file of person;
    p: person;
    total: integer;
begin
  rewrite(club);
  club^.name := 'Ann  ';
  club^.age := 31;
  club^.member := true;
  put(club);
  p.name := 'Bob  ';
  p.age := 45;
  p.member := false;
  write(club, p);
  with club^ do
  begin
    name := 'Cy   ';
    age := 7;
    member := true
  end;
  put(club);
  reset(club);
  total := 0;
  while not eof(club) do
  begin
    with club^ do
    begin
      write(name, age:4);
      if member then writeln(' member') else writeln;
      total := total + age
    end;
    get(club)
  end;
  writeln('total age ', total:1);
  reset(club);
  read(club, p);
  read(club, p);
  writeln('second is ', p.name, '.')
end.
