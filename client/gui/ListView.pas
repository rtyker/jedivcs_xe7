unit ListView;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Menus, Vcl.Buttons, JvMemo, JVCSForms;

type
  TVCSListView = class(TJVCSForm)
    Panel1: TPanel;
    btnClose: TButton;
    PopupMenu1: TPopupMenu;
    CopytoClipboard1: TMenuItem;
    Memo1: TJvMemo;
    spBtnCopyClipbrd: TSpeedButton;
    Help: TSpeedButton;
    procedure btnCloseClick(Sender: TObject);
    procedure CopytoClipboard1Click(Sender: TObject);
    procedure spBtnCopyClipbrdClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HelpClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
  public
    { Public declarations }
    HelpContextID: Integer;
    procedure EnableWordWrap(Value: Boolean);
    procedure SetUpText(TextString: string);
    procedure SetUpListView(Entrys: string);
    procedure SetFontName(Value: string);
  end;

var
  VCSListView: TVCSListView;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSBase, ConfigStorage,
  JVCSGUIClientResources;

{$R *.dfm}

procedure TVCSListView.FormCreate(Sender: TObject);
begin
  try
    Constraints.MinHeight := MulDiv(176, PixelsPerInch, 96);
    Constraints.MinWidth := MulDiv(250, PixelsPerInch, 96);
    ShowHint := jvcsReadBool(sBaseRegistryKey + crbOptions, 'ShowToolTip', True);
    HelpContextID := 0;
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSListView.FormShow(Sender: TObject);
begin
  jvcsLoadFormPosSize(Self);
  Help.Enabled := (HelpContextID <> 0);
  Help.Visible := Help.Enabled;
  spBtnCopyClipbrd.Enabled := (Caption <> JVCSRES_Preview);
  spBtnCopyClipbrd.Visible := spBtnCopyClipbrd.Enabled;
end;

//------------------------------------------------------------------------------

procedure TVCSListView.SetFontName(Value: string);
begin
  Memo1.Font.Name := Value;
end;

//------------------------------------------------------------------------------

procedure TVCSListView.SetUpText(TextString: string);
begin
  Memo1.Clear;
  Memo1.Text := TextString;
end;

//------------------------------------------------------------------------------

procedure TVCSListView.SetUpListView(Entrys: string);
var 
  Marker: Integer;
begin
  Memo1.Clear;
  while Pos(string(';'), string(Entrys)) <> 0 do 
  begin
    Marker := Pos(string(';'), string(Entrys));
    Memo1.Lines.Add(Copy(Entrys, 1, Marker - 1));
    Delete(Entrys, 1, Marker);
  end; // while Pos(string(';'), string(Entrys)) <> 0 do begin
end;

//------------------------------------------------------------------------------

procedure TVCSListView.EnableWordWrap(Value: Boolean);
begin
  Memo1.WordWrap := Value;
  if Value then
    Memo1.ScrollBars := ssVertical
  else
    Memo1.ScrollBars := ssBoth;
end;

//------------------------------------------------------------------------------

procedure TVCSListView.btnCloseClick(Sender: TObject);
begin
  Close;
end;

//------------------------------------------------------------------------------

procedure TVCSListView.CopytoClipboard1Click(Sender: TObject);
begin
  Memo1.CopyToClipBoard;
end;

//------------------------------------------------------------------------------

procedure TVCSListView.spBtnCopyClipbrdClick(Sender: TObject);
begin
  Memo1.SelStart := 0;
  Memo1.SelLength := Length(Memo1.Text);
  Memo1.CopyToClipBoard;
  Memo1.SelLength := 0;
end;

//------------------------------------------------------------------------------

procedure TVCSListView.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_ESCAPE then 
  begin
    btnClose.Click;
    Key := 0;
  end;    
end;

//------------------------------------------------------------------------------

procedure TVCSListView.HelpClick(Sender: TObject);
var 
  HelpKey: Word;
begin
  HelpKey := VK_F1;
  FormKeyDown(Self, HelpKey, []);
end;

procedure TVCSListView.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  jvcsSaveFormPosSize(Self);
end;

end.
