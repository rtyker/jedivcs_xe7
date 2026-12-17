unit Posix.Utime;

{ Stub for Posix.Utime unit (POSIX compatibility) - provides utime/utimes for Delphi }

interface

uses
  Winapi.Windows, System.SysUtils;

type
  PTimeval = ^TTimeval;
  TTimeval = record
    tv_sec: Int64;
    tv_usec: Int64;
  end;

  PUtimbuf = ^TUtimbuf;
  TUtimbuf = record
    actime: Int64;  // Access time
    modtime: Int64; // Modification time
  end;

function utime(const Path: AnsiString; const Times: PUtimbuf): Integer; cdecl;
function utimes(const Path: AnsiString; const Times: PTimeval): Integer; cdecl;

implementation

function DateTimeToFileTime(const DateTime: TDateTime; var FileTime: TFileTime): Boolean;
var
  SystemTime: TSystemTime;
  LocalFileTime: TFileTime;
begin
  DateTimeToSystemTime(DateTime, SystemTime);
  Result := SystemTimeToFileTime(SystemTime, LocalFileTime) and
            LocalFileTimeToFileTime(LocalFileTime, FileTime);
end;

function UnixTimeToDateTime(UnixTime: Int64): TDateTime;
begin
  Result := UnixTime / 86400 + 25569; // Unix epoch to Delphi epoch
end;

function utime(const Path: AnsiString; const Times: PUtimbuf): Integer; cdecl;
var
  WidePath: WideString;
  Handle: THandle;
  LastAccessTime, LastWriteTime: TFileTime;
  FileTime: TFileTime;
begin
  WidePath := WideString(Path);
  Handle := CreateFileW(PWideChar(WidePath), GENERIC_WRITE, FILE_SHARE_READ or FILE_SHARE_WRITE, 
    nil, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0);
  if Handle = INVALID_HANDLE_VALUE then
  begin
    Result := -1;
    Exit;
  end;
  
  if Times <> nil then
  begin
    // Convert Unix time to FILETIME
    DateTimeToFileTime(UnixTimeToDateTime(Times^.actime), LastAccessTime);
    DateTimeToFileTime(UnixTimeToDateTime(Times^.modtime), LastWriteTime);
  end
  else
  begin
    // Use current time
    GetSystemTimeAsFileTime(FileTime);
    LastAccessTime := FileTime;
    LastWriteTime := FileTime;
  end;
  
  if SetFileTime(Handle, nil, @LastAccessTime, @LastWriteTime) then
    Result := 0
  else
    Result := -1;
  
  CloseHandle(Handle);
end;

function utimes(const Path: AnsiString; const Times: PTimeval): Integer; cdecl;
var
  UTimeBuf: TUtimbuf;
begin
  if Times <> nil then
  begin
    UTimeBuf.actime := Times^.tv_sec;
    UTimeBuf.modtime := PTimeval(NativeUInt(Times) + SizeOf(TTimeval))^.tv_sec;
  end
  else
  begin
    UTimeBuf.actime := 0;
    UTimeBuf.modtime := 0;
  end;
  Result := utime(Path, @UTimeBuf);
end;

end.