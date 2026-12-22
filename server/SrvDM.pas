unit SrvDM;

// DataModule principal do servidor: a conexao Oracle (FireDAC) usada por
// todas as queries. O DM original do projeto D7 nao existe mais; este foi
// criado no port para XE7.

interface

uses
  System.SysUtils,
  FireDAC.Stan.Def,
  FireDAC.Phys.Oracle,
  FireDAC.DApt,
  FireDAC.Comp.Client;

type
  TDMMain = class(TObject)
  public
    SQLConn: TFDConnection;
    constructor Create;
    destructor Destroy; override;
  end;

var
  DMMain: TDMMain;

implementation

constructor TDMMain.Create;
begin
  inherited;
  Randomize; // preenchimento da cripto (CryptEncrypt1) usa Random
  SQLConn := TFDConnection.Create(nil);
  SQLConn.DriverName := 'Ora';
  SQLConn.LoginPrompt := False;
end;

destructor TDMMain.Destroy;
begin
  FreeAndNil(SQLConn);
  inherited;
end;

initialization
  DMMain := TDMMain.Create;

finalization
  DMMain.Free;

end.
