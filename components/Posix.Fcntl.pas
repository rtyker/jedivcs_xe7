unit Posix.Fcntl;

{ Stub for Posix.Fcntl unit (POSIX compatibility) - provides file control functions for Delphi }

interface

uses
  Winapi.Windows, System.SysUtils, Posix.Base;

function fcntl(Fd: Integer; Cmd: Integer; Arg: Integer = 0): Integer; cdecl;
function open(const Path: AnsiString; Flags: Integer; Mode: mode_t = 0): Integer; cdecl;
function creat(const Path: AnsiString; Mode: mode_t): Integer; cdecl;

const
  // Fcntl commands
  F_DUPFD   = 0;
  F_GETFD   = 1;
  F_SETFD   = 2;
  F_GETFL   = 3;
  F_SETFL   = 4;
  F_GETLK   = 5;
  F_SETLK   = 6;
  F_SETLKW  = 7;
  F_GETOWN  = 8;
  F_SETOWN  = 9;

  // File descriptor flags
  FD_CLOEXEC = 1;

  // File status flags (same as open flags)
  O_RDONLY     = $0000;
  O_WRONLY     = $0001;
  O_RDWR       = $0002;
  O_CREAT      = $0040;
  O_EXCL       = $0080;
  O_TRUNC      = $0200;
  O_APPEND     = $0400;
  O_NONBLOCK   = $0800;
  O_SYNC       = $1000;
  O_BINARY     = $8000;

  // Lock types
  F_RDLCK = 0;
  F_WRLCK = 1;
  F_UNLCK = 2;

type
  PFlock = ^TFlock;
  TFlock = record
    l_type: Int16;
    l_whence: Int16;
    l_start: off_t;
    l_len: off_t;
    l_pid: pid_t;
  end;

implementation

function fcntl(Fd: Integer; Cmd: Integer; Arg: Integer = 0): Integer; cdecl;
var
  Handle: THandle;
  Flags: DWORD;
  NewHandle: THandle;
begin
  Handle := THandle(Fd);
  case Cmd of
    F_GETFD:
      Result := 0; // No close-on-exec on Windows
    F_SETFD:
      Result := 0; // Ignore
    F_GETFL:
      begin
        // Can't easily get file flags on Windows
        Result := 0;
      end;
    F_SETFL:
      Result := 0; // Ignore
    F_GETLK, F_SETLK, F_SETLKW:
      Result := 0; // Locking not implemented
    F_GETOWN:
      Result := GetCurrentProcessId;
    F_SETOWN:
      Result := 0; // Ignore
    F_DUPFD:
      begin
        if DuplicateHandle(GetCurrentProcess, Handle, GetCurrentProcess, @NewHandle, 0, False, DUPLICATE_SAME_ACCESS) then
          Result := Integer(NewHandle)
        else
          Result := -1;
      end;
  else
    Result := -1;
  end;
end;

function open(const Path: AnsiString; Flags: Integer; Mode: mode_t = 0): Integer; cdecl;
var
  WidePath: WideString;
  Access: DWORD;
  ShareMode: DWORD;
  CreateDisposition: DWORD;
  Handle: THandle;
begin
  WidePath := WideString(Path);
  
  Access := GENERIC_READ;
  if (Flags and O_WRONLY) <> 0 then
    Access := GENERIC_WRITE;
  if (Flags and O_RDWR) <> 0 then
    Access := GENERIC_READ or GENERIC_WRITE;
  
  ShareMode := FILE_SHARE_READ or FILE_SHARE_WRITE;
  
  CreateDisposition := OPEN_EXISTING;
  if (Flags and O_CREAT) <> 0 then
    CreateDisposition := OPEN_ALWAYS;
  if (Flags and O_TRUNC) <> 0 then
    CreateDisposition := CREATE_ALWAYS;
  
  Handle := CreateFileW(PWideChar(WidePath), Access, ShareMode, nil, CreateDisposition, FILE_ATTRIBUTE_NORMAL, 0);
  if Handle = INVALID_HANDLE_VALUE then
    Result := -1
  else
    Result := Integer(Handle);
end;

function creat(const Path: AnsiString; Mode: mode_t): Integer; cdecl;
begin
  Result := open(Path, O_CREAT or O_TRUNC or O_WRONLY, Mode);
end;

end.