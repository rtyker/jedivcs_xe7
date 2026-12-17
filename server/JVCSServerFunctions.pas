unit JVCSServerFunctions;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{$I COMPOPT.INC}

interface

uses
  Winapi.Windows, System.Classes;

  function GetJvcsServerLogFile : String;
  function GetServerLogFileSizeKByte : Integer;
  procedure SaveServerLogFile(slLogLines : TStrings);
  procedure ShowServerLogFile(const hWindow : HWND);
  procedure MoveServerLog2CommonAppFolder;

implementation

uses
  System.SysUtils, Winapi.ShellAPI, JVCSFunctions, HashUnit, jclSysinfo;

const
  COMMON_APP_SUB_DIR = '\JEDI\jvcs\';
  SERVERLOGFILE = 'server.log';
  DEFAULT_EDITOR = 'notepad.exe';


//------------------------------------------------------------------------------

function GetJvcsServerLogFile : String;
var
  sPrefix : String;
begin
  // As there could be more several service instances, file name need to be
  // adjusted. We use the pathname as hashed prefix.
  sPrefix := IntToStr(Dword(HashLine(GetSelfFileLocation,true,false))) + '_';
  result := jclSysInfo.GetCommonAppdataFolder + COMMON_APP_SUB_DIR + sPrefix + SERVERLOGFILE;
  ForceDirectories(ExtractFileDir(result));
end;

//------------------------------------------------------------------------------
// up to Version 2.44 the server log file was located as server.log under the
// server directory which is not "allowed" any more under VISTA & Windows 7.
// therefore we move/copy it into the right directory (if not already existing there)
//
procedure MoveServerLog2CommonAppFolder;
begin
  if not fileexists(GetJvcsServerLogFile) then
  begin
    CopyFile( PChar(GetSelfFileLocation + SERVERLOGFILE)
            , PChar(GetJvcsServerLogFile)
            , False
            );
    DeleteFile(GetSelfFileLocation + SERVERLOGFILE);
  end;
end;

//------------------------------------------------------------------------------

function GetServerLogFileSizeKByte : Integer;
var
  SearchRec: TSearchRec;
begin
  result := -1;
  try
    if (FindFirst ( GetJvcsServerLogFile
                  , faAnyFile
                  , SearchRec) = 0) then
      result := (SearchRec.Size div 1024);
  finally
    FindClose(SearchRec);
  end;
end;

//------------------------------------------------------------------------------

procedure ShowServerLogFile(const hWindow : HWND);
begin
  if FileExists(GetJvcsServerLogFile) then
     OpenDocument(PChar(DEFAULT_EDITOR)
                ); { *Converti depuis ShellExecute* }
end;

//------------------------------------------------------------------------------
// Exception handling to be handled in calling function

procedure SaveServerLogFile(slLogLines : TStrings);
var
  LogFile: TextFile;
  ii: Integer;
begin
  if Assigned(slLogLines) then
  begin
    AssignFile(LogFile, GetJvcsServerLogFile);
    if FileExists(GetJvcsServerLogFile) then
      Append(LogFile)
    else
      Rewrite(LogFile);
    try
      for ii := 0 to slLogLines.Count - 1 do
        WriteLn(LogFile, slLogLines[ii]);
    finally
      CloseFile(LogFile);
    end;
  end;
end;

end.

