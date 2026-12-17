unit RekScan;

// Recursive file scan used by SelectFolder and CompareFolders.
// The original source is not part of the mirror; this implementation follows the contract
// seen in the callers:
//   - Callback(Path, SRec) is called for every file that matches Mask.
//   - Path always ends with a path delimiter ('\').
//   - The callback decides whether a file is kept (its return value is not used to stop the scan).
//   - Subdirectories are always walked; callers filter by Path themselves.

interface

uses
  System.SysUtils, System.Masks;

type
  TRekScanCallback = function(const Path: string; const SRec: TSearchRec): Boolean of object;

procedure FindRecursive(const StartPath, Mask: string; Callback: TRekScanCallback);

implementation

procedure ScanDir(const Dir, Mask: string; Callback: TRekScanCallback);
var
  SRec: TSearchRec;
  R: Integer;
  AllFiles: Boolean;
begin
  AllFiles := (Mask = '') or (Mask = '*') or (Mask = '*.*');

  // files in this directory
  R := FindFirst(Dir + '*', faAnyFile, SRec);
  try
    while R = 0 do
    begin
      if (SRec.Name <> '.') and (SRec.Name <> '..') and ((SRec.Attr and faDirectory) = 0) then
        if AllFiles or MatchesMask(SRec.Name, Mask) then
          Callback(Dir, SRec);
      R := FindNext(SRec);
    end;
  finally
    FindClose(SRec);
  end;

  // subdirectories
  R := FindFirst(Dir + '*', faDirectory, SRec);
  try
    while R = 0 do
    begin
      if (SRec.Name <> '.') and (SRec.Name <> '..') and ((SRec.Attr and faDirectory) <> 0) then
        ScanDir(IncludeTrailingPathDelimiter(Dir + SRec.Name), Mask, Callback);
      R := FindNext(SRec);
    end;
  finally
    FindClose(SRec);
  end;
end;

procedure FindRecursive(const StartPath, Mask: string; Callback: TRekScanCallback);
begin
  if (StartPath = '') or (not Assigned(Callback)) then
    Exit;
  ScanDir(IncludeTrailingPathDelimiter(StartPath), Mask, Callback);
end;

end.
