unit Posix.Unistd;

{ Stub for Posix.Unistd unit (POSIX compatibility) - provides POSIX standard functions for Delphi }

interface

uses
  Winapi.Windows, System.SysUtils, Posix.Base;

function access(const Path: AnsiString; Mode: Integer): Integer; cdecl;
function chdir(const Path: AnsiString): Integer; cdecl;
function close(Fd: Integer): Integer; cdecl;
function dup(Fd: Integer): Integer; cdecl;
function dup2(OldFd, NewFd: Integer): Integer; cdecl;
function execv(const Path: AnsiString; const Argv: array of AnsiString): Integer; cdecl;
function execve(const Path: AnsiString; const Argv, Envp: array of AnsiString): Integer; cdecl;
function _exit(Status: Integer): Integer; cdecl;
function fork: pid_t; cdecl;
function ftruncate(Fd: Integer; Length: off_t): Integer; cdecl;
function getcwd(Buf: PAnsiChar; Size: size_t): PAnsiChar; cdecl;
function getegid: gid_t; cdecl;
function geteuid: uid_t; cdecl;
function getgid: gid_t; cdecl;
function getpid: pid_t; cdecl;
function getppid: pid_t; cdecl;
function getuid: uid_t; cdecl;
function isatty(Fd: Integer): Integer; cdecl;
function link(const OldPath, NewPath: AnsiString): Integer; cdecl;
function lseek(Fd: Integer; Offset: off_t; Whence: Integer): off_t; cdecl;
function mkdir(const Path: AnsiString; Mode: mode_t): Integer; cdecl;
function mkfifo(const Path: AnsiString; Mode: mode_t): Integer; cdecl;
function open(const Path: AnsiString; Flags: Integer; Mode: mode_t = 0): Integer; cdecl;
function pipe(var PipeFds: array of Integer): Integer; cdecl;
function read(Fd: Integer; Buf: Pointer; Count: size_t): ssize_t; cdecl;
function rmdir(const Path: AnsiString): Integer; cdecl;
function sleep(Seconds: Cardinal): Cardinal; cdecl;
function tcgetpgrp(Fd: Integer): pid_t; cdecl;
function tcsetpgrp(Fd: Integer; Pgrpid: pid_t): Integer; cdecl;
function truncate(const Path: AnsiString; Length: off_t): Integer; cdecl;
function unlink(const Path: AnsiString): Integer; cdecl;
function write(Fd: Integer; const Buf: Pointer; Count: size_t): ssize_t; cdecl;

implementation

function access(const Path: AnsiString; Mode: Integer): Integer; cdecl;
var
  WidePath: WideString;
  Attrs: DWORD;
begin
  WidePath := WideString(Path);
  Attrs := GetFileAttributesW(PWideChar(WidePath));
  if Attrs = INVALID_FILE_ATTRIBUTES then
  begin
    Result := -1;
    Exit;
  end;
  Result := 0;
end;

function chdir(const Path: AnsiString): Integer; cdecl;
var
  WidePath: WideString;
begin
  WidePath := WideString(Path);
  if SetCurrentDirectoryW(PWideChar(WidePath)) then
    Result := 0
  else
    Result := -1;
end;

function close(Fd: Integer): Integer; cdecl;
begin
  if CloseHandle(THandle(Fd)) then
    Result := 0
  else
    Result := -1;
end;

function dup(Fd: Integer): Integer; cdecl;
var
  NewHandle: THandle;
begin
  if DuplicateHandle(GetCurrentProcess, THandle(Fd), GetCurrentProcess, @NewHandle, 0, False, DUPLICATE_SAME_ACCESS) then
    Result := Integer(NewHandle)
  else
    Result := -1;
end;

function dup2(OldFd, NewFd: Integer): Integer; cdecl;
var
  NewHandle: THandle;
begin
  if DuplicateHandle(GetCurrentProcess, THandle(OldFd), GetCurrentProcess, @NewHandle, 0, False, DUPLICATE_SAME_ACCESS) then
  begin
    if NewHandle <> THandle(NewFd) then
    begin
      CloseHandle(THandle(NewFd));
      // Note: Can't easily force specific handle value on Windows
    end;
    Result := Integer(NewHandle);
  end
  else
    Result := -1;
end;

function execv(const Path: AnsiString; const Argv: array of AnsiString): Integer; cdecl;
begin
  // Not implemented on Windows
  Result := -1;
end;

function execve(const Path: AnsiString; const Argv, Envp: array of AnsiString): Integer; cdecl;
begin
  // Not implemented on Windows
  Result := -1;
end;

function _exit(Status: Integer): Integer; cdecl;
begin
  Halt(Status);
  Result := Status;
end;

function fork: pid_t; cdecl;
begin
  // Not implemented on Windows
  Result := -1;
end;

function ftruncate(Fd: Integer; Length: off_t): Integer; cdecl;
var
  Handle: THandle;
  CurrentPos: Int64;
  NewPos: Int64;
begin
  Handle := THandle(Fd);
  CurrentPos := 0;
  SetFilePointerEx(Handle, 0, @CurrentPos, FILE_CURRENT);
  
  NewPos := Length;
  if SetFilePointerEx(Handle, NewPos, nil, FILE_BEGIN) and SetEndOfFile(Handle) then
  begin
    SetFilePointerEx(Handle, CurrentPos, nil, FILE_BEGIN);
    Result := 0;
  end
  else
    Result := -1;
end;

function getcwd(Buf: PAnsiChar; Size: size_t): PAnsiChar; cdecl;
var
  WideBuffer: array[0..MAX_PATH-1] of WideChar;
  Len: Integer;
  AnsiStr: AnsiString;
begin
  Len := GetCurrentDirectoryW(MAX_PATH, WideBuffer);
  if Len = 0 then
  begin
    Result := nil;
    Exit;
  end;
  AnsiStr := AnsiString(WideString(WideBuffer));
  if Length(AnsiStr) >= Size then
    AnsiStr := Copy(AnsiStr, 1, Size - 1);
  Move(AnsiStr[1], Buf^, Length(AnsiStr));
  Buf[Length(AnsiStr)] := #0;
  Result := Buf;
end;

function getegid: gid_t; cdecl;
begin
  Result := 0;
end;

function geteuid: uid_t; cdecl;
begin
  Result := 0;
end;

function getgid: gid_t; cdecl;
begin
  Result := 0;
end;

function getpid: pid_t; cdecl;
begin
  Result := GetCurrentProcessId;
end;

function getppid: pid_t; cdecl;
begin
  Result := 0;
end;

function getuid: uid_t; cdecl;
begin
  Result := 0;
end;

function isatty(Fd: Integer): Integer; cdecl;
var
  Handle: THandle;
  Mode: DWORD;
begin
  Handle := THandle(Fd);
  Mode := GetFileType(Handle);
  // FILE_TYPE_CHAR = 0x0002 (character device, like console)
  if Mode = FILE_TYPE_CHAR then
    Result := 1
  else
    Result := 0;
end;

function link(const OldPath, NewPath: AnsiString): Integer; cdecl;
var
  WideOldPath, WideNewPath: WideString;
begin
  WideOldPath := WideString(OldPath);
  WideNewPath := WideString(NewPath);
  if CreateHardLinkW(PWideChar(WideNewPath), PWideChar(WideOldPath), nil) then
    Result := 0
  else
    Result := -1;
end;

function lseek(Fd: Integer; Offset: off_t; Whence: Integer): off_t; cdecl;
var
  Handle: THandle;
  MoveMethod: DWORD;
  NewPos: Int64;
begin
  Handle := THandle(Fd);
  case Whence of
    SEEK_SET: MoveMethod := FILE_BEGIN;
    SEEK_CUR: MoveMethod := FILE_CURRENT;
    SEEK_END: MoveMethod := FILE_END;
  else
    MoveMethod := FILE_BEGIN;
  end;
  
  NewPos := Offset;
  if SetFilePointerEx(Handle, NewPos, @NewPos, MoveMethod) then
    Result := NewPos
  else
    Result := -1;
end;

function mkdir(const Path: AnsiString; Mode: mode_t): Integer; cdecl;
var
  WidePath: WideString;
begin
  WidePath := WideString(Path);
  if CreateDirectoryW(PWideChar(WidePath), nil) then
    Result := 0
  else
    Result := -1;
end;

function mkfifo(const Path: AnsiString; Mode: mode_t): Integer; cdecl;
begin
  // Named pipes not easily supported this way on Windows
  Result := -1;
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

function pipe(var PipeFds: array of Integer): Integer; cdecl;
var
  ReadHandle, WriteHandle: THandle;
  SecurityAttrs: TSecurityAttributes;
begin
  SecurityAttrs.nLength := SizeOf(TSecurityAttributes);
  SecurityAttrs.lpSecurityDescriptor := nil;
  SecurityAttrs.bInheritHandle := True;
  
  if CreatePipe(ReadHandle, WriteHandle, @SecurityAttrs, 0) then
  begin
    if Length(PipeFds) >= 2 then
    begin
      PipeFds[0] := Integer(ReadHandle);
      PipeFds[1] := Integer(WriteHandle);
    end;
    Result := 0;
  end
  else
    Result := -1;
end;

function read(Fd: Integer; Buf: Pointer; Count: size_t): ssize_t; cdecl;
var
  BytesRead: DWORD;
  Handle: THandle;
begin
  Handle := THandle(Fd);
  if ReadFile(Handle, Buf^, Count, BytesRead, nil) then
    Result := ssize_t(BytesRead)
  else
    Result := -1;
end;

function rmdir(const Path: AnsiString): Integer; cdecl;
var
  WidePath: WideString;
begin
  WidePath := WideString(Path);
  if RemoveDirectoryW(PWideChar(WidePath)) then
    Result := 0
  else
    Result := -1;
end;

function sleep(Seconds: Cardinal): Cardinal; cdecl;
begin
  Sleep(Seconds * 1000);
  Result := 0;
end;

function tcgetpgrp(Fd: Integer): pid_t; cdecl;
begin
  Result := 0;
end;

function tcsetpgrp(Fd: Integer; Pgrpid: pid_t): Integer; cdecl;
begin
  Result := 0;
end;

function truncate(const Path: AnsiString; Length: off_t): Integer; cdecl;
var
  WidePath: WideString;
  Handle: THandle;
begin
  WidePath := WideString(Path);
  Handle := CreateFileW(PWideChar(WidePath), GENERIC_WRITE, FILE_SHARE_READ, nil, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0);
  if Handle = INVALID_HANDLE_VALUE then
  begin
    Result := -1;
    Exit;
  end;
  
  if SetFilePointerEx(Handle, Length, nil, FILE_BEGIN) and SetEndOfFile(Handle) then
    Result := 0
  else
    Result := -1;
  
  CloseHandle(Handle);
end;

function unlink(const Path: AnsiString): Integer; cdecl;
var
  WidePath: WideString;
begin
  WidePath := WideString(Path);
  if DeleteFileW(PWideChar(WidePath)) then
    Result := 0
  else
    Result := -1;
end;

function write(Fd: Integer; const Buf: Pointer; Count: size_t): ssize_t; cdecl;
var
  BytesWritten: DWORD;
  Handle: THandle;
begin
  Handle := THandle(Fd);
  if WriteFile(Handle, Buf^, Count, BytesWritten, nil) then
    Result := ssize_t(BytesWritten)
  else
    Result := -1;
end;

end.