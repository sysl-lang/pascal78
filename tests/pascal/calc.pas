program calc(input, output);
{ A recursive descent calculator: each input line is an integer expression with + - * / ( ) and
  unary minus; its value is printed, or where it went wrong. A syntax error leaves by a goto. }
label 1, 2, 9;
var
  ch: char;

procedure next;
begin
  repeat
    if eoln then ch := '.' else read(ch)
  until ch <> ' '
end;

procedure error(msg: char);
begin
  writeln('error ', msg);
  goto 9
end;

function expression: integer; forward;

function factor: integer;
var v: integer;
begin
  if ch = '(' then
  begin
    next;
    v := expression;
    if ch <> ')' then error(')');
    next;
    factor := v
  end
  else if ch = '-' then
  begin
    next;
    factor := -factor
  end
  else if ch in ['0'..'9'] then
  begin
    v := 0;
    while ch in ['0'..'9'] do
    begin
      v := 10 * v + (ord(ch) - ord('0'));
      next
    end;
    factor := v
  end
  else error('f')
end;

function term: integer;
var v: integer;
    op: char;
begin
  v := factor;
  while ch in ['*', '/'] do
  begin
    op := ch;
    next;
    if op = '*' then v := v * factor else v := v div factor
  end;
  term := v
end;

function expression;
var v: integer;
    op: char;
begin
  v := term;
  while (ch = '+') or (ch = '-') do
  begin
    op := ch;
    next;
    if op = '+' then v := v + term else v := v - term
  end;
  expression := v
end;

begin
1: if eof then goto 2;
  next;
  writeln(expression:1);
  if ch <> '.' then error('.');
9: readln;
  goto 1;
2:
end.
