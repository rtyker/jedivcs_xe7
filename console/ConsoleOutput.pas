unit ConsoleOutput;

{ Unicode console output for Delphi XE7 - writes to temp file under Wine
  for wrapper script to read and display with correct encoding.
  NOTE: Root encoding issue is in Oracle client -> Delphi string conversion,
  not in console output. Database stores correct CP1252 (e.g., Criação = 43726961E7E36F).
  Temp file captures output but accents already corrupted upstream. }

interface

uses System.SysUtils;

procedure InitConsoleOutput;
procedure ConsoleWrite(const S: string);
procedure ConsoleWriteLine(const S: string);
function IsRunningUnderWine: Boolean;

implementation

uses Winapi.Windows;

var
  FIsWine: Boolean = False;
  FWineTempHandle: THandle = 0;

function IsRunningUnderWine: Boolean;
begin
  Result := FIsWine;
end;

procedure InitConsoleOutput;
var
  WinePrefix: string;
  BOM: array[0..2] of Byte;
  Written: DWORD;
  TempFileName: string;
begin
  WinePrefix := GetEnvironmentVariable('WINEPREFIX');
  FIsWine := (WinePrefix <> '');

  if FIsWine then
  begin
    TempFileName := GetEnvironmentVariable('TEMP') + '\jvcs_wine_output_' + IntToStr(GetCurrentProcessId) + '.tmp';
    FWineTempHandle := CreateFile(PChar(TempFileName),
                                  GENERIC_WRITE, FILE_SHARE_READ, nil,
                                  CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, 0);
    if FWineTempHandle <> INVALID_HANDLE_VALUE then
    begin
      BOM[0] := $EF; BOM[1] := $BB; BOM[2] := $BF;
      WriteFile(FWineTempHandle, BOM, 3, Written, nil);
    end;
  end;
end;

procedure ConsoleWrite(const S: string);
var
  Utf8Str: AnsiString;
  Written: DWORD;
begin
  if FIsWine and (FWineTempHandle <> INVALID_HANDLE_VALUE) then
  begin
    Utf8Str := UTF8Encode(S);
    WriteFile(FWineTempHandle, PAnsiChar(Utf8Str)^, Length(Utf8Str), Written, nil);
  end
  else
    Write(S);
end;

procedure ConsoleWriteLine(const S: string);
begin
  ConsoleWrite(S + sLineBreak);
end;

initialization

finalization
  if FWineTempHandle <> INVALID_HANDLE_VALUE then
    CloseHandle(FWineTempHandle);

end.