program CryptTest;

// Compara a DLL nova com a original.
// Uso: CryptTest <original.dll> <nova.dll> <semente> [casos] [cerquilha]
// 'cerquilha' inclui senhas iniciadas por '#', caso ainda nao reproduzido (docs\pendencias.md).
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

var
  Orig1, New1: TEncrypt1;
  Orig2, New2: TEncrypt2;
  Total, Diffs: Integer;
  AllowHash: Boolean;

function Hex(const S: ShortString): string;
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
begin
  Value := RandomValue(Random(21));
  Key := 30000 + Random(30000);
  if Random(7) <> 0 then
    Key := Key + Random;
  Inc(Total);
  if Orig2(Value, Key) <> New2(Value, Key) then
    Report('Encrypt2 K=' + FloatToStr(Key), Value);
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

var
  OrigLib, NewLib: HMODULE;
  I, Cases: Integer;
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
  AllowHash := SameText(ParamStr(5), 'cerquilha');
  for I := 1 to Cases do
  begin
    CheckEncrypt2;
    CheckEncrypt1;
  end;
  Writeln('TOTAL ', Total, ' ', Diffs);
end.
