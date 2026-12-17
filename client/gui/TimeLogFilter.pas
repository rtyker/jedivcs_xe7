unit TimeLogFilter;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ComCtrls, JVCSForms;

type
  TVCSTLFilter = class(TJVCSForm)
    Label1: TLabel;
    cbxUser: TComboBox;
    Label3: TLabel;
    Label4: TLabel;
    dtpStart: TDateTimePicker;
    dtpStop: TDateTimePicker;
    btnOK: TButton;
    btnCancel: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnOKClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    StartFilterValue,
    EndFilterValue: Double;
    UserFilterValue: string;
    procedure AddUser(const Value: string);
  end;

var
  VCSTLFilter: TVCSTLFilter;

implementation

{$IFDEF LANGUAGE}
uses
  JvGnugettext;
{$ENDIF LANGUAGE}

{$R *.dfm}

procedure TVCSTLFilter.FormCreate(Sender: TObject);
begin
  try
    StartFilterValue := 0;
    EndFilterValue := 0;
    UserFilterValue := '';
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

procedure TVCSTLFilter.FormShow(Sender: TObject);
begin
  if UserFilterValue <> '' then
    cbxUser.ItemIndex := cbxUser.Items.IndexOf(UserFilterValue)
  else
    cbxUser.ItemIndex := 0;
  dtpStart.Date := StartFilterValue;
  dtpStop.Date := EndFilterValue;
end;

procedure TVCSTLFilter.AddUser(const Value: string);
begin
  cbxUser.Items.Add(Value);
end;

procedure TVCSTLFilter.btnOKClick(Sender: TObject);
begin
  if cbxUser.ItemIndex > 0 then
    UserFilterValue := cbxUser.Items[cbxUser.ItemIndex]
  else
    UserFilterValue := '';
  StartFilterValue := dtpStart.Date;
  EndFilterValue := dtpStop.Date;
  ModalResult := mrOk;
end;

procedure TVCSTLFilter.btnCancelClick(Sender: TObject);
begin
  UserFilterValue := '';
  StartFilterValue := 0;
  EndFilterValue := 66000;
  ModalResult := mrCancel;
end;

end.
