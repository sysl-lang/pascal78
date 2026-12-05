program ustrings(output);
{ UCSD strings: string and string[n], assignment across maximum lengths, characters by index, the
  routines at their boundaries, comparison, field widths, value and var parameters, and strings in
  records and arrays. }
const
  greeting = 'hi there';
type
  name = string[10];
  person = record
    first: name;
    age: integer
  end;
var
  s, t: string;
  short: string[3];
  big: string[255];
  i: integer;
  c: char;
  people: array [1..2] of person;
  words: array [1..3] of string[5];

procedure show(v: string);
begin
  writeln('[', v, '] ', length(v):1)
end;

procedure shout(var v: string);
var
  k: integer;
begin
  for k := 1 to length(v) do
    if (v[k] >= 'a') and (v[k] <= 'z') then
      v[k] := chr(ord(v[k]) - 32)
end;

procedure grow(var v: name);
begin
  v := concat(v, '!')
end;

procedure change(v: string);
begin
  v := 'changed';
  show(v)
end;

begin
  s := '';
  show(s);
  s := 'x';
  show(s);
  s := 'hello';
  show(s);
  show('lit');
  show(concat('a', 'b'));
  t := s;
  shout(t);
  writeln(s, ' ', t);
  change(s);
  writeln(s);
  writeln(s[1], s[5], length(s):2);
  s[1] := 'j';
  writeln(s);
  short := 'abc';
  writeln(short, length(short):2);
  short := copy(s, 2, 3);
  writeln(short);
  t := concat(s, ', ', 'w', 'orld');
  writeln(t);
  t := concat(s);
  writeln(t);
  writeln('[', copy(s, 1, 5), ']');
  writeln('[', copy(s, 5, 1), ']');
  writeln('[', copy(s, 6, 0), ']');
  writeln('[', copy(s, 1, 0), ']');
  writeln(pos('l', s):3, pos('lo', s):3, pos('jello', s):3, pos('z', s):3, pos('', s):3, pos('jellos', s):3);
  t := 'abcdef';
  delete(t, 1, 1);
  writeln(t);
  delete(t, 5, 1);
  writeln(t);
  delete(t, 2, 2);
  writeln(t);
  delete(t, 3, 0);
  writeln('[', t, ']');
  delete(t, 1, 2);
  writeln('[', t, ']');
  t := 'ace';
  insert('b', t, 2);
  writeln(t);
  insert('d', t, 4);
  writeln(t);
  insert('f', t, 6);
  writeln(t);
  insert('>>', t, 1);
  writeln(t);
  insert('', t, 3);
  writeln(t);
  insert(t, t, 1);
  writeln(t);
  short := 'ab';
  insert('c', short, 3);
  writeln(short);
  str(0, t);
  writeln('[', t, ']');
  str(-maxint - 1, t);
  writeln('[', t, ']');
  str(12345, t);
  writeln(t, ' ', length(t):1);
  str(999, short);
  writeln(short);
  writeln('abc' < s, s = 'jello', s <> 'jell', 'jell' < s, s <= 'jell', '' < s, s >= s, 'x' > s);
  t := '999';
  writeln(short = t, t < '9990', concat(t, '0') > t, '' = '', s = 'Jello');
  s := 'abc';
  writeln('|', s:5, '|', s:2, '|', s:0, '|', s:3, '|');
  big := 'xyz';
  short := big;
  writeln(short);
  people[1].first := 'Ada';
  people[1].age := 36;
  people[2] := people[1];
  people[2].first := concat(people[2].first, ' L.');
  grow(people[1].first);
  writeln(people[1].first, ' ', people[2].first, ' ', people[2].age:1);
  for i := 1 to 3 do
    str(i * 11, words[i]);
  writeln(words[1], words[2], words[3]);
  words[2, 1] := 'x';
  words[3][2] := 'y';
  writeln(words[2], words[3]);
  c := s[2];
  writeln(c);
  t := greeting;
  writeln(t, length(t):2, length(greeting):2, length('a'):2, length(''):2)
end.
