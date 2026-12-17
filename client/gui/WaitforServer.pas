unit WaitforServer;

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
  TVCSWaitforServer = class(TJVCSForm)
    Label1: TLabel;
    Image1: TImage;
    Label2: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  VCSWaitforServer: TVCSWaitforServer;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSBase;

{$R *.dfm}

procedure TVCSWaitforServer.FormCreate(Sender: TObject);
begin
  try
    Screen.Cursor := cSrvWaitCursor;
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

procedure TVCSWaitforServer.FormDestroy(Sender: TObject);
begin
  Screen.Cursor := crDefault;
end;

end.
