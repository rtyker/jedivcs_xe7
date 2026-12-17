unit Posix.SysStatvfs;

{ Stub for Posix.SysStatvfs unit (POSIX compatibility) - provides statvfs for Delphi }

interface

uses
  Winapi.Windows, System.SysUtils;

type
  TStatvfs = record
    f_bsize: Cardinal;    // File system block size
    f_frsize: Cardinal;   // Fundamental file system block size
    f_blocks: UInt64;     // Total number of blocks on file system in units of f_frsize
    f_bfree: UInt64;      // Total number of free blocks
    f_bavail: UInt64;     // Number of free blocks available to non-privileged process
    f_files: UInt64;      // Total number of file serial numbers
    f_ffree: UInt64;      // Total number of free file serial numbers
    f_favail: UInt64;     // Number of file serial numbers available to non-privileged process
    f_fsid: Cardinal;     // File system ID
    f_flag: Cardinal;     // Bit mask of f_flag values
    f_namemax: Cardinal;  // Maximum filename length
  end;

function statvfs(const Path: AnsiString; var Buf: TStatvfs): Integer; cdecl;
function fstatvfs(Fd: Integer; var Buf: TStatvfs): Integer; cdecl;

implementation

function statvfs(const Path: AnsiString; var Buf: TStatvfs): Integer; cdecl;
var
  WidePath: WideString;
  SectorsPerCluster, BytesPerSector, FreeClusters, TotalClusters: DWORD;
  RootPath: WideString;
begin
  WidePath := WideString(Path);
  // Extract drive root path
  if Length(WidePath) >= 2 then
    RootPath := Copy(WidePath, 1, 2) + '\'
  else
    RootPath := WidePath;
  
  if not GetDiskFreeSpaceW(PWideChar(RootPath), SectorsPerCluster, BytesPerSector, FreeClusters, TotalClusters) then
  begin
    Result := -1;
    Exit;
  end;
  
  FillChar(Buf, SizeOf(Buf), 0);
  Buf.f_bsize := SectorsPerCluster * BytesPerSector;
  Buf.f_frsize := SectorsPerCluster * BytesPerSector;
  Buf.f_blocks := UInt64(TotalClusters) * SectorsPerCluster;
  Buf.f_bfree := UInt64(FreeClusters) * SectorsPerCluster;
  Buf.f_bavail := UInt64(FreeClusters) * SectorsPerCluster;
  Buf.f_files := $FFFFFFFF;
  Buf.f_ffree := $FFFFFFFF;
  Buf.f_favail := $FFFFFFFF;
  Buf.f_fsid := 0;
  Buf.f_flag := 0;
  Buf.f_namemax := 255;
  Result := 0;
end;

function fstatvfs(Fd: Integer; var Buf: TStatvfs): Integer; cdecl;
var
  Handle: THandle;
  FileName: array[0..MAX_PATH-1] of WideChar;
  Len: DWORD;
begin
  Handle := THandle(Fd);
  Len := GetFinalPathNameByHandleW(Handle, FileName, MAX_PATH, VOLUME_NAME_DOS);
  if Len = 0 then
  begin
    Result := -1;
    Exit;
  end;
  
  // Convert \\?\C:\path to C:\path
  if (Len >= 4) and (FileName[0] = '\') and (FileName[1] = '\') and (FileName[2] = '?') and (FileName[3] = '\') then
  begin
    Result := statvfs(AnsiString(WideString(@FileName[4])), Buf);
  end
  else
  begin
    Result := statvfs(AnsiString(WideString(FileName)), Buf);
  end;
end;

end.