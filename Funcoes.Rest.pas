unit Funcoes.Rest;

interface

uses
  FireDAC.Comp.Client, FireDAC.Stan.Def, FireDAC.Stan.Async, FireDAC.DApt;

type
  TDAOUteis = class
  public
    function AbrirConexao: TFDConnection;
  end;

implementation

{ TDAOService }

function TDAOUteis.AbrirConexao: TFDConnection;
begin
  Result := TFDConnection.Create(nil);
  try
    Result.ConnectionDefName             := 'MariaDB_eSec_Pool';
    Result.LoginPrompt                   := False;
    Result.ResourceOptions.AutoReconnect := True;
    Result.Connected                     := True;
  except
    Result.Free;
    raise;
  end;
end;

end.

