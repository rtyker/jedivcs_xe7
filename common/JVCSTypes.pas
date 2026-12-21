unit JVCSTypes;

{$I jedi.inc}

interface

uses
  System.SysUtils, System.Classes;

type
  EJVCSClient = class(Exception);

  EJVCSClientRequestError = class(EJVCSClient)
  private
    FStatusCode: Integer;
  public
    constructor Create(const Msg: string; AStatusCode: Integer);
    constructor CreateFmt(const Msg: string; const Args: array of const;
      AStatusCode: Integer);
    property StatusCode: Integer read FStatusCode;
  end;

  JVCSString1 = string[1];
  JVCSString10 = string[10];
  JVCSString20 = string[20];
  JVCSString50 = string[50];
  JVCSString100 = string[100];
  JVCSString200 = string[200];
  JVCSString250 = string[250];
  JVCSString255 = string[255];

  PUserData = ^TUserData;
  TUserData = record
    UserID: Integer;
    TransactionID: Integer;
  end;

implementation

constructor EJVCSClientRequestError.Create(const Msg: string; AStatusCode: Integer);
begin
  FStatusCode := AStatusCode;
  inherited Create(Msg);
end;

constructor EJVCSClientRequestError.CreateFmt(const Msg: string; const Args: array of const;
  AStatusCode: Integer);
begin
  FStatusCode := AStatusCode;
  inherited CreateFmt(Msg, Args);
end;

end.
