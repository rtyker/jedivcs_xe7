unit JVCSFunctions;

{$I COMPOPT.INC}

interface

uses
  Windows, System.SysUtils;

// Moved from VCSProcBase
function GetSelfFileName: string;
function GetSelfFileLocation: string;

implementation

function GetSelfFileName: string;
var
  ModName: array [0..MAX_PATH] of Char;
begin
  SetString(Result, ModName,
    Windows.GetModuleFileName(HInstance, ModName, Length(ModName)));
end;

//------------------------------------------------------------------------------

function GetSelfFileLocation: string;
begin
  Result := ExtractFilePath(GetSelfFileName);
end;

end.
