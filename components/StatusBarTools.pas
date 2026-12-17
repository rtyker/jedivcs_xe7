unit StatusBarTools;

// Helpers for the standard VCL TStatusBar. They replace the features that the legacy
// TdfsStatusBar offered and that the client uses: a progress gauge inside one panel,
// hit testing (per-panel click and hint) and panel geometry.

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.CommCtrl, System.Types, System.Classes, Vcl.ComCtrls;

type
  // A progress bar drawn over one panel of a TStatusBar.
  // The progress bar is a child of the status bar, so it is freed together with it.
  TStatusGauge = class
  private
    FBar: TStatusBar;
    FPanelIndex: Integer;
    FProgress: TProgressBar;
    function GetShown: Boolean;
  public
    constructor Create(ABar: TStatusBar; APanelIndex: Integer);
    // Shows the gauge over the panel. Indeterminate = marquee animation.
    procedure Show(Indeterminate: Boolean);
    procedure Hide;
    // Sets the percentage (0..100). Ignored while the gauge is indeterminate.
    procedure SetPosition(Value: Integer);
    // Aligns the gauge with the panel. Call after the status bar is resized.
    procedure Reposition;
    property Shown: Boolean read GetShown;
  end;

// Bounds of a panel in status bar client coordinates. Empty when the bar has no handle.
function StatusPanelRect(Bar: TStatusBar; Index: Integer): TRect;

// Index of the panel under the point (X, Y), or -1 when none.
function StatusPanelAt(Bar: TStatusBar; X, Y: Integer): Integer;

implementation

constructor TStatusGauge.Create(ABar: TStatusBar; APanelIndex: Integer);
begin
  inherited Create;
  FBar := ABar;
  FPanelIndex := APanelIndex;
  FProgress := TProgressBar.Create(ABar);
  FProgress.Parent := ABar;
  FProgress.Min := 0;
  FProgress.Max := 100;
  FProgress.Visible := False;
end;

function TStatusGauge.GetShown: Boolean;
begin
  Result := FProgress.Visible;
end;

procedure TStatusGauge.Show(Indeterminate: Boolean);
begin
  if Indeterminate then
    FProgress.Style := pbstMarquee
  else
    FProgress.Style := pbstNormal;
  FProgress.Position := 0;
  Reposition;
  FProgress.Visible := True;
  if Indeterminate then
    FProgress.Perform(PBM_SETMARQUEE, 1, 30);
end;

procedure TStatusGauge.Hide;
begin
  FProgress.Visible := False;
  FProgress.Style := pbstNormal;
end;

procedure TStatusGauge.SetPosition(Value: Integer);
begin
  if Value > 100 then
    Value := 100;
  if FProgress.Style = pbstNormal then
    FProgress.Position := Value;
end;

procedure TStatusGauge.Reposition;
var
  R: TRect;
begin
  R := StatusPanelRect(FBar, FPanelIndex);
  if not IsRectEmpty(R) then
    FProgress.SetBounds(R.Left + 2, R.Top + 2, R.Width - 4, R.Height - 4);
end;

function StatusPanelRect(Bar: TStatusBar; Index: Integer): TRect;
begin
  FillChar(Result, SizeOf(Result), 0);
  if (Bar = nil) or not Bar.HandleAllocated then
    Exit;
  if (Index < 0) or (Index >= Bar.Panels.Count) then
    Exit;
  SendMessage(Bar.Handle, SB_GETRECT, Index, LPARAM(@Result));
end;

function StatusPanelAt(Bar: TStatusBar; X, Y: Integer): Integer;
var
  I: Integer;
  Pt: TPoint;
begin
  Result := -1;
  if Bar = nil then
    Exit;
  Pt := Point(X, Y);
  for I := 0 to Bar.Panels.Count - 1 do
    if PtInRect(StatusPanelRect(Bar, I), Pt) then
    begin
      Result := I;
      Exit;
    end;
end;

end.
