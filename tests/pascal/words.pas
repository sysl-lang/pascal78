program words(input, output);
{ A word scanner built on sets of char: it counts the words of its input, their letters, the
  longest word, and which vowels occur at all. }
const
  maxlen = 20;
type
  word = packed array [1..maxlen] of char;
var
  letters, vowels, seen: set of char;
  c: char;
  w, longest: word;
  len, best, count, total, i: integer;
begin
  letters := ['a'..'z', 'A'..'Z'];
  vowels := ['a', 'e', 'i', 'o', 'u'];
  seen := [];
  count := 0; total := 0; best := 0;
  while not eof do
  begin
    if input^ in letters then
    begin
      len := 0;
      for i := 1 to maxlen do w[i] := ' ';
      while input^ in letters do
      begin
        read(c);
        if c in ['A'..'Z'] then c := chr(ord(c) - ord('A') + ord('a'));
        if len < maxlen then
        begin
          len := len + 1; w[len] := c
        end;
        seen := seen + [c] * vowels
      end;
      count := count + 1;
      total := total + len;
      if len > best then
      begin
        best := len; longest := w
      end
    end
    else get(input)
  end;
  writeln(count:1, ' words, ', total:1, ' letters');
  writeln('longest: ', longest:best);
  write('vowels:');
  for c := 'a' to 'z' do
    if c in seen then write(' ', c);
  writeln
end.
