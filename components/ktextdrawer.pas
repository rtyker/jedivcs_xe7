unit kTextDrawer;

{$ifdef FPC}
  {$MODE DELPHI}
{$else}
  // This unit is only for FPC/Lazarus - skip in Delphi
  interface
  implementation
  end.
{$endif}

{$I SynEdit.inc}

{$IFDEF FPC}
interface

uses
  System.Types, Qt, QGraphics, QForms, QControls, System.Classes, QStdCtrls;

const
  ETO_OPAQUE = 1;
  ETO_CLIPPED = 2;

  CYHSCROLL = 16;
  CXVSCROLL = 16;
  MaxShortInt = High(ShortInt);

type
  TKTextDrawer = class(TObject)
  private
    FCanvas: TCanvas;
    FFont: TFont;
    FColor: TColor;
    FAlignment: TAlignment;
    FLayout: TTextLayout;
    FSingleLine: Boolean;
    FWordWrap: Boolean;
    FEndEllipsis: Boolean;
    FRightToLeft: Boolean;
    FFontStyles: TFontStyles;
    procedure SetFont(Value: TFont);
    procedure SetColor(Value: TColor);
    procedure SetAlignment(Value: TAlignment);
    procedure SetLayout(Value: TTextLayout);
    procedure SetSingleLine(Value: Boolean);
    procedure SetWordWrap(Value: Boolean);
    procedure SetEndEllipsis(Value: Boolean);
    procedure SetRightToLeft(Value: Boolean);
    procedure SetFontStyles(Value: TFontStyles);
  protected
    procedure DrawTextEx(Rect: TRect; const Text: string; Flags: Longint);
  public
    constructor Create;
    destructor Destroy; override;
    procedure DrawText(Rect: TRect; const Text: string);
    function GetTextExtent(const Text: string): TSize;
    property Canvas: TCanvas read FCanvas write FCanvas;
    property Font: TFont read FFont write SetFont;
    property Color: TColor read FColor write SetColor;
    property Alignment: TAlignment read FAlignment write SetAlignment;
    property Layout: TTextLayout read FLayout write SetLayout;
    property SingleLine: Boolean read FSingleLine write SetSingleLine;
    property WordWrap: Boolean read FWordWrap write SetWordWrap;
    property EndEllipsis: Boolean read FEndEllipsis write SetEndEllipsis;
    property RightToLeft: Boolean read FRightToLeft write SetRightToLeft;
    property FontStyles: TFontStyles read FFontStyles write SetFontStyles;
  end;

implementation

uses
  QGraphics, QControls, QForms, QStdCtrls;

constructor TKTextDrawer.Create;
begin
  inherited Create;
  FFont := TFont.Create;
  FColor := clWindowText;
  FAlignment := taLeftJustify;
  FLayout := tlTop;
  FSingleLine := False;
  FWordWrap := False;
  FEndEllipsis := False;
  FRightToLeft := False;
  FFontStyles := [];
end;

destructor TKTextDrawer.Destroy;
begin
  FFont.Free;
  inherited Destroy;
end;

procedure TKTextDrawer.SetFont(Value: TFont);
begin
  FFont.Assign(Value);
end;

procedure TKTextDrawer.SetColor(Value: TColor);
begin
  FColor := Value;
end;

procedure TKTextDrawer.SetAlignment(Value: TAlignment);
begin
  FAlignment := Value;
end;

procedure TKTextDrawer.SetLayout(Value: TTextLayout);
begin
  FLayout := Value;
end;

procedure TKTextDrawer.SetSingleLine(Value: Boolean);
begin
  FSingleLine := Value;
end;

procedure TKTextDrawer.SetWordWrap(Value: Boolean);
begin
  FWordWrap := Value;
end;

procedure TKTextDrawer.SetEndEllipsis(Value: Boolean);
begin
  FEndEllipsis := Value;
end;

procedure TKTextDrawer.SetRightToLeft(Value: Boolean);
begin
  FRightToLeft := Value;
end;

procedure TKTextDrawer.SetFontStyles(Value: TFontStyles);
begin
  FFontStyles := Value;
end;

procedure TKTextDrawer.DrawText(Rect: TRect; const Text: string);
var
  Flags: Longint;
begin
  Flags := DT_NOPREFIX;
  if FSingleLine then
    Flags := Flags or DT_SINGLELINE;
  if FWordWrap then
    Flags := Flags or DT_WORDBREAK;
  if FEndEllipsis then
    Flags := Flags or DT_END_ELLIPSIS;
  if FRightToLeft then
    Flags := Flags or DT_RTLREADING;
  case FAlignment of
    taLeftJustify: Flags := Flags or DT_LEFT;
    taRightJustify: Flags := Flags or DT_RIGHT;
    taCenter: Flags := Flags or DT_CENTER;
  end;
  case FLayout of
    tlTop: Flags := Flags or DT_TOP;
    tlBottom: Flags := Flags or DT_BOTTOM;
    tlCenter: Flags := Flags or DT_VCENTER;
  end;
  DrawTextEx(Rect, Text, Flags);
end;

function TKTextDrawer.GetTextExtent(const Text: string): TSize;
var
  R: TRect;
begin
  R := Rect(0, 0, 0, 0);
  DrawTextEx(R, Text, DT_CALCRECT);
  Result.cx := R.Right - R.Left;
  Result.cy := R.Bottom - R.Top;
end;

procedure TKTextDrawer.DrawTextEx(Rect: TRect; const Text: string; Flags: Longint);
var
  R: TRect;
  OldFont: TFont;
begin
  if not Assigned(FCanvas) then Exit;
  R := Rect;
  OldFont := FCanvas.Font;
  try
    FCanvas.Font := FFont;
    FCanvas.Brush.Style := bsClear;
    FCanvas.Font.Color := FColor;
    QGraphics.QtDrawText(FCanvas.Handle, PChar(Text), Length(Text), R, Flags);
  finally
    FCanvas.Font := OldFont;
  end;
end;

end.
{$ELSE}
interface
implementation
end.
{$ENDIF}