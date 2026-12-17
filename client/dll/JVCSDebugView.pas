unit JVCSDebugView;

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, JvComponent, JvLED;

type
  TfmClientDebugView = class(TForm)
    memRunList: TMemo;
    Panel1: TPanel;
    btnShowRunning: TButton;
    btnShowStatistics: TButton;
    cboxStatisticSort: TComboBox;
    JvTransLED1: TJvLED;
    Timer1: TTimer;
    lbRunCount: TLabel;
    Label1: TLabel;
    procedure btnShowRunningClick(Sender: TObject);
    procedure btnShowStatisticsClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  fmClientDebugView: TfmClientDebugView;

procedure CreateClientDebugView;

implementation

{$R *.dfm}

uses
  JVCSDebug;

const
  ClientObjectBoolStrs: array [0..1] of string = ('               ', ' [ClientObject]');

procedure CreateClientDebugView;
begin
  if not Assigned(fmClientDebugView) then
    fmClientDebugView := TfmClientDebugView.Create(Application);
  fmClientDebugView.Show;
end;

procedure TfmClientDebugView.btnShowRunningClick(Sender: TObject);
var
  I: Integer;
begin
  memRunList.Lines.Clear;
  for I := 0 to Pred(FunctionDebugList.RunningCount) do
    with FunctionDebugList.RunningItems[I] do
      memRunList.Lines.Add(Format('%s%s runs since %.3f s', [FunctionCode,
        ClientObjectBoolStrs[Integer(ClientObject)], (Now - Start) * 86400]));
end;

procedure TfmClientDebugView.btnShowStatisticsClick(Sender: TObject);
var
  I: Integer;
begin
  memRunList.Lines.Clear;
  FunctionDebugList.StatisticSort := TStatisticSort(cboxStatisticSort.ItemIndex);
  for I := 0 to Pred(FunctionDebugList.StatisticCount) do
    with FunctionDebugList.StatisticItems[I] do
      memRunList.Lines.Add(Format('%-40s%s Runs: %4d Min/Avg./Max Runtime: %5.3f/%5.3f/%5.3f s',
        [FunctionCode, ClientObjectBoolStrs[Integer(ClientObject)], Runs,
          MinRunTime * 86400, (RunTime / Runs) * 86400, MaxRunTime * 86400]));
end;

procedure TfmClientDebugView.Timer1Timer(Sender: TObject);
begin
  if FunctionDebugList.RunningCount > 0 then
    JvTransLED1.ColorOn := clRed
  else
    JvTransLED1.ColorOn := clLime;
  lbRunCount.Caption := IntToStr(FunctionDebugList.RunningCount);
end;

end.
