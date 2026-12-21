unit ConsoleText;

{ Text helpers of the console client, kept apart from jvcs.dpr so they can be tested. }

interface

uses
  System.Classes;

function FmtStamp(DateTime: TDateTime): string;
// GetParamStr copied from System (not exposed in interface section)
function GetParamStr(P: PChar; var Param: string): PChar;
// similar to System.ParamCount / System.ParamStr except they take Line instead of the command line;
// there is no parameter with index 0
function LineParamCount(const Line: string): Integer;
function LineParamStr(const Line: string; Index: Integer): string;
function RawCommandLineFrom(const ACmdLine: string; AIndex: Integer): string;
// Cuts or pads S to exactly Width characters; a cut text ends with '...'
function StrAlign(const S: string; Width: Integer; PadChar: Char = ' '): string;
// First line of Text, at most Chars characters; a cut text ends with '...'
function TrimLines(const Text: string; Chars: Integer): string;
// Same result as JCL StrTokenToStrings: clears List and splits S on Separator
procedure SplitTokens(const S: string; Separator: Char; const List: TStrings);

implementation

uses
  Winapi.Windows, System.SysUtils;

function FmtStamp(DateTime: TDateTime): string;
begin
  Result := FormatDateTime('dd.mm.yyyy hh:nn:ss', DateTime);
end;

// GetParamStr copied from System (not exposed in interface section)
function GetParamStr(P: PChar; var Param: string): PChar;
var
  I, Len: Integer;
  Start, S, Q: PChar;
begin
  while True do
  begin
    while (P[0] <> #0) and (P[0] <= ' ') do
      P := CharNext(P);
    if (P[0] = '"') and (P[1] = '"') then Inc(P, 2) else Break;
  end;
  Len := 0;
  Start := P;
  while P[0] > ' ' do
  begin
    if P[0] = '"' then
    begin
      P := CharNext(P);
      while (P[0] <> #0) and (P[0] <> '"') do
      begin
        Q := CharNext(P);
        Inc(Len, Q - P);
        P := Q;
      end;
      if P[0] <> #0 then
        P := CharNext(P);
    end
    else
    begin
      Q := CharNext(P);
      Inc(Len, Q - P);
      P := Q;
    end;
  end;

  SetLength(Param, Len);

  P := Start;
  S := Pointer(Param);
  I := 0;
  while P[0] > ' ' do
  begin
    if P[0] = '"' then
    begin
      P := CharNext(P);
      while (P[0] <> #0) and (P[0] <> '"') do
      begin
        Q := CharNext(P);
        while P < Q do
        begin
          S[I] := P^;
          Inc(P);
          Inc(I);
        end;
      end;
      if P[0] <> #0 then P := CharNext(P);
    end
    else
    begin
      Q := CharNext(P);
      while P < Q do
      begin
        S[I] := P^;
        Inc(P);
        Inc(I);
      end;
    end;
  end;

  Result := P;
end;

// similar to System.ParamCount except it takes Line parameter instead of command line
// there is no parameter with index 0
function LineParamCount(const Line: string): Integer;
var
  P: PChar;
  S: string;
begin
  Result := 0;
  P := PChar(Line);
  while True do
  begin
    P := GetParamStr(P, S);
    if S = '' then
      Break;
    Inc(Result);
  end;
end;

// similar to System.ParamStr except it takes Line parameter instead of command line
function LineParamStr(const Line: string; Index: Integer): string;
var
  P: PChar;
begin
  Result := '';
  if Index > 0 then // LineParamStr(0) doesn't make sense
  begin
    P := PChar(Line);
    while True do
    begin
      P := GetParamStr(P, Result);
      Dec(Index);
      if (Index = 0) or (Result = '') then
        Break;
    end;
  end;
end;

// Text of the command line ACmdLine starting at parameter number AIndex
// (parameter 0 is the program itself)
function RawCommandLineFrom(const ACmdLine: string; AIndex: Integer): string;
var
  P: PChar;
  S: string;
  N: Integer;
begin
  P := PChar(ACmdLine);
  for N := 0 to AIndex - 1 do
    P := GetParamStr(P, S);
  while (P[0] <> #0) and (P[0] <= ' ') do
    Inc(P);
  Result := P;
end;

function StrAlign(const S: string; Width: Integer; PadChar: Char = ' '): string;
begin
  if Width <= 0 then
    Result := ''
  else
  if Length(S) > Width then
  begin
    Result := Copy(S, 1, Width);
    if Width > 3 then
      Result := Copy(Result, 1, Width - 3) + '...'
    else
      Result := StringOfChar('.', Width);
  end
  else
    Result := S + StringOfChar(PadChar, Width - Length(S));
end;

function TrimLines(const Text: string; Chars: Integer): string;
var
  TrimPos: Integer;
begin
  Result := '';
  if Text = '' then
    Exit;

  TrimPos := Pos(sLineBreak, Text);
  if (TrimPos = 0) or (TrimPos > Chars) then
    TrimPos := Chars;
  Result := Copy(Text, 1, TrimPos);
  if TrimPos < Length(Text) then
  begin
    if Length(Result) > 3 then
      Result := Copy(Result, 1, Length(Result) - 3) + '...'
    else
      Result := '...';
  end;
end;

procedure SplitTokens(const S: string; Separator: Char; const List: TStrings);
var
  Token: string;
begin
  List.BeginUpdate;
  try
    List.Clear;
    for Token in S.Split([Separator]) do
      List.Add(Token);
  finally
    List.EndUpdate;
  end;
end;

end.