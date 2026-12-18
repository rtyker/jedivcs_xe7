unit TZHandling;

{$I jedi.inc}
{$I compopt.inc}

interface

function LocalDT2GMTDT(const LocalDT: TDateTime): TDateTime;
function GMTDT2LocalDT(const GMTDT: TDateTime): TDateTime;
function GMTStr2LocalDateTime(GMTStr: string): TDateTime;
function LocalDT2GMTStr(const LocalDT: TDateTime): string;
function GetClientGMTDiff: Single;

implementation

uses
  System.SysUtils, System.DateUtils, System.TimeSpan;

// -----------------------------------------------------------------------------
// Offset (in hours) of the local time zone related to GMT at the given local
// date/time, including Daylight/Standard settings.
// A local time inside the spring-forward gap does not exist: it is treated as
// daylight time. An ambiguous time (the repeated hour at the end of daylight
// saving) is treated as daylight time too.
function LocalOffsetHours(const LocalDT: TDateTime): Double;
var
  DT: TDateTime;
begin
  DT := LocalDT;
  if TTimeZone.Local.IsInvalidTime(DT) then
    DT := IncHour(DT, 1);
  Result := TTimeZone.Local.GetUtcOffset(DT, True).TotalHours;
end;

// -----------------------------------------------------------------------------
// retrieve the current GMT difference (in hours)
function GetClientGMTDiff: Single;
begin
  Result := LocalOffsetHours(Now);
end;

// -----------------------------------------------------------------------------
// convert local dates to GMT related to Daylight/Standard settings
function LocalDT2GMTDT(const LocalDT: TDateTime): TDateTime;
begin
  Result := LocalDT - LocalOffsetHours(LocalDT) / 24;
end;

// -----------------------------------------------------------------------------
// convert GMT dates to local related to Daylight/Standard settings
function GMTDT2LocalDT(const GMTDT: TDateTime): TDateTime;
begin
  Result := TTimeZone.Local.ToLocalTime(GMTDT);
end;

// -----------------------------------------------------------------------------
function GMTStr2LocalDateTime(GMTStr: string): TDateTime;
var
  GMTDT: Double;
  I: Integer;
begin
  Result := 0;
  if GMTStr = '' then
    Exit;
  (* Step 1 : translate the separator to local settings *)
  for I := 1 to Length(GMTStr) do
    if not CharInSet(GMTStr[I], ['0'..'9', '+', '-', 'E']) then
    begin
      System.Delete(GMTStr, I, 1);
      System.Insert(FormatSettings.DecimalSeparator, GMTStr, I);
      Break;
    end;
  (* Step 2 : translate to GMT based DateTime value *)
  GMTDT := StrToFloat(GMTStr);

  Result := GMTDT2LocalDT(GMTDT);
end;

// -----------------------------------------------------------------------------
// convert local dates to a GMT time string related to Daylight/Standard
// settings
function LocalDT2GMTStr(const LocalDT: TDateTime): string;
var
  TZBias, Hr2GMT, Min2GMT: Single;
  Min2GMTStr: string;
begin
  TZBias := LocalOffsetHours(LocalDT);
  Hr2GMT := Int(TZBias);
  Min2GMT := (TZBias - Hr2GMT) * 60;
  if Min2GMT < 0 then
    Min2GMT := -1 * Min2GMT;
  Min2GMTStr := FloatToStr(Min2GMT);
  if Min2GMTStr = '0' then
    Min2GMTStr := '0' + Min2GMTStr;
  if TZBias >= 0 then
    Result := Format('%s (GMT+%.0f:%s)', [DateTimeToStr(LocalDT), Hr2GMT,
      Min2GMTStr])
  else
    Result := Format('%s (GMT%.0f:%s)', [DateTimeToStr(LocalDT), Hr2GMT,
      Min2GMTStr]);
end;

end.
