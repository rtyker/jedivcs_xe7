unit JVCSDockForm;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.ComCtrls;

type
  TJVCSDockableForm = class(TForm)
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
  protected
    procedure HandleThreadException(Sender: TObject; E: Exception; var AHandled: Boolean);
  public
    { Public declarations }
    procedure ShowAndDockToControl(NewDockSite: TWinControl;
      DropControl: TControl = nil; ControlSide: TAlign = alClient);
  end;

var
  JVCSDockableForm: TJVCSDockableForm;

implementation

uses
  JVCSTypes;

{$R *.dfm}

type
  TWinControlCracker = class(TWinControl);

procedure TJVCSDockableForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
{ //USc 15.09.2003 the dockhost should whats necessary when a client is removed
  //because calling ManualDock (Undock) here causes a FormShow of this form
  if (not Floating) and (not (HostDockSite is TPageControl)) then
    ManualDock(nil);
}
  if (not Floating) and Assigned(HostDockSite) then
    TWinControlCracker(HostDockSite).DoUnDock(nil, HostDockSite);  //self
end;

procedure TJVCSDockableForm.HandleThreadException(Sender: TObject; E: Exception; var AHandled: Boolean);
begin
  if (E is EJVCSClientRequestError) and (EJVCSClientRequestError(E).StatusCode = 403) then
    AHandled := True;
end;

procedure TJVCSDockableForm.ShowAndDockToControl(NewDockSite: TWinControl;
  DropControl: TControl = nil; ControlSide: TAlign = alClient);
begin
  if HostDockSite <> NewDockSite then
    ManualDock(NewDockSite, DropControl, ControlSide);
  Show;
  //#3404 Realign docked windows if windowstate is changed from hidden to visible
  if Assigned(HostDockSite) then
    HostDockSite.Realign;
end;

end.
