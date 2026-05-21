unit app.entity.web;

// =============================================================================
//  app.entity.web  —  entidades para TMS Web Core (PAS2JS)
//
//  Campos públicos diretos (sem prefixo "F") garantem que o compilador PAS2JS
//  serialize os nomes corretos ao enviar objetos via XData.
// =============================================================================

interface

uses
  JS,
  app.types, system.sysutils;

type

  // ===========================================================================
  //  TRetorno — envelope de resposta do servidor
  //  Campos públicos diretos para serialização correta no PAS2JS
  // ===========================================================================
  TRetorno = class
  public
    Id      : Integer;
    Tag     : Integer;
    Retorno : string;
    Mensagem: string;

    constructor Create; overload;
    constructor Create(AId: Integer; ATag: Integer;
      const ARetorno, AMensagem: string); overload;

    class function CreateWithError(const AMensagem: string): TRetorno;

    procedure Clear;
  end;

  // ===========================================================================
  //  TEnvioWeb — envelope de envio para IBffService.ExecutaGenerico
  //  Campos públicos diretos evitam o prefixo "F" na serialização JS
  // ===========================================================================
  TEnvioWeb = class
  private
    FTemPares: Boolean;
  public
    Entity    : string;
    Funcao    : string;
    Parametros: string;

    constructor Create;

    procedure Add(const AId: string; ATipo: TParamTipo; const AValor: string);
    procedure Clear;

    function ToJSObject: TJSObject;
  end;

implementation

{ TRetorno }

constructor TRetorno.Create;
begin
  inherited Create;
  Id       := 0;
  Tag      := 0;
  Retorno  := '';
  Mensagem := '';
end;

constructor TRetorno.Create(AId, ATag: Integer;
  const ARetorno, AMensagem: string);
begin
  inherited Create;
  Id       := AId;
  Tag      := ATag;
  Retorno  := ARetorno;
  Mensagem := AMensagem;
end;

class function TRetorno.CreateWithError(const AMensagem: string): TRetorno;
begin
  Result          := TRetorno.Create;
  Result.Id       := -1;
  Result.Tag      := 0;
  Result.Retorno  := '[]';
  Result.Mensagem := AMensagem;
end;

procedure TRetorno.Clear;
begin
  Id       := 0;
  Tag      := 0;
  Retorno  := '';
  Mensagem := '';
end;

{ TEnvioWeb }

constructor TEnvioWeb.Create;
begin
  inherited Create;
  Clear;
end;

procedure TEnvioWeb.Clear;
begin
  Entity     := '';
  Funcao     := '';
  Parametros := '{}';
  FTemPares  := False;
end;

procedure TEnvioWeb.Add(const AId: string; ATipo: TParamTipo; const AValor: string);
var
  sPar      : string;
  sValorJson: string;
  sValor    : string;
begin
  case ATipo of
    ptString:
      begin
        sValor     := StringReplace(AValor, '\', '\\', [rfReplaceAll]);
        sValor     := StringReplace(sValor,  '"', '\"', [rfReplaceAll]);
        sValorJson := '"' + sValor + '"';
      end;
    ptInteger: sValorJson := AValor;
    ptFloat  : sValorJson := StringReplace(AValor, ',', '.', [rfReplaceAll]);
    ptBoolean: sValorJson := LowerCase(AValor);
    ptNull   : sValorJson := 'null';
  end;

  sPar := Format('"%s": %s', [AId, sValorJson]);

  if FTemPares then
    Parametros := Copy(Parametros, 1, Length(Parametros) - 1) + ', ' + sPar + '}'
  else
  begin
    Parametros := '{' + sPar + '}';
    FTemPares  := True;
  end;
end;

function TEnvioWeb.ToJSObject: TJSObject;
var
  obj: TJSObject;
begin
  obj               := TJSObject.New;
  obj['Entity']     := Entity;
  obj['Funcao']     := Funcao;
  obj['Parametros'] := Parametros;
  Result            := obj;
end;

end.
