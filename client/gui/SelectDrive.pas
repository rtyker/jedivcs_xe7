unit SelectDrive;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, JvCombobox, JvDriveCtrls, JVCSForms;

type
  TVCSSelectDrive = class(TJVCSForm)
    Label1: TLabel;
    lblSearchFor: TLabel;
    Label3: TLabel;
    btnCancel: TButton;
    JvDriveCombo: TJvDriveCombo;
    Button1: TButton;
    procedure FormCreate(Sender: TObject);
    procedure Button1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    SelectedDrive: Char;
    procedure SetLabelCaption(const Value: string);
  end;

var
  VCSSelectDrive: TVCSSelectDrive;

implementation

{$IFDEF LANGUAGE}
uses
  JvGnugettext;
{$ENDIF LANGUAGE}

{$R *.dfm}

procedure TVCSSelectDrive.FormCreate(Sender: TObject);
begin
  try
    lblSearchFor.Caption := '';
    SelectedDrive := '#';
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectDrive.SetLabelCaption(const Value: string);
begin
  lblSearchFor.Caption := Value;
end;

//------------------------------------------------------------------------------

procedure TVCSSelectDrive.Button1Click(Sender: TObject);
begin
  SelectedDrive := JvDriveCombo.Drive;
  ModalResult := mrOk;
end;

end.
