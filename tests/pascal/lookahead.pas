program lookahead(output, words);
{ The buffer variable as a look-ahead: the Report's merge of two ordered files of integer into a
  third, comparing f^ and g^; then the words and numbers of a textfile told apart by peeking at
  each one's first character before reading it. }
type ints = file of integer;
var f, g, h: ints;
    words: text;
    endfg: boolean;
    n: integer;
    c: char;

procedure fill(var x: ints; a, b, step: integer);
var i: integer;
begin
  rewrite(x);
  i := a;
  while i <= b do
  begin
    write(x, i);
    i := i + step
  end
end;

begin
  fill(f, 1, 9, 2);
  fill(g, 2, 12, 4);
  reset(f);
  reset(g);
  rewrite(h);
  endfg := eof(f) or eof(g);
  while not endfg do
  begin
    if f^ < g^ then
    begin
      h^ := f^;
      get(f);
      endfg := eof(f)
    end
    else
    begin
      h^ := g^;
      get(g);
      endfg := eof(g)
    end;
    put(h)
  end;
  while not eof(g) do
  begin
    h^ := g^;
    put(h);
    get(g)
  end;
  while not eof(f) do
  begin
    h^ := f^;
    put(h);
    get(f)
  end;
  reset(h);
  while not eof(h) do
  begin
    read(h, n);
    write(n:3)
  end;
  writeln;
  reset(words);
  while not eof(words) do
    if eoln(words) then
    begin
      readln(words);
      writeln
    end
    else if words^ = ' ' then get(words)
    else if words^ in ['0'..'9'] then
    begin
      read(words, n);
      write('<', n:1, '>')
    end
    else
    begin
      write('"');
      while not eoln(words) and (words^ <> ' ') do
      begin
        read(words, c);
        write(c)
      end;
      write('"')
    end
end.
