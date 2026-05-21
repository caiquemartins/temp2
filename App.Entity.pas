unit app.entity;

interface

uses
  System.SysUtils
  {$IFDEF PAS2JS}
  , JS
  {$ENDIF}
  ;

type
  TRetorno = class
  private
    FId: Integer;
    FTag: Integer;
    FRetorno: string;
    FMensagem: string;
    procedure SetId(Value: Integer);
  public
    constructor Create; overload;
    constructor Create(AId: Integer; ATag: Integer; const ARetorno, AMensagem: string); overload;
    class function CreateWithError(const AMensagem: string): TRetorno;
  published
    property Id      : Integer read FId       write SetId;
    property Tag     : Integer read FTag      write FTag;
    property Retorno : string  read FRetorno  write FRetorno;
    property Mensagem: string  read FMensagem write FMensagem;
  end;

  TParamTipo = (
    ptString,
    ptInteger,
    ptFloat,
    ptBoolean,
    ptNull
  );

  TParam = class
  private
    FId   : string;
    FTipo : TParamTipo;
    FValor: string;
  public
    constructor Create(const AId: string; ATipo: TParamTipo; const AValor: string);
    function ToJsonPair: string;
  published
    property Id   : string     read FId    write FId;
    property Tipo : TParamTipo read FTipo  write FTipo;
    property Valor: string     read FValor write FValor;
  end;

  TEnvio = class
  private
    FEntity    : string;
    FFuncao    : string;
    FParametros: string;
    FTemPares  : Boolean;
  public
    constructor Create;
    procedure Add(const AId: string; ATipo: TParamTipo; const AValor: string);
    procedure Clear;
    {$IFDEF PAS2JS}
    function ToJSObject: TJSObject;
    {$ENDIF}
  published
    property Entity    : string read FEntity     write FEntity;
    property Funcao    : string read FFuncao      write FFuncao;
    property Parametros: string read FParametros write FParametros;
  end;

  TEntity = class
  public
    Marcador: string;
    Ent     : string;
    Serv    : string;
  end;

  TEndpoint = class
  public
    Marcador: string;
    Serv    : string;
    Params  : string;
  end;

implementation

{ TRetorno }

constructor TRetorno.Create;
begin
  inherited Create;
  FId       := 0;
  FTag      := 0;
  FRetorno  := '';
  FMensagem := '';
end;

constructor TRetorno.Create(AId, ATag: Integer; const ARetorno, AMensagem: string);
begin
  inherited Create;
  FId       := AId;
  FTag      := ATag;
  FRetorno  := ARetorno;
  FMensagem := AMensagem;
end;

class function TRetorno.CreateWithError(const AMensagem: string): TRetorno;
begin
  Result          := TRetorno.Create;
  Result.Id       := -1;
  Result.Tag      := 0;
  Result.Retorno  := '[]';
  Result.Mensagem := AMensagem;
end;

procedure TRetorno.SetId(Value: Integer);
begin
  FId := Value;
end;

{ TParam }

constructor TParam.Create(const AId: string; ATipo: TParamTipo; const AValor: string);
begin
  inherited Create;
  FId    := AId;
  FTipo  := ATipo;
  FValor := AValor;
end;

function TParam.ToJsonPair: string;
var
  sValorJson: string;
begin
  case FTipo of
    ptString : sValorJson := '"' + FValor.Replace('\', '\\').Replace('"', '\"') + '"';
    ptInteger: sValorJson := FValor;
    ptFloat  : sValorJson := FValor.Replace(',', '.');
    ptBoolean: sValorJson := LowerCase(FValor);
    ptNull   : sValorJson := 'null';
  end;

  Result := Format('"%s": %s', [FId, sValorJson]);
end;

{ TEnvio }

constructor TEnvio.Create;
begin
  inherited Create;
  Clear;
end;

procedure TEnvio.Add(const AId: string; ATipo: TParamTipo; const AValor: string);
var
  sPar      : string;
  sValorJson: string;
begin
  case ATipo of
    ptString : sValorJson := '"' + AValor.Replace('\', '\\').Replace('"', '\"') + '"';
    ptInteger: sValorJson := AValor;
    ptFloat  : sValorJson := AValor.Replace(',', '.');
    ptBoolean: sValorJson := LowerCase(AValor);
    ptNull   : sValorJson := 'null';
  end;

  sPar := Format('"%s": %s', [AId, sValorJson]);

  if FTemPares then
    FParametros := Copy(FParametros, 1, Length(FParametros) - 1) + ', ' + sPar + '}'
  else
  begin
    FParametros := '{' + sPar + '}';
    FTemPares   := True;
  end;
end;

procedure TEnvio.Clear;
begin
  FParametros := '{}';
  FTemPares   := False;
end;

{$IFDEF PAS2JS}
function TEnvio.ToJSObject: TJSObject;
var
  obj: TJSObject;
begin
  obj               := TJSObject.New;
  obj['Entity']     := FEntity;
  obj['Funcao']     := FFuncao;
  obj['Parametros'] := FParametros;
  Result            := obj;
end;
{$ENDIF}

end.
