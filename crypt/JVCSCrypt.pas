unit JVCSCrypt;

interface

uses
  System.SysUtils, Winapi.Windows;

function fvcsCliEncrypt1(Value: ShortString): ShortString;
function fvcsCliEncrypt2(Value: ShortString; Key: TDateTime): ShortString;

{$IFNDEF FVCSCRYPT_STATICDLL}

function LoadFVCSCrypt(const FileName: string): Boolean;
procedure UnloadFVCSCrypt;

{$ENDIF}

implementation
uses
  JVCSClientConsts;

{$IFDEF FVCSCRYPT_STATICDLL}

function fvcsCliEncrypt1; external cCryptDLLName name 'fvcs_Encrypt1';
function fvcsCliEncrypt2; external cCryptDLLName name 'fvcs_Encrypt2';

{$ELSE}

var
  _FVCSCrypt: HMODULE = 0;

  _CliEncrypt1: function(Value: ShortString): ShortString = nil;
  _CliEncrypt2: function(Value: ShortString; Key: TDateTime): ShortString = nil;

//----------------------------------------------------------------------------------------------------------------------

function fvcsCliEncrypt1(Value: ShortString): ShortString;

begin
  Result := _CliEncrypt1(Value);
end;

//----------------------------------------------------------------------------------------------------------------------

function fvcsCliEncrypt2(Value: ShortString; Key: TDateTime): ShortString;

begin
  Result := _CliEncrypt2(Value, Key-1/86400);
end;

//----------------------------------------------------------------------------------------------------------------------

function LoadFVCSCrypt(const FileName: string): Boolean;

begin
  if _FVCSCrypt = 0 then
    _FVCSCrypt := LoadLibrary(PChar(FileName));

  Result := _FVCSCrypt <> 0;
  if Result then
  begin
    @_CliEncrypt1 := GetProcAddress(_FVCSCrypt, 'fvcs_Encrypt1');
    @_CliEncrypt2 := GetProcAddress(_FVCSCrypt, 'fvcs_Encrypt2');
  end;
end;

//----------------------------------------------------------------------------------------------------------------------

procedure UnloadFVCSCrypt;

begin
  if _FVCSCrypt <> 0 then
  begin
    FreeLibrary(_FVCSCrypt);
    _FVCSCrypt := 0;
  end;
  @_CliEncrypt1 := nil;
  @_CliEncrypt2 := nil;
end;

//----------------------------------------------------------------------------------------------------------------------

initialization
  _FVCSCrypt := GetModuleHandle(cCryptDLLName);
  if _FVCSCrypt <> 0 then
  begin
    @_CliEncrypt1 := GetProcAddress(_FVCSCrypt, 'fvcs_Encrypt1');
    @_CliEncrypt2 := GetProcAddress(_FVCSCrypt, 'fvcs_Encrypt2');
  end;

finalization
  UnloadFVCSCrypt;

{$ENDIF}

end.
