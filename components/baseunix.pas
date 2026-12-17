unit baseunix;

{ Stub for baseunix unit (Free Pascal/Kylix compatibility) - provides minimal Unix-like functions for Delphi }

interface

uses
  Winapi.Windows, System.SysUtils, System.Types;

const
  S_IFMT   = $F000;
  S_IFSOCK = $C000;
  S_IFLNK  = $A000;
  S_IFREG  = $8000;
  S_IFBLK  = $6000;
  S_IFDIR  = $4000;
  S_IFCHR  = $2000;
  S_IFIFO  = $1000;
  S_ISUID  = $0800;
  S_ISGID  = $0400;
  S_ISVTX  = $0200;
  S_IRUSR  = $0100;
  S_IWUSR  = $0080;
  S_IXUSR  = $0040;
  S_IRGRP  = $0020;
  S_IWGRP  = $0010;
  S_IXGRP  = $0008;
  S_IROTH  = $0004;
  S_IWOTH  = $0002;
  S_IXOTH  = $0001;

type
  TStat = record
    st_dev: Cardinal;
    st_ino: Cardinal;
    st_mode: Cardinal;
    st_nlink: Cardinal;
    st_uid: Cardinal;
    st_gid: Cardinal;
    st_rdev: Cardinal;
    st_size: Int64;
    st_atime: TDateTime;
    st_mtime: TDateTime;
    st_ctime: TDateTime;
  end;

function fpstat(const Path: AnsiString; var Buf: TStat): Integer; cdecl;
function fpfstat(Handle: Integer; var Buf: TStat): Integer; cdecl;
function fplstat(const Path: AnsiString; var Buf: TStat): Integer; cdecl;
function fpaccess(const Path: AnsiString; Mode: Integer): Integer; cdecl;
function fpgetcwd(Buffer: PAnsiChar; Size: Integer): PAnsiChar; cdecl;
function fpchdir(const Path: AnsiString): Integer; cdecl;
function fpmkdir(const Path: AnsiString; Mode: Cardinal): Integer; cdecl;
function fprmdir(const Path: AnsiString): Integer; cdecl;
function fpopen(const Path: AnsiString; Flags: Integer; Mode: Cardinal = 0): Integer; cdecl;
function fpclose(Handle: Integer): Integer; cdecl;
function fpread(Handle: Integer; Buffer: Pointer; Count: Cardinal): Integer; cdecl;
function fpwrite(Handle: Integer; const Buffer: Pointer; Count: Cardinal): Integer; cdecl;
function fplseek(Handle: Integer; Offset: Int64; Whence: Integer): Int64; cdecl;
function fpunlink(const Path: AnsiString): Integer; cdecl;
function fprename(const OldPath, NewPath: AnsiString): Integer; cdecl;
function fpgetpid: Integer; cdecl;
function fpgetuid: Integer; cdecl;
function fpgetgid: Integer; cdecl;
function fpsleep(Seconds: Cardinal): Cardinal; cdecl;
function fpusleep(Microseconds: Cardinal): Integer; cdecl;

implementation

function fpstat(const Path: AnsiString; var Buf: TStat): Integer; cdecl;
var
  FindData: Winapi.Windows.TWin32FindDataW;
  Handle: Winapi.Windows.THandle;
  WidePath: WideString;
begin
  WidePath := WideString(Path);
  Handle := Winapi.Windows.FindFirstFileW(PWideChar(WidePath), FindData);
  if Handle = Winapi.Windows.INVALID_HANDLE_VALUE then
  begin
    Result := -1;
    Exit;
  end;
  Winapi.Windows.FindClose(Handle);
  
  FillChar(Buf, SizeOf(Buf), 0);
  Buf.st_mode := S_IFREG or S_IRUSR or S_IWUSR or S_IRGRP or S_IROTH;
  if (FindData.dwFileAttributes and Winapi.Windows.FILE_ATTRIBUTE_DIRECTORY) <> 0 then
    Buf.st_mode := S_IFDIR or S_IRUSR or S_IWUSR or S_IXUSR or S_IRGRP or S_IXGRP or S_IROTH or S_IXOTH;
  if (FindData.dwFileAttributes and Winapi.Windows.FILE_ATTRIBUTE_READONLY) <> 0 then
    Buf.st_mode := Buf.st_mode and not (S_IWUSR or S_IWGRP or S_IWOTH);
  Buf.st_size := Int64(FindData.nFileSizeHigh) shl 32 + FindData.nFileSizeLow;
  Result := 0;
end;

function fpfstat(Handle: Integer; var Buf: TStat): Integer; cdecl;
var
  FileInfo: BY_HANDLE_FILE_INFORMATION;
begin
  if not GetFileInformationByHandle(THandle(Handle), FileInfo) then
  begin
    Result := -1;
    Exit;
  end;
  
  FillChar(Buf, SizeOf(Buf), 0);
  Buf.st_mode := S_IFREG or S_IRUSR or S_IWUSR or S_IRGRP or S_IROTH;
  Buf.st_size := Int64(FileInfo.nFileSizeHigh) shl 32 + FileInfo.nFileSizeLow;
  Result := 0;
end;

function fplstat(const Path: AnsiString; var Buf: TStat): Integer; cdecl;
begin
  Result := fpstat(Path, Buf);
end;

function fpaccess(const Path: AnsiString; Mode: Integer): Integer; cdecl;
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

function fpgetcwd(Buffer: PAnsiChar; Size: Integer): PAnsiChar; cdecl;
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
  Move(AnsiStr[1], Buffer^, Length(AnsiStr));
  Buffer[Length(AnsiStr)] := #0;
  Result := Buffer;
end;

function fpchdir(const Path: AnsiString): Integer; cdecl;
var
  WidePath: WideString;
begin
  WidePath := WideString(Path);
  if SetCurrentDirectoryW(PWideChar(WidePath)) then
    Result := 0
  else
    Result := -1;
end;

function fpmkdir(const Path: AnsiString; Mode: Cardinal): Integer; cdecl;
var
  WidePath: WideString;
begin
  WidePath := WideString(Path);
  if CreateDirectoryW(PWideChar(WidePath), nil) then
    Result := 0
  else
    Result := -1;
end;

function fprmdir(const Path: AnsiString): Integer; cdecl;
var
  WidePath: WideString;
begin
  WidePath := WideString(Path);
  if RemoveDirectoryW(PWideChar(WidePath)) then
    Result := 0
  else
    Result := -1;
end;

function fpopen(const Path: AnsiString; Flags: Integer; Mode: Cardinal = 0): Integer; cdecl;
var
  WidePath: WideString;
  Access: DWORD;
  ShareMode: DWORD;
  CreateDisposition: DWORD;
  Handle: THandle;
begin
  WidePath := WideString(Path);
  
  Access := GENERIC_READ;
  if (Flags and 1) <> 0 then // O_WRONLY
    Access := GENERIC_WRITE;
  if (Flags and 2) <> 0 then // O_RDWR
    Access := GENERIC_READ or GENERIC_WRITE;
  
  ShareMode := FILE_SHARE_READ or FILE_SHARE_WRITE;
  
  CreateDisposition := OPEN_EXISTING;
  if (Flags and $40) <> 0 then // O_CREAT
    CreateDisposition := OPEN_ALWAYS;
  if (Flags and $200) <> 0 then // O_TRUNC
    CreateDisposition := CREATE_ALWAYS;
  
  Handle := CreateFileW(PWideChar(WidePath), Access, ShareMode, nil, CreateDisposition, FILE_ATTRIBUTE_NORMAL, 0);
  if Handle = INVALID_HANDLE_VALUE then
    Result := -1
  else
    Result := Integer(Handle);
end;

function fpclose(Handle: Integer): Integer; cdecl;
begin
  if CloseHandle(THandle(Handle)) then
    Result := 0
  else
    Result := -1;
end;

function fpread(Handle: Integer; Buffer: Pointer; Count: Cardinal): Integer; cdecl;
var
  BytesRead: DWORD;
begin
  if ReadFile(THandle(Handle), Buffer^, Count, BytesRead, nil) then
    Result := Integer(BytesRead)
  else
    Result := -1;
end;

function fpwrite(Handle: Integer; const Buffer: Pointer; Count: Cardinal): Integer; cdecl;
var
  BytesWritten: DWORD;
begin
  if WriteFile(THandle(Handle), Buffer^, Count, BytesWritten, nil) then
    Result := Integer(BytesWritten)
  else
    Result := -1;
end;

function fplseek(Handle: Integer; Offset: Int64; Whence: Integer): Int64; cdecl;
var
  MoveMethod: DWORD;
  NewOffset: Int64;
begin
  case Whence of
    0: MoveMethod := FILE_BEGIN;      // SEEK_SET
    1: MoveMethod := FILE_CURRENT;    // SEEK_CUR
    2: MoveMethod := FILE_END;        // SEEK_END
  else
    MoveMethod := FILE_BEGIN;
  end;
  
  NewOffset := Offset;
  if SetFilePointerEx(THandle(Handle), NewOffset, @NewOffset, MoveMethod) then
    Result := NewOffset
  else
    Result := -1;
end;

function fpunlink(const Path: AnsiString): Integer; cdecl;
var
  WidePath: WideString;
begin
  WidePath := WideString(Path);
  if DeleteFileW(PWideChar(WidePath)) then
    Result := 0
  else
    Result := -1;
end;

function fprename(const OldPath, NewPath: AnsiString): Integer; cdecl;
var
  WideOldPath, WideNewPath: WideString;
begin
  WideOldPath := WideString(OldPath);
  WideNewPath := WideString(NewPath);
  if MoveFileW(PWideChar(WideOldPath), PWideChar(WideNewPath)) then
    Result := 0
  else
    Result := -1;
end;

function fpgetpid: Integer; cdecl;
begin
  Result := GetCurrentProcessId;
end;

function fpgetuid: Integer; cdecl;
begin
  Result := 0;
end;

function fpgetgid: Integer; cdecl;
begin
  Result := 0;
end;

function fpsleep(Seconds: Cardinal): Cardinal; cdecl;
begin
  Sleep(Seconds * 1000);
  Result := 0;
end;

function fpusleep(Microseconds: Cardinal): Integer; cdecl;
begin
  Sleep((Microseconds + 999) div 1000);
  Result := 0;
end;

end.