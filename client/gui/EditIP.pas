unit EditIP;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.Buttons, JVCSForms;

type
  TVCSEditIP = class(TJVCSForm)
    rbFree: TRadioButton;
    rbRestricted: TRadioButton;
    Edit1: TEdit;
    Edit2: TEdit;
    Edit3: TEdit;
    Edit4: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    btnOK: TButton;
    btnCancel: TButton;
    Label4: TLabel;
    Help: TSpeedButton;
    procedure rbFreeClick(Sender: TObject);
    procedure Edit1Change(Sender: TObject);
    procedure Edit2Change(Sender: TObject);
    procedure Edit3Change(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure btnOKClick(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    { Private declarations }
    FCreating: Boolean;
  public
    { Public declarations }
    IPAddress: string;
  end;

var
  VCSEditIP: TVCSEditIP;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSProcBase, VCSBase,
  ConfigStorage, JVCSGUIClientResources;

{$R *.dfm}

procedure TVCSEditIP.FormCreate(Sender: TObject);
begin
  try
    ShowHint := jvcsReadBool(sBaseRegistryKey + crbOptions, 'ShowToolTip', True);
    IPAddress := '0';
    FCreating := True;
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

procedure TVCSEditIP.FormActivate(Sender: TObject);
var
  IP: string;
begin
  if FCreating then 
  begin
    rbFree.Checked := (IPAddress = '0');
    rbRestricted.Checked := not rbFree.Checked;
    if rbFree.Checked then 
      rbFreeClick(Self);
    if IPAddress <> '0' then 
    begin
      IP := IPAddress;
      Edit1.Text := Copy(IP, 1, Pos(string('.'), string(IP)) - 1);
      Delete(IP, 1, Pos(string('.'), string(IP)));
      Edit2.Text := Copy(IP, 1, Pos(string('.'), string(IP)) - 1);
      Delete(IP, 1, Pos(string('.'), string(IP)));
      Edit3.Text := Copy(IP, 1, Pos(string('.'), string(IP)) - 1);
      Delete(IP, 1, Pos(string('.'), string(IP)));
      Edit4.Text := IP;
    end;
    FCreating := False;
  end; // if FCreating then begin
end;

procedure TVCSEditIP.rbFreeClick(Sender: TObject);
begin
  Edit1.Enabled := not rbFree.Checked;
  Edit2.Enabled := not rbFree.Checked;
  Edit3.Enabled := not rbFree.Checked;
  Edit4.Enabled := not rbFree.Checked;
  if rbFree.Checked then 
  begin
    Edit1.Color := clBtnFace;
    Edit2.Color := clBtnFace;
    Edit3.Color := clBtnFace;
    Edit4.Color := clBtnFace;
  end 
  else 
  begin
    Edit1.Color := clWindow;
    Edit2.Color := clWindow;
    Edit3.Color := clWindow;
    Edit4.Color := clWindow;
  end;
  Label4.Enabled := not rbFree.Checked;
end;

procedure TVCSEditIP.Edit1Change(Sender: TObject);
begin
  if FCreating then 
    Exit;
  if Length(Edit1.Text) = 3 then 
    Edit2.SetFocus;
end;

procedure TVCSEditIP.Edit2Change(Sender: TObject);
begin
  if FCreating then
    Exit;
  if Length(Edit2.Text) = 3 then 
    Edit3.SetFocus;
end;

procedure TVCSEditIP.Edit3Change(Sender: TObject);
begin
  if FCreating then 
    Exit;
  if Length(Edit3.Text) = 3 then 
    Edit4.SetFocus;
end;


procedure TVCSEditIP.btnOKClick(Sender: TObject);
var 
  IPPart: Integer;

  function CheckNumber(const ED: TEdit; var Value: Integer): Boolean;
  var
    ValErr: Integer;
  begin
    Value := 0;
    Result := False;
    Val(ED.Text, Value, ValErr);
    if (ValErr <> 0) or (Value > 255) then 
    begin
      BeepIfSet;
      MessageBox(WindowHandle, PChar(Format(JVCSRES_Integer_between_6037d62_and_6037d62_or_wildcard_expected46,
        [0, 255]) + #13#10 + JVCSRES_Select_the_dialog39s_help_button_for_more_information46),
        cMsgBoxCaption, MB_OK or MB_ICONWARNING);
      ED.SetFocus;
      ED.SelectAll;
      Exit;
    end;
    Result := True;
  end;
begin
  if rbRestricted.Checked then 
  begin
    if (Pos('*', Edit1.Text) > 0) or (Pos('?', Edit1.Text) > 0) then
      IPAddress := Edit1.Text
    else
    begin
      if not CheckNumber(Edit1, IPPart) then 
        Exit;
      IPAddress := IntToStr(IPPart);
    end;
    if (Pos('*', Edit2.Text) > 0) or (Pos('?', Edit2.Text) > 0) then
      IPAddress := IPAddress + '.' + Edit2.Text
    else 
    begin
      if not CheckNumber(Edit2, IPPart) then 
        Exit;
      IPAddress := IPAddress + '.' + IntToStr(IPPart);
    end;
    if (Pos('*', Edit3.Text) > 0) or (Pos('?', Edit3.Text) > 0) then
      IPAddress := IPAddress + '.' + Edit3.Text
    else 
    begin
      if not CheckNumber(Edit3, IPPart) then
        Exit;
      IPAddress := IPAddress + '.' + IntToStr(IPPart);
    end;
    if (Pos('*', Edit4.Text) > 0) or (Pos('?', Edit4.Text) > 0) then
      IPAddress := IPAddress + '.' + Edit4.Text
    else 
    begin
      if not CheckNumber(Edit4, IPPart) then 
        Exit;
      IPAddress := IPAddress + '.' + IntToStr(IPPart);
    end;
  end 
  else 
    IPAddress := '0';
  ModalResult := mrOk;
end;

//------------------------------------------------------------------------------

procedure TVCSEditIP.HelpClick(Sender: TObject);
var 
  HelpKey: Word;
begin
  HelpKey := VK_F1;
  FormKeyDown(Self, HelpKey, []);
end;

//------------------------------------------------------------------------------

procedure TVCSEditIP.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_F1 then
    PerformHelpCommand(Application, IDH_VC_Administrator);
end;

end.
