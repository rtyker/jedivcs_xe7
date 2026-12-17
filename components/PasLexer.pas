unit PasLexer;

// Lightweight Object Pascal tokenizer. Replaces the external mwPasLex parser that is not
// part of this project. Used to find unit names, uses clauses, include/resource directives,
// external/exports declarations and TODO markers in comments.
//
// Two ways to advance:
//   Next       - returns every token, comments included
//   NextNoJunk - skips comments
// LineNumber is the 1-based line where the current token starts.

interface

uses
  System.Classes;

type
  TPasTokenId = (
    ptNull,            // end of source
    ptIdentifier,      // identifier that is not a keyword
    ptUnit,            // keyword 'unit'
    ptLibrary,         // keyword 'library'
    ptProgram,         // keyword 'program'
    ptUses,            // keyword 'uses'
    ptIn,              // keyword 'in'
    ptExport,          // keyword 'export'
    ptExports,         // keyword 'exports'
    ptExternal,        // keyword 'external'
    ptSemiColon,       // ;
    ptComma,           // ,
    ptIncludeDirect,   // {$I file} or {$INCLUDE file}
    ptResourceDirect,  // {$R file} or {$RESOURCE file}
    ptCompDirect,      // any other compiler directive {$...}
    ptComment,         // { ... }, (* ... *) or // ...
    ptString,          // 'literal'
    ptNumber,          // numeric literal
    ptSymbol           // any other single character
  );

  TPasLexer = class
  private
    FSource: string;
    FPos: Integer;           // 1-based index of the next character to read
    FToken: string;
    FTokenId: TPasTokenId;
    FLineNumber: Integer;    // line of the current token start
    FLine: Integer;          // running line count up to FPos
    FLinePos: Integer;       // position up to which FLine has been counted
    procedure ScanToken;
    procedure SkipBlanks;
    procedure CountLinesTo(APos: Integer);
  public
    constructor Create(const ASource: string);
    // Advances to the next token, comments included.
    procedure Next;
    // Advances to the next token, skipping comments.
    procedure NextNoJunk;
    property Token: string read FToken;
    property TokenID: TPasTokenId read FTokenId;
    property LineNumber: Integer read FLineNumber;
  end;

// Reads the whole stream as an ANSI string (Pascal sources are read in their code page).
function StreamToString(AStream: TStream): string;

implementation

uses
  System.SysUtils;

function StreamToString(AStream: TStream): string;
var
  Buf: TBytes;
begin
  AStream.Position := 0;
  SetLength(Buf, AStream.Size);
  if Length(Buf) > 0 then
    AStream.ReadBuffer(Buf[0], Length(Buf));
  Result := TEncoding.ANSI.GetString(Buf);
end;

function IsIdentStart(C: Char): Boolean; inline;
begin
  Result := (C = '_') or ((C >= 'A') and (C <= 'Z')) or ((C >= 'a') and (C <= 'z'));
end;

function IsIdentChar(C: Char): Boolean; inline;
begin
  Result := IsIdentStart(C) or ((C >= '0') and (C <= '9'));
end;

constructor TPasLexer.Create(const ASource: string);
begin
  inherited Create;
  FSource := ASource;
  FPos := 1;
  FToken := '';
  FTokenId := ptNull;
  FLine := 1;
  FLinePos := 1;
  FLineNumber := 1;
  Next; // prime the first token, so TokenID is valid right after Create
end;

procedure TPasLexer.CountLinesTo(APos: Integer);
var
  I: Integer;
begin
  // counts LF characters so that CR LF and LF both advance one line
  for I := FLinePos to APos - 1 do
    if (I <= Length(FSource)) and (FSource[I] = #10) then
      Inc(FLine);
  if APos > FLinePos then
    FLinePos := APos;
end;

procedure TPasLexer.SkipBlanks;
var
  Len: Integer;
begin
  Len := Length(FSource);
  while (FPos <= Len) and CharInSet(FSource[FPos], [' ', #9, #10, #13]) do
    Inc(FPos);
end;

procedure TPasLexer.ScanToken;
var
  Start, Len: Integer;
  Upper: string;
  C: Char;
begin
  Len := Length(FSource);
  Start := FPos;
  C := FSource[FPos];

  // comments: // ..., { ... }, (* ... *)
  if (C = '/') and (FPos < Len) and (FSource[FPos + 1] = '/') then
  begin
    while (FPos <= Len) and not CharInSet(FSource[FPos], [#10, #13]) do
      Inc(FPos);
    FToken := Copy(FSource, Start, FPos - Start);
    FTokenId := ptComment;
    Exit;
  end;

  if (C = '(') and (FPos < Len) and (FSource[FPos + 1] = '*') and
    not ((FPos + 2 <= Len) and (FSource[FPos + 2] = '$')) then
  begin
    Inc(FPos, 2);
    while (FPos < Len) and not ((FSource[FPos] = '*') and (FSource[FPos + 1] = ')')) do
      Inc(FPos);
    Inc(FPos, 2);
    if FPos > Len + 1 then
      FPos := Len + 1;
    FToken := Copy(FSource, Start, FPos - Start);
    FTokenId := ptComment;
    Exit;
  end;

  if (C = '{') and not ((FPos < Len) and (FSource[FPos + 1] = '$')) then
  begin
    while (FPos <= Len) and (FSource[FPos] <> '}') do
      Inc(FPos);
    Inc(FPos);
    if FPos > Len + 1 then
      FPos := Len + 1;
    FToken := Copy(FSource, Start, FPos - Start);
    FTokenId := ptComment;
    Exit;
  end;

  // compiler directive {$...}
  if (C = '{') then
  begin
    while (FPos <= Len) and (FSource[FPos] <> '}') do
      Inc(FPos);
    Inc(FPos);
    if FPos > Len + 1 then
      FPos := Len + 1;
    FToken := Copy(FSource, Start, FPos - Start);
    Upper := UpperCase(FToken);
    if (Copy(Upper, 1, 4) = '{$I ') or (Copy(Upper, 1, 9) = '{$INCLUDE ') then
      FTokenId := ptIncludeDirect
    else if (Copy(Upper, 1, 4) = '{$R ') or (Copy(Upper, 1, 11) = '{$RESOURCE ') then
      FTokenId := ptResourceDirect
    else
      FTokenId := ptCompDirect;
    Exit;
  end;

  if IsIdentStart(C) then
  begin
    while (FPos <= Len) and IsIdentChar(FSource[FPos]) do
      Inc(FPos);
    FToken := Copy(FSource, Start, FPos - Start);
    Upper := UpperCase(FToken);
    if Upper = 'UNIT' then
      FTokenId := ptUnit
    else if Upper = 'LIBRARY' then
      FTokenId := ptLibrary
    else if Upper = 'PROGRAM' then
      FTokenId := ptProgram
    else if Upper = 'USES' then
      FTokenId := ptUses
    else if Upper = 'IN' then
      FTokenId := ptIn
    else if Upper = 'EXPORT' then
      FTokenId := ptExport
    else if Upper = 'EXPORTS' then
      FTokenId := ptExports
    else if Upper = 'EXTERNAL' then
      FTokenId := ptExternal
    else
      FTokenId := ptIdentifier;
    Exit;
  end;

  if C = '''' then
  begin
    // string literal; a doubled quote is an escaped quote
    Inc(FPos);
    while FPos <= Len do
    begin
      if FSource[FPos] = '''' then
      begin
        if (FPos < Len) and (FSource[FPos + 1] = '''') then
          Inc(FPos, 2)
        else
          Break;
      end
      else
        Inc(FPos);
    end;
    Inc(FPos);
    if FPos > Len + 1 then
      FPos := Len + 1;
    FToken := Copy(FSource, Start, FPos - Start);
    FTokenId := ptString;
    Exit;
  end;

  if (C >= '0') and (C <= '9') then
  begin
    while (FPos <= Len) and CharInSet(FSource[FPos], ['0'..'9', '.', '$', 'A'..'F', 'a'..'f', 'x', 'X']) do
      Inc(FPos);
    FToken := Copy(FSource, Start, FPos - Start);
    FTokenId := ptNumber;
    Exit;
  end;

  Inc(FPos);
  FToken := C;
  case C of
    ';': FTokenId := ptSemiColon;
    ',': FTokenId := ptComma;
  else
    FTokenId := ptSymbol;
  end;
end;

procedure TPasLexer.Next;
begin
  SkipBlanks;
  if FPos > Length(FSource) then
  begin
    FToken := '';
    FTokenId := ptNull;
    Exit;
  end;
  CountLinesTo(FPos);
  FLineNumber := FLine;
  ScanToken;
end;

procedure TPasLexer.NextNoJunk;
begin
  repeat
    Next;
  until FTokenId <> ptComment;
end;

end.
