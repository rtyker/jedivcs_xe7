unit Checksum;

{ Minimal replacement for the original (missing) Checksum.pas from
  jedivcs_3rdparty. Computes a CRC32 of a file's contents using the
  CRC32 table/update routine already bundled in Components\AbUtils.pas
  (Abbrevia), which JediVCS ships for zip compression anyway. }

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes;

function CRCInt(const FileName: string; var ErrorMsg: string): Integer;
function CRCString(const FileName: string): string;

implementation

uses
  AbUtils;

const
  BufSize = 65536;

function CRCInt(const FileName: string; var ErrorMsg: string): Integer;
var
  Stream: TFileStream;
  Buffer: array[0..BufSize - 1] of Byte;
  BytesRead: Integer;
  CRC: LongInt;
begin
  ErrorMsg := '';
  CRC := LongInt($FFFFFFFF);
  try
    Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      repeat
        BytesRead := Stream.Read(Buffer, BufSize);
        if BytesRead > 0 then
          AbUpdateCRC(CRC, Buffer, BytesRead);
      until BytesRead < BufSize;
    finally
      Stream.Free;
    end;
  except
    on E: Exception do
      ErrorMsg := E.Message;
  end;
  Result := LongInt(not DWORD(CRC));
end;

function CRCString(const FileName: string): string;
var
  ErrorMsg: string;
  CRC: Integer;
begin
  CRC := CRCInt(FileName, ErrorMsg);
  if ErrorMsg <> '' then
    raise EInOutError.CreateFmt('Cannot read ''%s'' to compute its CRC: %s', [FileName, ErrorMsg]);
  Result := IntToStr(CRC);
end;

end.
