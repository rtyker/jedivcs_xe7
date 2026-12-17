unit Posix.Base;

{ Stub for Posix.Base unit (POSIX compatibility) - provides basic POSIX types and constants for Delphi }

interface

uses
  Winapi.Windows, System.SysUtils;

// Basic types
type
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

// File descriptor type
type
  fd_set = record
    fd_count: Cardinal;
    fd_array: array[0..63] of THandle;
  end;

// Time structures
type
  PTimeval = ^TTimeval;
  TTimeval = record
    tv_sec: time_t;
    tv_usec: size_t;
  end;

  PTimezone = ^TTimezone;
  TTimezone = record
    tz_minuteswest: Integer;
    tz_dsttime: Integer;
  end;

  PTimespec = ^TTimespec;
  TTimespec = record
    tv_sec: time_t;
    tv_nsec: Int64;
  end;

// Stat structure
type
  PStat = ^TStat;
  TStat = record
    st_dev: dev_t;
    st_ino: ino_t;
    st_mode: mode_t;
    st_nlink: nlink_t;
    st_uid: uid_t;
    st_gid: gid_t;
    st_rdev: dev_t;
    st_size: off_t;
    st_atime: time_t;
    st_mtime: time_t;
    st_ctime: time_t;
    st_blksize: blksize_t;
    st_blocks: blkcnt_t;
  end;

// Constants
const
  // File types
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

  // Open flags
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

  // Seek constants
  SEEK_SET = 0;
  SEEK_CUR = 1;
  SEEK_END = 2;

  // Error codes
  EPERM      = 1;
  ENOENT     = 2;
  ESRCH      = 3;
  EINTR      = 4;
  EIO        = 5;
  ENXIO      = 6;
  E2BIG      = 7;
  ENOEXEC    = 8;
  EBADF      = 9;
  ECHILD     = 10;
  EAGAIN     = 11;
  ENOMEM     = 12;
  EACCES     = 13;
  EFAULT     = 14;
  EBUSY      = 16;
  EEXIST     = 17;
  EXDEV      = 18;
  ENODEV     = 19;
  ENOTDIR    = 20;
  EISDIR     = 21;
  EINVAL     = 22;
  ENFILE     = 23;
  EMFILE     = 24;
  ENOTTY     = 25;
  EFBIG      = 27;
  ENOSPC     = 28;
  ESPIPE     = 29;
  EROFS      = 30;
  EMLINK     = 31;
  EPIPE      = 32;
  EDOM       = 33;
  ERANGE     = 34;

  // Standard file descriptors
  STDIN_FILENO  = 0;
  STDOUT_FILENO = 1;
  STDERR_FILENO = 2;

  // waitpid options
  WNOHANG  = 1;
  WUNTRACED = 2;

  // signals
  SIG_DFL = Pointer(0);
  SIG_IGN = Pointer(1);
  SIG_ERR = Pointer(-1);

implementation

// This unit only provides type definitions and constants
// Actual implementations are in other POSIX units

end.