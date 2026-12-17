unit SrvAbout;

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  JVCSBaseAboutDialog, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, JvRichEdit;

type
  TJVCSSrvAbout = class(TJVCSBaseAboutDlg)
    procedure FormCreate(Sender: TObject);
    procedure PageControl1Change(Sender: TObject);
  private
    { Private declarations }
    FCreatedCredits: Boolean;
  protected
    function GetCredits: string;
    function GetVersionInformation(AwithFileDate: Boolean): string; override;
  public
    { Public declarations }
  end;

var
  JVCSSrvAbout: TJVCSSrvAbout;

procedure ShowSrvAboutForm;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    VCSCommon, SrvConst,
  ServerCryptInt, JVCSSrvResources;

{$R *.dfm}

procedure ShowSrvAboutForm;
begin
  JVCSSrvAbout := TJVCSSrvAbout.Create(Application);
  try
    JVCSSrvAbout.ShowModal;
  finally
    JVCSSrvAbout.Free;
  end;
end;

type
  TSrvAuthorDescRec = record
    SrvId: TSrvIdentifier;
    SrvPort: string[50];
    OriginalAuthor: string;
    OriginalAuthorEmail: string;
  end;

  TSrvComponentCreditsDescRec = record
    SrvId: TSrvIdentifier;
    SrvComponents: string;
  end;

const
  cSrvAuthorInfo: array [0..4] of TSrvAuthorDescRec =
  (
   (SrvId: svIdOraOci; SrvPort: 'Oracle';
     OriginalAuthor: 'Holger Dors'; OriginalAuthorEmail: 'dors@kittelberger.de'),
   (SrvId: svIdMSSQL; SrvPort: 'MSSQL';
     OriginalAuthor: 'Marco Gosselink'; OriginalAuthorEmail: 'mgosselink@zonnet.nl'),
   (SrvId: svIdMySQL; SrvPort: 'MySQL';
     OriginalAuthor: 'Ludo Brands'; OriginalAuthorEmail: 'freevcsmysql@free.fr'),
   (SrvId: svIdADO; SrvPort: 'ADO';
     OriginalAuthor: 'Pascal Lauret'; OriginalAuthorEmail: 'p.golem@wanadoo.fr'),
   (SrvId: svIdUIB; SrvPort: 'Firebird/Interbase/Yaffil';
     OriginalAuthor: 'Pierre Y.'; OriginalAuthorEmail: 'pierre.y@gmail.com')
  );

procedure TJVCSSrvAbout.FormCreate(Sender: TObject);
begin
  try
    inherited;
    {$IFDEF BETAVER}
    pnWarning.Visible := True;
    pnWarning.Caption := JVCSRES_Beta_Version;
    {$ENDIF BETAVER}
    Caption := Caption + ' (' + GetSrvPortFromId(cServerId) + ')';
    FCreatedCredits := False;
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

function TJVCSSrvAbout.GetCredits: string;
var
  I,J: Integer;
  S: string;
  CurrentMaintainer: string;
begin
  Result :=
    JVCSRES_Based_on_FreeVCS_server_source_by_Thomas_Hensle + #13 +
    '(freevcs@thensle.de) - http://www.freevcs.de' + #13 +
    #13 +
    JVCSRES_Based_on_ICS47MidWare_Components_38_SrvTst_Demo_Application + #13 +
    JVCSRES_169_2000_45_2004_by_Fran231ois_Piette_45_http584747www46overbyte46be + #13 + #13;

  for I := Low(cSrvAuthorInfo) to High(cSrvAuthorInfo) do
  begin
    S := Format(JVCSRES_37s_port_by + #13 + '  %s (%s)', [cSrvAuthorInfo[I].SrvPort,
      cSrvAuthorInfo[I].OriginalAuthor, cSrvAuthorInfo[I].OriginalAuthorEmail]);
    CurrentMaintainer := '';
    for J := Low(cSrvInfo) to High(cSrvInfo) do
      if cSrvInfo[J].SrvId = cSrvAuthorInfo[I].SrvId then
      begin
        CurrentMaintainer := cSrvInfo[J].SrvMaintainer;
        Break;
      end;
    if (CurrentMaintainer = '') or (CurrentMaintainer = 'not named') then //do not localize
      S := S + #13 + JVCSRES_currently_not_maintained
    else
      S := S + #13 + Format(JVCSRES_currently_maintained_by + #13 + '  %s', [CurrentMaintainer]);
    Result := Result + S;

    if I < High(cSrvAuthorInfo) then
      Result := Result + #13 + #13;
  end;
end;

function TJVCSSrvAbout.GetVersionInformation(AwithFileDate: Boolean): string;
var
  Msg: string;

  LFileName: string;
  SrvCryptVersion: Integer;
begin
  Msg := Format(JVCSRES_JEDI_VCS_Application_Server_4037s41_, [GetSrvVersionString(cServerId, False)])
    {$IFDEF BETAVER} + JVCSRES_Beta {$ENDIF} + #13;

  Msg := Msg + lblProductVersion.Caption + #13;

  if AwithFileDate then
  begin
    LFileName := Application.ExeName;
    Msg := Msg + Format(JVCSRES_Filedate58_37s, [DateTimeToStr(FileDateToDateTime(FileAge(LFileName)))])
           + #13;
  end;
  Msg := Msg + #13;

  Msg := Msg + JVCSRES_This_server_is_also_available_as_NT_service_application46 + #13#13;

  Msg := Msg + JVCSRES_Installed_versions58 + #13;

  SrvCryptVersion := fvcsCryptGetVersion;
  Msg := Msg + Format('ServerCrypt.dll (%d.%2.2d)', [SrvCryptVersion div 100,
    SrvCryptVersion mod 100]) + #13;

  Result := Msg;
end;

procedure TJVCSSrvAbout.PageControl1Change(Sender: TObject);
begin
  inherited;
  if (PageControl1.ActivePage = tsCredits) and (not FCreatedCredits) then
  begin
    Memo3.Lines.Text := GetCredits;
    FCreatedCredits := True;
  end;
end;

end.
