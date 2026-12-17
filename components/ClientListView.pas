unit ClientListView;

// Native list view for the client. A thin subclass of the VCL TListView (SysListView32):
// sorting by column header, native header sort arrows, no column resize lock and a
// per-row custom draw event. It replaces the legacy TdfsEnhListView / EnhListView unit.
//
// The class is deliberately named TListView: the forms store a standard TListView in the
// .dfm, so the IDE needs no design-time package. A form gets this class by listing
// ClientListView AFTER Vcl.ComCtrls in its uses clause. The extra properties are unknown
// to the form designer, so each form sets them in its Loaded method.

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.CommCtrl,
  System.SysUtils, System.Classes, System.Types, System.Math, System.DateUtils,
  Vcl.Controls, Vcl.Graphics, Vcl.ComCtrls;

type
  // Sort comparison kind for the OnSortItems event. saNone = use the CompResult from the event.
  TSortAs = (saNone, saString, saNumeric, saDateTime);

  TAutoColumnSort = (acsNoSort, acsSort, acsSortToggle);

  // Called for each comparison while sorting. SortColumn is the subitem index of the
  // column, or -1 for the caption column.
  TVCSSortItemsEvent = procedure(Sender: TObject; Item1, Item2: TListItem;
    SortColumn: Integer; var SortAs: TSortAs; var CompResult: Integer) of object;

  // Called to paint each row. Set DefaultDrawing to False to paint it yourself.
  TVCSDrawItemEvent = procedure(Control: TWinControl; var ACanvas: TCanvas;
    Index: Integer; ARect: TRect; State: TOwnerDrawState;
    var DefaultDrawing, FullRowSelect: Boolean) of object;

  TListView = class(Vcl.ComCtrls.TListView)
  private
    FAutoColumnSort: TAutoColumnSort;
    FAutoResort: Boolean;
    FShowSortArrows: Boolean;
    FNoColumnResize: Boolean;
    FSortColNum: Integer;        // subitem index of the sort column, -1 = caption
    FSortAscending: Boolean;
    FAutoSortAscending: Boolean; // initial direction for a newly clicked column
    FLastColumnClicked: Integer; // column index of the last sort, -1 = none
    FUpdateCount: Integer;
    FOnSortItems: TVCSSortItemsEvent;
    FOnDrawItem: TVCSDrawItemEvent;
    procedure SetAutoSortAscending(Value: Boolean);
    procedure SetOnDrawItem(const Value: TVCSDrawItemEvent);
    procedure SetShowSortArrows(Value: Boolean);
    procedure UpdateSortArrows;
    procedure CustomDrawItemHandler(Sender: TCustomListView; Item: TListItem;
      State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure WMNotify(var Message: TWMNotify); message WM_NOTIFY;
    function CompareItems(Item1, Item2: TListItem): Integer;
  protected
    procedure ColClick(Column: TListColumn); override;
    procedure InsertItem(Item: TListItem); override;
  public
    constructor Create(AOwner: TComponent); override;
    // Suspends painting and automatic re-sorting while many items are changed.
    procedure BeginUpdate;
    procedure EndUpdate;
    // Sorts the items by the last sorted column (no-op when nothing was sorted yet).
    procedure Resort;
    // Sorts by the given column index and direction.
    procedure SortByColumn(ColumnIndex: Integer; Ascending: Boolean);
    property AutoColumnSort: TAutoColumnSort read FAutoColumnSort write FAutoColumnSort;
    property AutoSortAscending: Boolean read FAutoSortAscending write SetAutoSortAscending;
    // Re-sorts after each item insertion, using the last sort column.
    property AutoResort: Boolean read FAutoResort write FAutoResort;
    // Shows the native sort arrow in the header of the sorted column.
    property ShowSortArrows: Boolean read FShowSortArrows write SetShowSortArrows;
    // Prevents the user from resizing the columns.
    property NoColumnResize: Boolean read FNoColumnResize write FNoColumnResize;
    property OnSortItems: TVCSSortItemsEvent read FOnSortItems write FOnSortItems;
    property OnDrawItem: TVCSDrawItemEvent read FOnDrawItem write SetOnDrawItem;
  end;

implementation

type
  TSortCompare = function(Item1, Item2: TListItem; Data: Integer): Integer; stdcall;

var
  // The list being sorted. CustomSort needs a plain (stdcall) procedure, so the
  // comparison goes through this reference.
  GSortingList: TListView = nil;

function SortCallback(Item1, Item2: TListItem; Data: Integer): Integer; stdcall;
begin
  if Assigned(GSortingList) then
    Result := GSortingList.CompareItems(Item1, Item2)
  else
    Result := 0;
end;

constructor TListView.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FAutoColumnSort := acsNoSort;
  FAutoResort := False;
  FShowSortArrows := False;
  FNoColumnResize := False;
  FSortColNum := -1;
  FSortAscending := True;
  FAutoSortAscending := True;
  FLastColumnClicked := -1;
end;

procedure TListView.SetAutoSortAscending(Value: Boolean);
begin
  FAutoSortAscending := Value;
  FSortAscending := Value;
end;

procedure TListView.SetOnDrawItem(const Value: TVCSDrawItemEvent);
begin
  FOnDrawItem := Value;
  if Assigned(Value) then
    OnCustomDrawItem := CustomDrawItemHandler
  else
    OnCustomDrawItem := nil;
end;

procedure TListView.SetShowSortArrows(Value: Boolean);
begin
  if FShowSortArrows = Value then
    Exit;
  FShowSortArrows := Value;
  UpdateSortArrows;
end;

procedure TListView.UpdateSortArrows;
var
  Header: HWND;
  Item: THDItem;
  I: Integer;
begin
  if not HandleAllocated then
    Exit;
  Header := SendMessage(Handle, LVM_GETHEADER, 0, 0);
  if Header = 0 then
    Exit;
  for I := 0 to Columns.Count - 1 do
  begin
    FillChar(Item, SizeOf(Item), 0);
    Item.mask := HDI_FORMAT;
    SendMessage(Header, HDM_GETITEM, I, LPARAM(@Item));
    Item.fmt := Item.fmt and not (HDF_SORTUP or HDF_SORTDOWN);
    if FShowSortArrows and (I = FLastColumnClicked) then
    begin
      if FSortAscending then
        Item.fmt := Item.fmt or HDF_SORTUP
      else
        Item.fmt := Item.fmt or HDF_SORTDOWN;
    end;
    SendMessage(Header, HDM_SETITEM, I, LPARAM(@Item));
  end;
end;

procedure TListView.SortByColumn(ColumnIndex: Integer; Ascending: Boolean);
var
  Previous: TListView;
begin
  FLastColumnClicked := ColumnIndex;
  FSortAscending := Ascending;
  FSortColNum := ColumnIndex - 1;
  if Items.Count > 1 then
  begin
    Previous := GSortingList;
    GSortingList := Self;
    try
      CustomSort(@SortCallback, 0);
    finally
      GSortingList := Previous;
    end;
  end;
  UpdateSortArrows;
end;

procedure TListView.BeginUpdate;
begin
  Inc(FUpdateCount);
  Items.BeginUpdate;
end;

procedure TListView.EndUpdate;
begin
  Items.EndUpdate;
  if FUpdateCount > 0 then
    Dec(FUpdateCount);
end;

procedure TListView.Resort;
begin
  if FUpdateCount > 0 then
    Exit;
  if ((FAutoColumnSort <> acsNoSort) and (FLastColumnClicked >= 0) and
    (FLastColumnClicked < Columns.Count)) or Assigned(FOnSortItems) then
    SortByColumn(FLastColumnClicked, FSortAscending);
end;

procedure TListView.ColClick(Column: TListColumn);
var
  Ascending: Boolean;
begin
  inherited ColClick(Column);
  if (FAutoColumnSort = acsNoSort) or (Column.Index >= Columns.Count) then
    Exit;
  if (FAutoColumnSort = acsSortToggle) and (FLastColumnClicked = Column.Index) then
    Ascending := not FSortAscending
  else
    Ascending := FAutoSortAscending;
  SortByColumn(Column.Index, Ascending);
end;

procedure TListView.InsertItem(Item: TListItem);
begin
  inherited InsertItem(Item);
  if FAutoResort and (FUpdateCount = 0) then
    Resort;
end;

function TListView.CompareItems(Item1, Item2: TListItem): Integer;

  function ColumnText(Item: TListItem): string;
  begin
    if FSortColNum = -1 then
      Result := Item.Caption
    // Resort runs before any column was chosen (FSortColNum = -2): no column text then,
    // only the OnSortItems event decides the order.
    else if (FSortColNum >= 0) and (FSortColNum < Item.SubItems.Count) then
      Result := Item.SubItems[FSortColNum]
    else
      Result := '';
  end;

var
  SortAs: TSortAs;
  Str1, Str2: string;
  Num1, Num2: Double;
  Date1, Date2: TDateTime;
begin
  SortAs := saNone;
  Result := 0;
  Str1 := ColumnText(Item1);
  Str2 := ColumnText(Item2);

  if Assigned(FOnSortItems) then
  begin
    FOnSortItems(Self, Item1, Item2, FSortColNum, SortAs, Result);
    case SortAs of
      saString:
        Result := AnsiCompareStr(Str1, Str2);
      saNumeric:
        Result := CompareValue(StrToFloatDef(Str1, 0), StrToFloatDef(Str2, 0));
      saDateTime:
        Result := CompareDateTime(StrToDateTimeDef(Str1, 0), StrToDateTimeDef(Str2, 0));
    end;
  end
  // No event: detect the kind from the texts, as TdfsEnhListView did (assSmart).
  // The values parsed for the detection are the ones compared.
  else if TryStrToDateTime(Str1, Date1) and TryStrToDateTime(Str2, Date2) then
    Result := CompareDateTime(Date1, Date2)
  else if TryStrToFloat(Str1, Num1) and TryStrToFloat(Str2, Num2) then
    Result := CompareValue(Num1, Num2)
  else
    Result := AnsiCompareStr(Str1, Str2);

  if not FSortAscending then
    Result := -Result;
end;

procedure TListView.CustomDrawItemHandler(Sender: TCustomListView; Item: TListItem;
  State: TCustomDrawState; var DefaultDraw: Boolean);
var
  Canv: TCanvas;
  OwnerState: TOwnerDrawState;
  Drawing, FullRow: Boolean;
begin
  if not Assigned(FOnDrawItem) then
    Exit;
  OwnerState := [];
  if cdsSelected in State then Include(OwnerState, odSelected);
  if cdsFocused in State then Include(OwnerState, odFocused);
  if cdsHot in State then Include(OwnerState, odHotLight);
  Canv := Sender.Canvas;
  Drawing := True;
  FullRow := True;
  FOnDrawItem(Self, Canv, Item.Index, Item.DisplayRect(drBounds), OwnerState, Drawing, FullRow);
  DefaultDraw := Drawing;
end;

procedure TListView.WMNotify(var Message: TWMNotify);
begin
  if FNoColumnResize and (Message.NMHdr.code = HDN_BEGINTRACK) then
  begin
    Message.Result := 1; // cancels the column resize
    Exit;
  end;
  inherited;
end;

end.
