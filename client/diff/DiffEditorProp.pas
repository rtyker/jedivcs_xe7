unit DiffEditorProp;

{$I jedi.inc}
{$I compopt.inc}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.Buttons, Vcl.ExtCtrls, Vcl.StdCtrls, JvCombobox, JvColorCombo, Vcl.Mask, JvMaskEdit,
  JvSpin, JVCSForms;

type
  Tfm_EditorProp = class(TJVCSForm)
    Label1: TLabel;
    speMaxUndo: TJvSpinEdit;
    Label4: TLabel;
    speLineSpacing: TJvSpinEdit;
    Label3: TLabel;
    speRightEdge: TJvSpinEdit;
    Label2: TLabel;
    pnEditorFont: TPanel;
    speFont: TSpeedButton;
    FontDialog1: TFontDialog;
    btnOK: TButton;
    btnCancel: TButton;
    cbEnableLeftEditor: TCheckBox;
    cbEnableRightEditor: TCheckBox;
    cocbxWinBack: TJvColorComboBox;
    cocbxSelFore: TJvColorComboBox;
    cocbxSelBack: TJvColorComboBox;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    cocbxText: TJvColorComboBox;
    Label8: TLabel;
    Label9: TLabel;
    speTabWidth: TJvSpinEdit;
    Label10: TLabel;
    procedure speFontClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure cocbxWinBackChange(Sender: TObject);
    procedure cocbxSelForeChange(Sender: TObject);
    procedure cocbxSelBackChange(Sender: TObject);
    procedure cocbxTextChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    { Private declarations }
    FShowShowCalled: Boolean;
    cWinBack: TColor;
    cSelFore: TColor;
    cSelBack: TColor;
    cText: TColor;
  public
    { Public declarations }
  end;

var
  fm_EditorProp: Tfm_EditorProp;

implementation

uses
  {$IFDEF LANGUAGE}    JvGnugettext, {$ENDIF LANGUAGE}    DiffMain, DiffHelp;

{$R *.dfm}

procedure Tfm_EditorProp.FormShow(Sender: TObject);
begin
  if not FShowShowCalled then
  begin
    FShowShowCalled := True;
    pnEditorFont.Font.Color := fm_Main.mwceSource.Font.Color;
    pnEditorFont.Color := fm_Main.mwceSource.Color;
    cWinBack := fm_Main.mwceSource.Color;
    cText := fm_Main.mwceSource.Font.Color;
    cSelFore := fm_Main.mwceSource.SelectedColor.Foreground;
    cSelBack := fm_Main.mwceSource.SelectedColor.Background;
    cocbxWinBack.ColorValue := cWinBack;
    cocbxText.ColorValue := cText;
    cocbxSelFore.ColorValue := cSelFore;
    cocbxSelBack.ColorValue := cSelBack;
  end;
end;

procedure Tfm_EditorProp.cocbxWinBackChange(Sender: TObject);
begin
  if FShowShowCalled then
  begin
    fm_Main.mwceSource.Color := cocbxWinBack.ColorValue;
    fm_Main.mwceTarget.Color := fm_Main.mwceSource.Color;
    pnEditorFont.Color := fm_Main.mwceSource.Color;
  end;
end;

procedure Tfm_EditorProp.cocbxTextChange(Sender: TObject);
begin
  if FShowShowCalled then
  begin
    fm_Main.mwceSource.Font.Color := cocbxText.ColorValue;
    fm_Main.mwceTarget.Font.Color := fm_Main.mwceSource.Font.Color;
    pnEditorFont.Font.Color := cocbxText.ColorValue;
  end;
end;

procedure Tfm_EditorProp.cocbxSelForeChange(Sender: TObject);
begin
  if FShowShowCalled then
  begin
    fm_Main.mwceSource.SelectedColor.Foreground := cocbxSelFore.ColorValue;
    fm_Main.mwceTarget.SelectedColor.Foreground :=
      fm_Main.mwceSource.SelectedColor.Foreground;
  end;
end;

procedure Tfm_EditorProp.cocbxSelBackChange(Sender: TObject);
begin
  if FShowShowCalled then
  begin
    fm_Main.mwceSource.SelectedColor.Background := cocbxSelBack.ColorValue;
    fm_Main.mwceTarget.SelectedColor.Background :=
      fm_Main.mwceSource.SelectedColor.Background;
  end;
end;

procedure Tfm_EditorProp.speFontClick(Sender: TObject);
begin
  FontDialog1.Font.Assign(pnEditorFont.Font);
  if FontDialog1.Execute then
  begin
    pnEditorFont.Font.Assign(FontDialog1.Font);
    pnEditorFont.Caption := pnEditorFont.Font.Name + ', ' +
      IntToStr(pnEditorFont.Font.Size) + ' pt';
  end;
end;

procedure Tfm_EditorProp.btnCancelClick(Sender: TObject);
begin
  fm_Main.mwceSource.Color := cWinBack;
  fm_Main.mwceTarget.Color := fm_Main.mwceSource.Color;
  fm_Main.mwceSource.Font.Color := cText;
  fm_Main.mwceTarget.Font.Color := fm_Main.mwceSource.Font.Color;
  fm_Main.mwceSource.SelectedColor.Foreground := cSelFore;
  fm_Main.mwceTarget.SelectedColor.Foreground :=
    fm_Main.mwceSource.SelectedColor.Foreground;
  fm_Main.mwceSource.SelectedColor.Background := cSelBack;
  fm_Main.mwceTarget.SelectedColor.Background :=
    fm_Main.mwceSource.SelectedColor.Background;
  ModalResult := mrCancel;
end;

procedure Tfm_EditorProp.FormCreate(Sender: TObject);
begin
  try
    FShowShowCalled := False;
  finally
    {$IFDEF LANGUAGE}
    //Translate form
    TranslateComponent(Self);
    {$ENDIF LANGUAGE}
  end;
end;

procedure Tfm_EditorProp.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  // set TForm.KeyPreview := true !
  if Key = VK_F1 then
    ShowHelpContext(Application, IDH_jvcsdiff_editor_properties);
end;

end.
