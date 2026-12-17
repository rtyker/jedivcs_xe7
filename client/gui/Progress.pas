unit Progress;

// Added by F. Libaud
{$ifdef FPC}
  {$MODE DELPHI}
{$endif}

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ComCtrls, Vcl.Buttons, Vcl.ExtCtrls, JVCSForms;

type
  TVCSProgress = class(TJVCSForm)
    Panel1: TPanel;
    ProgressBar1: TProgressBar;
    Label1: TLabel;
    procedure spBtnCancelClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    { Private-Deklarationen }
    FAction: TNotifyEvent;
    FExecutedAction: Boolean;
  public
    { Public-Deklarationen }
    ProgrCancel: Boolean;
    procedure SetText(Value: string);
    procedure SetPBMax(Value: Integer);
    procedure SetPBStepIt;
    procedure SetPBPos(Value: Integer);
    procedure EnableCancel(Value: Boolean);
    procedure ShowAndRunAction(Value: TNotifyEvent);
  end;

var
  VCSProgress: TVCSProgress;

implementation

{$IFDEF LANGUAGE}
uses
  JvGnugettext;
{$ENDIF LANGUAGE}

{$R *.dfm}

procedure TVCSProgress.FormCreate(Sender: TObject);
begin
  try
    //  spBtnCancel.Enabled := false;
    ProgrCancel := False;
    FAction := nil;
    FExecutedAction := False;
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

//------------------------------------------------------------------------------

procedure TVCSProgress.SetText(Value: string);
begin
  Label1.Caption := Value;
end;

//------------------------------------------------------------------------------

procedure TVCSProgress.SetPBMax(Value: Integer);
begin
  ProgressBar1.Max := Value;
end;

//------------------------------------------------------------------------------

procedure TVCSProgress.SetPBStepIt;
begin
  ProgressBar1.StepIt;
end;

//------------------------------------------------------------------------------

procedure TVCSProgress.SetPBPos(Value: Integer);
begin
  ProgressBar1.Position := Value;
end;

//------------------------------------------------------------------------------

procedure TVCSProgress.EnableCancel(Value: Boolean);
begin
  //  spBtnCancel.Enabled := Value;
end;

//------------------------------------------------------------------------------

procedure TVCSProgress.spBtnCancelClick(Sender: TObject);
begin
  ProgrCancel := True;
end;

procedure TVCSProgress.ShowAndRunAction(Value: TNotifyEvent);
begin
  FAction := Value;
  FExecutedAction := False;
  ShowModal;
end;

procedure TVCSProgress.FormActivate(Sender: TObject);
begin
  if Assigned(FAction) and (not FExecutedAction) then
  begin
    FExecutedAction := True;
    try
      FAction(Self);
    finally
      PostMessage(Handle, WM_CLOSE, 0, 0);
    end;
  end;
end;

end.
