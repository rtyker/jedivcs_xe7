library FVCSCrypt;

uses
  FVCSCryptCore in 'FVCSCryptCore.pas';

// Convencao register (padrao do Delphi), igual a da DLL original.
function fvcs_Encrypt1(Value: ShortString): ShortString;
begin
  Result := CryptEncrypt1(Value);
end;

function fvcs_Encrypt2(Value: ShortString; Key: TDateTime): ShortString;
begin
  Result := CryptEncrypt2(Value, Key);
end;

exports
  fvcs_Encrypt1,
  fvcs_Encrypt2;

begin
  Randomize;
end.
