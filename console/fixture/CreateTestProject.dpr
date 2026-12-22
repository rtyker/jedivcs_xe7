program CreateTestProject;
{ Creates a disposable test project for JEDI VCS console regression testing.
  Uses the client protocol classes from common\ to create:
  - Project with accented name/description
  - Family files (.pas + .dfm) for family 3 (Delphi forms)
  - Hidden module
  - Label with accented description
}

{$APPTYPE CONSOLE}

{$I jedi.inc}
{$I compopt.inc}

uses
  SysUtils, Classes,
  JVCSConnect, JVCSClientObj, JVCSNewClientObj, JVCSTypes, JVCSClientConsts,
  JVCSClientFunctions;

var
  Connection: TJVCSConnection;
  AddProject: TJVCSAddNewProject;
  AddModule: TJVCSAddNewModule;
  HideModule: TJVCSHideUnhideModule;
  AddLabel: TJVCSAddUpdateLabel;
  GetLabels: TJVCSGetLabels;
  GetProjectId: TJVCSGetProjectId;
  ProjectID: Integer;
  TestProjectName: string;
  TestModulePath: string;
  LabelID: Integer;
  LabelName: string;
  I: Integer;

function CreateTestFiles: Boolean;
var
  PasContent, DfmContent: string;
  PasFile, DfmFile: string;
  HiddenPasFile, HiddenDfmFile: string;
  AccentedPasFile, AccentedDfmFile: string;
begin
  Result := False;
  TestModulePath := 'c:\teste_jvcs\';

  if not DirectoryExists(TestModulePath) then
    ForceDirectories(TestModulePath);

  { Normal module: modulo_teste.pas + modulo_teste.dfm }
  PasFile := TestModulePath + 'modulo_teste.pas';
  PasContent := 'unit modulo_teste;' + sLineBreak +
                '' + sLineBreak +
                'interface' + sLineBreak +
                '' + sLineBreak +
                'uses' + sLineBreak +
                '  SysUtils, Classes;' + sLineBreak +
                '' + sLineBreak +
                'type' + sLineBreak +
                '  TModuloTeste = class' + sLineBreak +
                '  public' + sLineBreak +
                '    procedure Executar;' + sLineBreak +
                '  end;' + sLineBreak +
                '' + sLineBreak +
                'implementation' + sLineBreak +
                '' + sLineBreak +
                'procedure TModuloTeste.Executar;' + sLineBreak +
                'begin' + sLineBreak +
                '  WriteLn(''Modulo de teste executado'');' + sLineBreak +
                'end;' + sLineBreak +
                '' + sLineBreak +
                'end.';
  with TFileStream.Create(PasFile, fmCreate) do
    try
      Write(PasContent[1], Length(PasContent));
    finally
      Free;
    end;

  DfmFile := TestModulePath + 'modulo_teste.dfm';
  DfmContent := 'object FormModuloTeste: TFormModuloTeste' + sLineBreak +
                '  Left = 0' + sLineBreak +
                '  Top = 0' + sLineBreak +
                '  Caption = ''Modulo de Teste''' + sLineBreak +
                '  ClientHeight = 200' + sLineBreak +
                '  ClientWidth = 300' + sLineBreak +
                'end';
  with TFileStream.Create(DfmFile, fmCreate) do
    try
      Write(DfmContent[1], Length(DfmContent));
    finally
      Free;
    end;

  { Hidden module: modulo_oculto.pas + modulo_oculto.dfm }
  HiddenPasFile := TestModulePath + 'modulo_oculto.pas';
  PasContent := 'unit modulo_oculto;' + sLineBreak +
                '' + sLineBreak +
                'interface' + sLineBreak +
                '' + sLineBreak +
                'implementation' + sLineBreak +
                '' + sLineBreak +
                'end.';
  with TFileStream.Create(HiddenPasFile, fmCreate) do
    try
      Write(PasContent[1], Length(PasContent));
    finally
      Free;
    end;

  HiddenDfmFile := TestModulePath + 'modulo_oculto.dfm';
  DfmContent := 'object FormModuloOculto: TFormModuloOculto' + sLineBreak +
                '  Left = 0' + sLineBreak +
                '  Top = 0' + sLineBreak +
                '  Caption = ''Modulo Oculto''' + sLineBreak +
                '  ClientHeight = 100' + sLineBreak +
                '  ClientWidth = 200' + sLineBreak +
                'end';
  with TFileStream.Create(HiddenDfmFile, fmCreate) do
    try
      Write(DfmContent[1], Length(DfmContent));
    finally
      Free;
    end;

  { Accented module: modulo_accentuado.pas + modulo_accentuado.dfm }
  AccentedPasFile := TestModulePath + 'modulo_accentuado.pas';
  PasContent := 'unit modulo_accentuado;' + sLineBreak +
                '' + sLineBreak +
                'interface' + sLineBreak +
                '' + sLineBreak +
                'uses' + sLineBreak +
                '  SysUtils, Classes;' + sLineBreak +
                '' + sLineBreak +
                'type' + sLineBreak +
                '  TModuloAcentuado = class' + sLineBreak +
                '  public' + sLineBreak +
                '    procedure Criacao;' + sLineBreak +  { accented in comment }
                '  end;' + sLineBreak +
                '' + sLineBreak +
                'implementation' + sLineBreak +
                '' + sLineBreak +
                'procedure TModuloAcentuado.Criacao;' + sLineBreak +
                'begin' + sLineBreak +
                '  WriteLn(''Criacao do modulo acentuado'');' + sLineBreak +  { accented in comment }
                'end;' + sLineBreak +
                '' + sLineBreak +
                'end.';
  with TFileStream.Create(AccentedPasFile, fmCreate) do
    try
      Write(PasContent[1], Length(PasContent));
    finally
      Free;
    end;

  AccentedDfmFile := TestModulePath + 'modulo_accentuado.dfm';
  DfmContent := 'object FormModuloAcentuado: TFormModuloAcentuado' + sLineBreak +
                '  Left = 0' + sLineBreak +
                '  Top = 0' + sLineBreak +
                '  Caption = ''Modulo Acentuado''' + sLineBreak +
                '  ClientHeight = 150' + sLineBreak +
                '  ClientWidth = 250' + sLineBreak +
                'end';
  with TFileStream.Create(AccentedDfmFile, fmCreate) do
    try
      Write(DfmContent[1], Length(DfmContent));
    finally
      Free;
    end;

  Result := True;
end;

begin
  try
    Writeln('=== JEDI VCS Test Project Creator ===');
    Writeln;

    { Create test files on disk }
    Writeln('Creating test files...');
    if not CreateTestFiles then
    begin
      Writeln('ERROR: Failed to create test files');
      Halt(1);
    end;
    Writeln('Test files created at c:\teste_jvcs\');
    Writeln;

    { Connect to server }
    Connection := TJVCSConnection.Create(nil);
    try
      Connection.Server := '127.0.0.1';
      Connection.Port := '2106';
      Connection.UserName := 'anderson';
      Connection.UserPassword := 'qwertyuiop';
      Connection.Active := True;
      Writeln('Connected to server: ', Connection.ServerType, ' v.', Connection.ServerVersion);
      Writeln('Login message: ', Connection.LoginMessage);
      Writeln('UserID: ', Connection.UserID);
      Writeln;

      { Create new project with accented name and description }
      TestProjectName := 'ProjetoTesteJVCS_' + FormatDateTime('yyyymmdd_hhnnss', Now);
      Writeln('Creating project: ', TestProjectName);

      AddProject := TJVCSAddNewProject.Create(nil);
      try
        AddProject.UserID := Connection.UserID;
        AddProject.ProjectName := TestProjectName;
        AddProject.Description := 'Projeto de teste com acentuacao: Criacao, Modulo, Label';
        Connection.SendRequest(AddProject);
        Writeln('Project created: IsNew=', AddProject.IsNewProject, ', ProjectID=', AddProject.ProjectID);
        ProjectID := AddProject.ProjectID;
      finally
        AddProject.Free;
      end;

      { Get project ID by name to verify }
      GetProjectId := TJVCSGetProjectId.Create(nil);
      try
        GetProjectId.ProjectName := TestProjectName;
        Connection.SendRequest(GetProjectId);
        Writeln('GetProjectId: ProjectID=', GetProjectId.ProjectID, ', Deleted=', GetProjectId.ProjectDeleted);
        ProjectID := GetProjectId.ProjectID;
      finally
        GetProjectId.Free;
      end;

      { Add normal module (family 3 = Delphi forms) }
      Writeln('Adding normal module...');
      AddModule := TJVCSAddNewModule.Create(nil);
      try
        AddModule.ProjectID := ProjectID;
        AddModule.UserID := Connection.UserID;
        AddModule.ModuleFullName := 'c:\teste_jvcs\modulo_teste.pas';
        AddModule.Flags := 0;
        AddModule.Description := 'Modulo de teste normal - Added to archive: ' + DateTimeToStr(Now);
        Connection.SendRequest(AddModule);
        Writeln('Module added: IsNew=', AddModule.IsNewModule, ', ModuleID=', AddModule.ModuleID);
        for I := 0 to AddModule.OutputItemCount - 1 do
          Writeln('  Output: ProjectID=', AddModule.OutputItems[I].ProjectID);
      finally
        AddModule.Free;
      end;

      { Add hidden module }
      Writeln('Adding hidden module...');
      AddModule := TJVCSAddNewModule.Create(nil);
      try
        AddModule.ProjectID := ProjectID;
        AddModule.UserID := Connection.UserID;
        AddModule.ModuleFullName := 'c:\teste_jvcs\modulo_oculto.pas';
        AddModule.Flags := 0;
        AddModule.Description := 'Modulo oculto - Added to archive: ' + DateTimeToStr(Now);
        Connection.SendRequest(AddModule);
        Writeln('Hidden module added: IsNew=', AddModule.IsNewModule, ', ModuleID=', AddModule.ModuleID);
        { Hide it }
        HideModule := TJVCSHideUnhideModule.Create(nil);
        try
          HideModule.ProjectID := ProjectID;
          HideModule.ModuleID := AddModule.ModuleID;
          HideModule.UserID := Connection.UserID;
          HideModule.Hide := True;
          Connection.SendRequest(HideModule);
          Writeln('Module hidden: Success=', HideModule.Success);
        finally
          HideModule.Free;
        end;
      finally
        AddModule.Free;
      end;

      { Add accented module }
      Writeln('Adding accented module...');
      AddModule := TJVCSAddNewModule.Create(nil);
      try
        AddModule.ProjectID := ProjectID;
        AddModule.UserID := Connection.UserID;
        AddModule.ModuleFullName := 'c:\teste_jvcs\modulo_accentuado.pas';
        AddModule.Flags := 0;
        AddModule.Description := 'Modulo com acentuacao: Criacao, Acao, Opcao - Added to archive: ' + DateTimeToStr(Now);
        Connection.SendRequest(AddModule);
        Writeln('Accented module added: IsNew=', AddModule.IsNewModule, ', ModuleID=', AddModule.ModuleID);
      finally
        AddModule.Free;
      end;

      { Create label }
      LabelName := 'LabelTeste_' + FormatDateTime('yyyymmdd_hhnnss', Now);
      Writeln('Creating label: ', LabelName);
      AddLabel := TJVCSAddUpdateLabel.Create(nil);
      try
        AddLabel.LabelID := 0;  { new label }
        AddLabel.LabelName := LabelName;
        AddLabel.Description := 'Label de teste com acentuacao: Criacao, Verificacao, Opcao';
        Connection.SendRequest(AddLabel);
        Writeln('Label created: NewLabel=', AddLabel.NewLabel, ', NewLabelID=', AddLabel.NewLabelID);
        LabelID := AddLabel.NewLabelID;
      finally
        AddLabel.Free;
      end;

      { Verify label exists }
      GetLabels := TJVCSGetLabels.Create(nil);
      try
        Connection.SendRequest(GetLabels);
        for I := 0 to GetLabels.OutputItemCount - 1 do
          if SameText(GetLabels.OutputItems[I].LabelName, LabelName) then
          begin
            Writeln('Label verified: ID=', GetLabels.OutputItems[I].LabelID, ', Name=', GetLabels.OutputItems[I].LabelName);
            Break;
          end;
      finally
        GetLabels.Free;
      end;

      Writeln;
      Writeln('=== Test project created successfully ===');
      Writeln('Project: ', TestProjectName, ' (ID: ', ProjectID, ')');
      Writeln('Label: ', LabelName, ' (ID: ', LabelID, ')');
      Writeln('Test files location: c:\teste_jvcs\');
      Writeln;
      Writeln('Use this project for console regression testing.');
      Writeln('To clean up: delete project ', ProjectID, ' from the archive.');

    finally
      Connection.Active := False;
      Connection.Free;
    end;

  except
    on E: Exception do
    begin
      Writeln('[', E.ClassName, '] ', E.Message);
      Halt(1);
    end;
  end;
end.