program CryptTest;

// Compara a DLL nova com a original.
// Uso: CryptTest <original.dll> <nova.dll> <semente> [casos] [cerquilha|faixa] [maxlen]
// 'cerquilha' inclui senhas iniciadas por '#', caso ainda nao reproduzido (docs\pendencias.md).
// 'faixa' mede os bytes aleatorios de preenchimento da Encrypt1 (item 2 de pendencias).
// 'maxlen' limita o comprimento da senha do Encrypt2 (padrao 20; item 4 de pendencias).
// Saida: uma linha 'DIF ...' por divergencia e uma linha 'TOTAL casos divergencias'.

{$APPTYPE CONSOLE}

uses
  Winapi.Windows,
  System.SysUtils;

type
  TEncrypt1 = function(Value: ShortString): ShortString;
  TEncrypt2 = function(Value: ShortString; Key: TDateTime): ShortString;

const
  XorKey: array[0..7] of Byte = ($62, $64, $68, $6A, $3F, $3C, $2E, $7A);

type
  TRangeInfo = record
    Min, Max, Total: Integer;
    Counts: array[0..255] of Integer;
  end;

var
  Orig1, New1: TEncrypt1;
  Orig2, New2: TEncrypt2;
  Total, Diffs, MaxLen: Integer;
  AllowHash: Boolean;

function Hex(const S: ShortString): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(S) do
    Result := Result + IntToHex(Ord(S[I]), 2);
end;

function HexA(const S: AnsiString): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(S) do
    Result := Result + IntToHex(Ord(S[I]), 2);
end;

function RandomValue(Len: Integer): ShortString;
var
  I: Integer;
begin
  Result[0] := AnsiChar(Len);
  for I := 1 to Len do
    Result[I] := AnsiChar(32 + Random(224));
  if (Len > 0) and (Result[1] = '#') and not AllowHash then
    Result[1] := 'x';
end;

// Desfaz o empacotamento e os tres passes.
function Decode(const S: ShortString): AnsiString;
var
  Parts: TArray<string>;
  I, Len, V: Integer;
  Data: TBytes;
begin
  Parts := Copy(string(S), 2, 255).Split(['#']);
  Len := Length(Parts);
  SetLength(Data, Len);
  for I := 0 to Len - 1 do
    Data[I] := StrToInt(Parts[I]) xor XorKey[I mod 8];
  SetLength(Result, Len);
  for I := 0 to Len - 1 do
  begin
    V := Integer(Data[Len - 1 - I]) - 7;
    if V < 0 then
      Inc(V, $FF);
    Result[I + 1] := AnsiChar(V);
  end;
end;

procedure Report(const What: string; const Value: ShortString);
begin
  Inc(Diffs);
  Writeln('DIF ', What, ' len=', Length(Value), ' valor=', Hex(Value));
  Flush(Output);
end;

procedure CheckEncrypt2;
var
  Value: ShortString;
  Key: TDateTime;
  Original, Novo: ShortString;
begin
  Value := RandomValue(Random(MaxLen + 1));
  Key := 30000 + Random(30000);
  if Random(7) <> 0 then
    Key := Key + Random;
  Inc(Total);
  Original := Orig2(Value, Key);
  Novo := New2(Value, Key);
  if Original <> Novo then
  begin
    Report('Encrypt2 K=' + FloatToStr(Key) + ' origlen=' + IntToStr(Length(Original)) +
      ' novolen=' + IntToStr(Length(Novo)), Value);
    try
      Writeln('  PLAIN orig=', HexA(Decode(Original)), ' nova=', HexA(Decode(Novo)));
      Flush(Output);
    except
      on E: Exception do
        Writeln('  PLAIN erro ao decodificar: ', E.ClassName);
    end;
  end;
end;

// Encrypt1 tem preenchimento aleatorio: compara o tamanho e o trecho fixo.
procedure CheckEncrypt1;
var
  Value: ShortString;
  Original, Novo: AnsiString;
  Fixed: Integer;
begin
  Value := RandomValue(Random(56));
  Original := Decode(Orig1(Value));
  Novo := Decode(New1(Value));
  Fixed := Length(Value);
  if Fixed > 50 then
    Fixed := 50;
  if Fixed < 47 then
    Inc(Fixed, 3);
  Inc(Total);
  if (Length(Original) <> Length(Novo)) or (Copy(Original, 1, Fixed) <> Copy(Novo, 1, Fixed)) then
    Report('Encrypt1', Value);
end;

// Item 2 de pendencias: faixa dos bytes aleatorios de Encrypt1.
procedure RangeInit(var Info: TRangeInfo);
begin
  Info.Min := 255;
  Info.Max := 0;
  Info.Total := 0;
  FillChar(Info.Counts, SizeOf(Info.Counts), 0);
end;

procedure RangeStep(var Info: TRangeInfo; Func: TEncrypt1);
var
  Plain: AnsiString;
  I, B: Integer;
begin
  Plain := Decode(Func('')); // senha vazia: 3 bytes fixos '~#~' + 47 aleatorios
  for I := 4 to Length(Plain) do
  begin
    B := Ord(Plain[I]);
    if B < Info.Min then
      Info.Min := B;
    if B > Info.Max then
      Info.Max := B;
    Inc(Info.Counts[B]);
    Inc(Info.Total);
  end;
end;

procedure RangePrint(const Name: string; const Info: TRangeInfo);
var
  V: Integer;
begin
  Writeln('FAIXA ', Name, ' min=', Info.Min, '(', Info.Counts[Info.Min], ')',
    ' max=', Info.Max, '(', Info.Counts[Info.Max], ')',
    ' max-1=', Info.Counts[Info.Max - 1], ' min+1=', Info.Counts[Info.Min + 1],
    ' n=', Info.Total);
  Write('HIST ', Name);
  for V := Info.Min to Info.Max do
    if Info.Counts[V] > 0 then
      Write(' ', V, ':', Info.Counts[V]);
  Writeln;
  Flush(Output);
end;

// Mede o truncamento da entrada do Encrypt2: Value de N caracteres e chave fixa.
procedure RunCase;
var
  Value: ShortString;
  Key: TDateTime;
  N, I: Integer;
  Original, Novo: ShortString;
begin
  N := StrToIntDef(ParamStr(6), 20);
  Value := '';
  for I := 1 to N do
    Value := Value + 'A';
  Key := StrToFloatDef(ParamStr(7), 43896.3760712848);
  Original := Orig2(Value, Key);
  Novo := New2(Value, Key);
  Writeln('caso N=', N, ' chave=', FloatToStr(Key),
    ' origlen=', Length(Original), ' novolen=', Length(Novo));
  try
    Writeln('  PLAIN orig=', HexA(Decode(Original)), ' nova=', HexA(Decode(Novo)));
  except
    on E: Exception do
      Writeln('  PLAIN erro ao decodificar: ', E.ClassName);
  end;
  Flush(Output);
end;

var
  OrigLib, NewLib: HMODULE;
  I, Cases: Integer;
  Mode: string;
  OrigInfo, NewInfo: TRangeInfo;
begin
  OrigLib := LoadLibrary(PChar(ParamStr(1)));
  NewLib := LoadLibrary(PChar(ParamStr(2)));
  if (OrigLib = 0) or (NewLib = 0) then
  begin
    Writeln('nao foi possivel carregar as DLLs');
    Halt(1);
  end;
  @Orig1 := GetProcAddress(OrigLib, 'fvcs_Encrypt1');
  @Orig2 := GetProcAddress(OrigLib, 'fvcs_Encrypt2');
  @New1 := GetProcAddress(NewLib, 'fvcs_Encrypt1');
  @New2 := GetProcAddress(NewLib, 'fvcs_Encrypt2');
  RandSeed := StrToIntDef(ParamStr(3), 1);
  Cases := StrToIntDef(ParamStr(4), 50);
  Mode := ParamStr(5);
  AllowHash := SameText(Mode, 'cerquilha');
  MaxLen := StrToIntDef(ParamStr(6), 20);
  if MaxLen > 255 then
    MaxLen := 255;
  if SameText(Mode, 'caso') then
    RunCase
  else if SameText(Mode, 'faixa') then
  begin
    RangeInit(OrigInfo);
    RangeInit(NewInfo);
    for I := 1 to Cases do
    begin
      RangeStep(OrigInfo, Orig1);
      RangeStep(NewInfo, New1);
    end;
    RangePrint('orig', OrigInfo);
    RangePrint('nova', NewInfo);
  end
  else
  begin
    for I := 1 to Cases do
    begin
      CheckEncrypt2;
      CheckEncrypt1;
    end;
    Writeln('TOTAL ', Total, ' ', Diffs);
  end;
end.
