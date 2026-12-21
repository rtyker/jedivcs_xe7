unit Checksum;

{ Minimal replacement for the original (missing) Checksum.pas from
  jedivcs_3rdparty. Computes a CRC32 of a file's contents with the zlib
  crc32 already shipped in the Delphi RTL (System.ZLib).
  The value is identical to the old Abbrevia implementation: the CRC is
  stored in the database, so it must not change. }

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes;

function CRCInt(const FileName: string; var ErrorMsg: string): Integer;
function CRCString(const FileName: string): string;

implementation

uses
  System.ZLib;

const
  BufSize = 65536;

function CRCInt(const FileName: string; var ErrorMsg: string): Integer;
var
  Stream: TFileStream;
  Buffer: array[0..BufSize - 1] of Byte;
  BytesRead: Integer;
  CRC: LongWord;
begin
  ErrorMsg := '';
  // zlib starts from 0 and applies the pre/post inversion internally.
  CRC := 0;
  try
    Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      repeat
        BytesRead := Stream.Read(Buffer, BufSize);
        if BytesRead > 0 then
          CRC := crc32(CRC, @Buffer[0], BytesRead);
      until BytesRead < BufSize;
    finally
      Stream.Free;
    end;
  except
    on E: Exception do
      ErrorMsg := E.Message;
  end;
  Result := LongInt(CRC);
end;

function CRCString(const FileName: string): string;
var
  ErrorMsg: string;
begin
  Result := IntToStr(CRCInt(FileName, ErrorMsg));
end;

end.