unit Yes2allDlg;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, JVCSForms;

type
  TVCSYes2AllDlg = class(TJVCSForm)
    Label1: TLabel;
    btnYes: TButton;
    btnYesAll: TButton;
    btnNo: TButton;
    btnCancel: TButton;
    Image1: TImage;
    CheckBox1: TCheckBox;
    procedure btnYesClick(Sender: TObject);
    procedure btnYesAllClick(Sender: TObject);
    procedure btnNoClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure CheckBox1Click(Sender: TObject);
  private
    { Private declarations }
    YesAllState: Boolean;
  public
    { Public declarations }
    CheckBoxChecked: Boolean;
    procedure SetMessageText(const Value: string);
    procedure EnableYes2All(const Value: Boolean);
    procedure ShowCheckBox(const Value: Boolean);
    procedure SetCheckBoxCaption(const Value: string);
  end;

var
  VCSYes2AllDlg: TVCSYes2AllDlg;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    JVCSGUIClientResources;

{$R *.dfm}

procedure TVCSYes2AllDlg.SetMessageText(const Value: string);
begin
  Label1.Caption := Value;
end;

procedure TVCSYes2AllDlg.EnableYes2All(const Value: Boolean);
begin
  btnYesAll.Enabled := Value;
  YesAllState := Value;
end;

procedure TVCSYes2AllDlg.ShowCheckBox(const Value: Boolean);
begin
  CheckBox1.Enabled := Value;
end;

procedure TVCSYes2AllDlg.SetCheckBoxCaption(const Value: string);
begin
  CheckBox1.Caption := Value;
end;

procedure TVCSYes2AllDlg.btnYesClick(Sender: TObject);
begin
  CheckBoxChecked := CheckBox1.Checked;
  ModalResult := mrYes;
end;

procedure TVCSYes2AllDlg.btnYesAllClick(Sender: TObject);
begin
  CheckBoxChecked := CheckBox1.Checked;
  ModalResult := mrAll;
end;

procedure TVCSYes2AllDlg.btnNoClick(Sender: TObject);
begin
  CheckBoxChecked := CheckBox1.Checked;
  ModalResult := mrNo;
end;

procedure TVCSYes2AllDlg.btnCancelClick(Sender: TObject);
begin
  CheckBoxChecked := CheckBox1.Checked;
  ModalResult := mrCancel;
end;

procedure TVCSYes2AllDlg.FormCreate(Sender: TObject);
begin
  try
    Image1.Picture.Icon.Handle := LoadIcon(0, IDI_QUESTION);
    CheckBoxChecked := False;
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

procedure TVCSYes2AllDlg.CheckBox1Click(Sender: TObject);
begin
  if CheckBox1.Caption = JVCSRES_38Don39t_ask_me_further_about_this_file46 then 
  begin
    btnYes.Enabled := not CheckBox1.Checked;
    btnYesAll.Enabled := (not CheckBox1.Checked) and YesAllState;
  end;
end;

end.
