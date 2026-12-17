unit FVCSCryptCore;

// Reproducao da FVCSCrypt.dll original. Especificacao: ..\docs\algoritmo.md
// O que ainda nao esta confirmado: ..\docs\pendencias.md

interface

function CryptEncrypt1(const Value: ShortString): ShortString;
function CryptEncrypt2(const Value: ShortString; Key: TDateTime): ShortString;

implementation

uses
  System.SysUtils;

const
  XorKey: array[0..7] of Byte = ($62, $64, $68, $6A, $3F, $3C, $2E, $7A); // 'bdhj?<.z'
  MaxValueLength = 50;
  MarkerLimit = 47;

// Os tres passes (Caesar +7, inversao, XOR) e o empacotamento '#NN'.
function Scramble(const Plain: AnsiString): ShortString;
var
  I, Len, V: Integer;
  Shifted: TBytes;
  Packed_: AnsiString;
begin
  Len := Length(Plain);
  SetLength(Shifted, Len);
  for I := 1 to Len do
  begin
    V := Ord(Plain[I]) + 7;
    if V > $FF then
      Dec(V, $FF); // $FF e nao $100: defeito do original que faz parte do formato
    Shifted[I - 1] := Byte(V);
  end;
  Packed_ := '';
  for I := 0 to Len - 1 do
    Packed_ := Packed_ + AnsiString('#' + IntToStr(Shifted[Len - 1 - I] xor XorKey[I mod 8]));
  Result := ShortString(Packed_);
end;

function CryptEncrypt1(const Value: ShortString): ShortString;
var
  Plain: AnsiString;
begin
  Plain := Copy(AnsiString(Value), 1, MaxValueLength);
  if Length(Plain) < MarkerLimit then
    Plain := Plain + '~#~';
  while Length(Plain) < MaxValueLength do
    Plain := Plain + AnsiChar(55 + Random(71)); // faixa da original medida: 55..125
  Result := Scramble(Plain);
end;

function CryptEncrypt2(const Value: ShortString; Key: TDateTime): ShortString;
var
  Plain: AnsiString;
begin
  Plain := AnsiString(Value) + '~*~' + AnsiString(FloatToStr(Key));
  // A original: se passar de 64 caracteres, corta em 63 (medido: 64 e mantido,
  // 65 ou mais vira 63). Defeito do original que faz parte do formato.
  if Length(Plain) > 64 then
    Plain := Copy(Plain, 1, 63);
  Result := Scramble(Plain);
end;

end.
