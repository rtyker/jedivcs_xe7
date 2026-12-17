unit Posix.SysTypes;

{ Stub for Posix.SysTypes unit (POSIX compatibility) - provides system data types for Delphi }

interface

uses
  Winapi.Windows, System.SysUtils;

// Basic system types
type
  // Standard POSIX types
  pid_t = Integer;
  uid_t = Cardinal;
  gid_t = Cardinal;
  off_t = Int64;
  size_t = NativeUInt;
  ssize_t = NativeInt;
  mode_t = Cardinal;
  dev_t = Cardinal;
  ino_t = Cardinal;
  nlink_t = Cardinal;
  blksize_t = Int64;
  blkcnt_t = Int64;
  time_t = Int64;
  clock_t = Int64;
  useconds_t = Cardinal;
  suseconds_t = Int64;
  
  // Additional types
  id_t = Cardinal;
  key_t = Integer;
  timer_t = Pointer;
  pthread_t = Cardinal;
  pthread_attr_t = Pointer;
  pthread_mutex_t = Pointer;
  pthread_cond_t = Pointer;
  pthread_key_t = Cardinal;
  pthread_once_t = Integer;
  
  // Socket types
  socklen_t = Cardinal;
  sa_family_t = Word;
  
  // File system types
  fsblkcnt_t = UInt64;
  fsfilcnt_t = UInt64;
  
  // Terminal types
  tcflag_t = Cardinal;
  speed_t = Cardinal;
  cc_t = Byte;

implementation

// This unit only provides type definitions

end.