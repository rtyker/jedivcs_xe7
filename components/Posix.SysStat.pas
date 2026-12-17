unit Posix.SysStat;

{ Stub for Posix.SysStat unit (POSIX compatibility) - provides stat functions for Delphi }

interface

uses
  Winapi.Windows, System.SysUtils;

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
    st_atime: Int64;
    st_mtime: Int64;
    st_ctime: Int64;
    st_blksize: Int64;
    st_blocks: Int64;
  end;

function stat(const Path: AnsiString; var Buf: TStat): Integer; cdecl;
function fstat(Fd: Integer; var Buf: TStat): Integer; cdecl;
function lstat(const Path: AnsiString; var Buf: TStat): Integer; cdecl;
function chmod(const Path: AnsiString; Mode: Cardinal): Integer; cdecl;
function fchmod(Fd: Integer; Mode: Cardinal): Integer; cdecl;
function mkdir(const Path: AnsiString; Mode: Cardinal): Integer; cdecl;
function rmdir(const Path: AnsiString): Integer; cdecl;

implementation

function FileTimeToUnixTime(const FileTime: TFileTime): Int64;
var
  LocalFileTime: TFileTime;
  SystemTime: TSystemTime;
  DateTime: TDateTime;
begin
  if FileTimeToLocalFileTime(FileTime, LocalFileTime) and
     FileTimeToSystemTime(LocalFileTime, SystemTime) then
  begin
    DateTime := SystemTimeToDateTime(SystemTime);
    Result := Round((DateTime - 25569) * 86400); // Unix epoch from Delphi epoch
  end
  else
    Result := 0;
end;

function FillStatFromFindData(const FindData: TWin32FindDataW; var Buf: TStat): Integer;
begin
  FillChar(Buf, SizeOf(Buf), 0);
  Buf.st_mode := S_IFREG or S_IRUSR or S_IWUSR or S_IRGRP or S_IROTH;
  if (FindData.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) <> 0 then
    Buf.st_mode := S_IFDIR or S_IRUSR or S_IWUSR or S_IXUSR or S_IRGRP or S_IXGRP or S_IROTH or S_IXOTH;
  if (FindData.dwFileAttributes and FILE_ATTRIBUTE_READONLY) <> 0 then
    Buf.st_mode := Buf.st_mode and not (S_IWUSR or S_IWGRP or S_IWOTH);
  Buf.st_size := Int64(FindData.nFileSizeHigh) shl 32 + FindData.nFileSizeLow;
  Buf.st_atime := FileTimeToUnixTime(FindData.ftLastAccessTime);
  Buf.st_mtime := FileTimeToUnixTime(FindData.ftLastWriteTime);
  Buf.st_ctime := FileTimeToUnixTime(FindData.ftCreationTime);
  Buf.st_blksize := 4096;
  Buf.st_blocks := (Buf.st_size + 4095) div 4096;
  Result := 0;
end;

function stat(const Path: AnsiString; var Buf: TStat): Integer; cdecl;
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
  Result := FillStatFromFindData(FindData, Buf);
end;

function fstat(Fd: Integer; var Buf: TStat): Integer; cdecl;
var
  FileInfo: BY_HANDLE_FILE_INFORMATION;
  Handle: THandle;
begin
  Handle := THandle(Fd);
  if not GetFileInformationByHandle(Handle, FileInfo) then
  begin
    Result := -1;
    Exit;
  end;
  
  FillChar(Buf, SizeOf(Buf), 0);
  Buf.st_mode := S_IFREG or S_IRUSR or S_IWUSR or S_IRGRP or S_IROTH;
  Buf.st_size := Int64(FileInfo.nFileSizeHigh) shl 32 + FileInfo.nFileSizeLow;
  Buf.st_atime := FileTimeToUnixTime(FileInfo.ftLastAccessTime);
  Buf.st_mtime := FileTimeToUnixTime(FileInfo.ftLastWriteTime);
  Buf.st_ctime := FileTimeToUnixTime(FileInfo.ftCreationTime);
  Buf.st_blksize := 4096;
  Buf.st_blocks := (Buf.st_size + 4095) div 4096;
  Result := 0;
end;

function lstat(const Path: AnsiString; var Buf: TStat): Integer; cdecl;
begin
  // On Windows, lstat is same as stat (no symlinks in traditional sense)
  Result := stat(Path, Buf);
end;

function chmod(const Path: AnsiString; Mode: Cardinal): Integer; cdecl;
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
  
  // Only handle read-only attribute
  if (Mode and S_IWUSR) = 0 then
    Attrs := Attrs or FILE_ATTRIBUTE_READONLY
  else
    Attrs := Attrs and not FILE_ATTRIBUTE_READONLY;
  
  if SetFileAttributesW(PWideChar(WidePath), Attrs) then
    Result := 0
  else
    Result := -1;
end;

function fchmod(Fd: Integer; Mode: Cardinal): Integer; cdecl;
begin
  // Not easily implementable without path
  Result := -1;
end;

function mkdir(const Path: AnsiString; Mode: Cardinal): Integer; cdecl;
var
  WidePath: WideString;
begin
  WidePath := WideString(Path);
  if CreateDirectoryW(PWideChar(WidePath), nil) then
    Result := 0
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

end.