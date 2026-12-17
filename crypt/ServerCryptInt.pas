unit ServerCryptInt;

{$I jedi.inc}
{$I compopt.inc}

interface

function fvcsCryptGetVersion: Integer;
function fvcsCryptCompare(Transmitted, Stored: ShortString): Boolean;
function fvcsSrvDeCrypt(PW: ShortString): ShortString;
function fvcsSrvEnCrypt(PW: ShortString): ShortString;

implementation

const
  {$IFDEF MSWINDOWS}
  ServerCrypt = 'ServerCrypt.dll';
  {$ENDIF MSWINDOWS}
  {$IFDEF UNIX}
  ServerCrypt = 'ServerCrypt.so';
  {$ENDIF UNIX}

{$IFNDEF SRVCRYPTINTERNALDUMMY}
function fvcsCryptGetVersion: Integer; external ServerCrypt name 'fvcs_CryptGetVersion';
function fvcsCryptCompare(Transmitted, Stored: ShortString): Boolean; external ServerCrypt name 'fvcs_CryptCompare';
function fvcsSrvDeCrypt(PW: ShortString): ShortString; external ServerCrypt name 'fvcs_SrvDeCrypt';
function fvcsSrvEnCrypt(PW: ShortString): ShortString; external ServerCrypt name 'fvcs_SrvEnCrypt';
{$ELSE}
function fvcsCryptGetVersion: Integer;
begin
  Result := 101;
end;

function fvcsCryptCompare(Transmitted, Stored: ShortString): Boolean;
begin
  Result := True;
end;

function fvcsSrvDeCrypt(PW: ShortString): ShortString;
begin
  Result := PW;
end;

function fvcsSrvEnCrypt(PW: ShortString): ShortString;
begin
  Result := PW;
end;
{$ENDIF ~SRVCRYPTINTERNALDUMMY}

end.
