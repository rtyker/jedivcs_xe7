unit Plugins;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Buttons, JVCSForms;

type
  TVCSPlugin = class(TJVCSForm)
    Panel1: TPanel;
    Panel2: TPanel;
    lbPlugIns: TListBox;
    btnConfigure: TButton;
    btnClose: TButton;
    memDescr: TMemo;
    Splitter1: TSplitter;
    pnAuthor: TPanel;
    Help: TSpeedButton;
    lblVersion: TLabel;
    pnlCopyRight: TPanel;
    pnID: TPanel;
    procedure lbPlugInsClick(Sender: TObject);
    procedure btnConfigureClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  VCSPlugin: TVCSPlugin;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    ProjAdmin, VCSBase,
  VCSProcBase, JVCSGUIClientResources;

{$R *.dfm}

procedure TVCSPlugin.FormShow(Sender: TObject);
begin
  lblVersion.Caption := JVCSRES_JVCL_Plugin_Manager;
end;

procedure TVCSPlugin.lbPlugInsClick(Sender: TObject);
begin
  if lbPlugIns.ItemIndex = -1 then 
    Exit;
  pnAuthor.Caption :=
    VCSProjAdmin.uilPluginManager1.Plugins[lbPlugIns.ItemIndex].Author;
  pnlCopyRight.Caption :=
    VCSProjAdmin.uilPluginManager1.Plugins[lbPlugIns.ItemIndex].Copyright;
  pnID.Caption :=
    VCSProjAdmin.uilPluginManager1.Plugins[lbPlugIns.ItemIndex].PlugInID;
  memDescr.Lines.Clear;
  memDescr.Lines.Add(VCSProjAdmin.uilPluginManager1.Plugins[lbPlugIns.ItemIndex].Description);
end;

procedure TVCSPlugin.btnConfigureClick(Sender: TObject);
begin
  if lbPlugIns.ItemIndex = -1 then 
    Exit;
  VCSProjAdmin.uilPluginManager1.Plugins[lbPlugIns.ItemIndex].Configure;
end;

procedure TVCSPlugin.HelpClick(Sender: TObject);
begin
  PerformHelpCommand(Application, IDH_Plug_In_s);
end;

procedure TVCSPlugin.FormCreate(Sender: TObject);
begin
  try
    Constraints.MinHeight := MulDiv(200, PixelsPerInch, 96);
    Constraints.MinWidth := MulDiv(350, PixelsPerInch, 96);
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

end.
