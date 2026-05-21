unit BffServiceImplementation;

interface

uses
  XData.Server.Module,
  XData.Service.Common,
  App.Entity,
  Sparkle.HttpServer.Request,
  dto.dao.param,
  Web.HTTPApp,
  System.Rtti, System.TypInfo,
  System.Variants,
  System.SysUtils,
  System.JSON,
  XData.Client,
  DAOService,
  BffService;

type
  [ServiceImplementation]
  TBffService = class(TInterfacedObject, IBffService)
  private
    FClient    : TXDataClient;
    FDAOService: IDAOService;
    FClientOk  : Boolean;
    iUsuario   : Integer;
    iVz: integer;

    // Privado — não exposto como endpoint HTTP
    function ClonaRetorno(AOrigem: TRetorno): TRetorno;

    procedure CriaClient;
    procedure LiberaClient;
    function CarregaUriDeConfig: string;

    function ValidaEnvio(const AEnvio: TEnvio): Boolean;
    function ParamExiste(const AEnvio: TEnvio; const sParam: string;
      out vValor: Variant; isNotNull: Boolean): Boolean;
    function CapturaCookieJWT: string;
    function ExtraiCookie(const ACookieHeader, ANome: string): string;

//    function ExecutaDao(oEnvio: TEnvio): TRetorno;
    function ExecutaGenerico(oEnvio: TEnvio): TRetorno;
  public
    destructor Destroy; override;
  end;

implementation

uses
  main.form,
  IniFiles, JwtHelper, app.vars;

const
  CONFIG_PATH        = 'C:\esecweb2026\serverBFF\config.ini';
  CONFIG_SECTION     = 'Server';
  CONFIG_KEY_URI     = 'Uri';
  CONFIG_URI_DEFAULT = 'http://localhost:5001/eSecWeb2026_dados';

{ TBffService }

destructor TBffService.Destroy;
begin
  LiberaClient;
  inherited;
end;

procedure TBffService.LiberaClient;
begin
  // Zera a interface antes de liberar o cliente:
  // o TXDataClient é dono dos objetos desserializados;
  // liberar FClient aqui é a única liberação que deve acontecer.
  FDAOService := nil;
  FClientOk   := False;

  if Assigned(FClient) then
    FreeAndNil(FClient);
end;

function TBffService.CarregaUriDeConfig: string;
var
  Ini: TIniFile;
begin
  Result := CONFIG_URI_DEFAULT;

  if not FileExists(CONFIG_PATH) then
  begin
    MainForm.addMens('Aviso: arquivo de configuração não encontrado em ' +
      CONFIG_PATH + '. Usando URI padrão.');
    Exit;
  end;

  Ini := TIniFile.Create(CONFIG_PATH);
  try
    Result := Ini.ReadString(CONFIG_SECTION, CONFIG_KEY_URI, CONFIG_URI_DEFAULT);

    if Trim(Result) = '' then
    begin
      MainForm.addMens('Aviso: chave [' + CONFIG_SECTION + '] ' +
        CONFIG_KEY_URI + ' vazia no config.ini. Usando URI padrão.');
      Result := CONFIG_URI_DEFAULT;
    end;
  finally
    Ini.Free;
  end;
end;

procedure TBffService.CriaClient;
var
  sUri: string;
begin
  iVz:=0;
  LiberaClient;

  iUsuario := 1; // temporário — deve vir do token

  try
    sUri := CarregaUriDeConfig;

    FClient     := TXDataClient.Create;
    FClient.Uri := sUri;
    FDAOService := FClient.Service<IDAOService>;
    FClientOk   := True;

    MainForm.addMens('Cliente DAO iniciado. URI: ' + sUri);
  except
    on E: Exception do
    begin
      LiberaClient;
      raise Exception.CreateFmt('Falha ao iniciar cliente DAO: %s', [E.Message]);
    end;
  end;
end;

// ---------------------------------------------------------------------------
// ClonaRetorno — NÃO libera AOrigem.
// O TXDataClient é o único dono dos objetos desserializados; ele os libera
// quando FClient é destruído em LiberaClient/Destroy.
// Liberar AOrigem aqui causaria double-free ("Invalid pointer operation").
// ---------------------------------------------------------------------------
function TBffService.ClonaRetorno(AOrigem: TRetorno): TRetorno;
begin
  Result          := TRetorno.Create;
  Result.Id       := AOrigem.Id;
  Result.Tag      := AOrigem.Tag;
  Result.Retorno  := AOrigem.Retorno;
  Result.Mensagem := AOrigem.Mensagem;
  // NÃO chame AOrigem.Free aqui
end;

function TBffService.ValidaEnvio(const AEnvio: TEnvio): Boolean;
var
  JSONValue: TJSONValue;
begin
  Result := False;

  MainForm.addMens('in ent '+AEnvio.Entity);
  MainForm.addMens('in Funcao '+AEnvio.Funcao);
  MainForm.addMens('in Parametros '+AEnvio.Parametros);
  if (Trim(AEnvio.Entity) = '') or
     (Trim(AEnvio.Funcao) = '') or
     (Trim(AEnvio.Parametros) = '') then
    Exit;

  JSONValue := TJSONObject.ParseJSONValue(AEnvio.Parametros);
  if not Assigned(JSONValue) then
    Exit;

  JSONValue.Free;
  Result := True;
end;

function TBffService.ParamExiste(const AEnvio: TEnvio; const sParam: string;
  out vValor: Variant; isNotNull: Boolean): Boolean;
var
  JSONValue : TJSONValue;
  JSONObject: TJSONObject;
  FieldValue: TJSONValue;
  NumValue  : TJSONNumber;
begin
  Result := False;
  vValor := Null;

  if Trim(AEnvio.Parametros) = '' then
    Exit;

  JSONValue := TJSONObject.ParseJSONValue(AEnvio.Parametros);
  if not Assigned(JSONValue) then
    Exit;

  try
    if not (JSONValue is TJSONObject) then
      Exit;

    JSONObject := TJSONObject(JSONValue);
    FieldValue := JSONObject.GetValue(sParam);

    if not Assigned(FieldValue) then
      Exit;

    if FieldValue is TJSONString then
      vValor := TJSONString(FieldValue).Value
    else if FieldValue is TJSONNumber then
    begin
      NumValue := TJSONNumber(FieldValue);
      if Pos('.', NumValue.ToString) > 0 then
        vValor := NumValue.AsDouble
      else
        vValor := NumValue.AsInt;
    end
    else if FieldValue is TJSONBool then
      vValor := TJSONBool(FieldValue).AsBoolean
    else if FieldValue is TJSONNull then
      vValor := Null
    else
      vValor := FieldValue.ToString;

    if isNotNull then
      Result := not VarIsNull(vValor) and (Trim(VarToStr(vValor)) <> '')
    else
      Result := True;
  finally
    JSONValue.Free;
  end;
end;

function TBffService.CapturaCookieJWT: string;
var
  Request    : THttpServerRequest;
  sCookieHdr : string;
begin
  Result     := '';
  Request    := TXDataOperationContext.Current.Request;
  sCookieHdr := Request.Headers.Get('Cookie');

  if sCookieHdr = '' then
    Exit;

  Result := ExtraiCookie(sCookieHdr, 'auth_token');
end;

function TBffService.ExtraiCookie(const ACookieHeader, ANome: string): string;
var
  LParts: TArray<string>;
  LPair : string;
  LKV   : TArray<string>;
begin
  Result := '';
  LParts := ACookieHeader.Split([';']);
  for LPair in LParts do
  begin
    LKV := LPair.Trim.Split(['=']);
    if (Length(LKV) >= 2) and SameText(Trim(LKV[0]), ANome) then
    begin
      Result := Trim(LKV[1]);
      Exit;
    end;
  end;
end;

{function TBffService.ExecutaDao(oEnvio: TEnvio): TRetorno;
var
  vParam1, vParam2, vParam3: Variant;
begin
  if not ValidaEnvio(oEnvio) then
    Exit(TRetorno.CreateWithError(
      'Solicitação inválida: campos obrigatórios ausentes ou JSON inválido'));

  if not FClientOk then
  begin
    try
      CriaClient;
    except
      on E: Exception do
        Exit(TRetorno.CreateWithError(E.Message));
    end;
  end;

  if SameText(oEnvio.Entity, 'Entidade') then
  begin
    if SameText(oEnvio.Funcao, 'GetById') then
    begin
      if not ParamExiste(oEnvio, 'id', vParam1, True) then
        Exit(TRetorno.CreateWithError('Parâmetro "id" não informado ou inválido'));

      Result := ClonaRetorno(FDAOService.DAO_Entidade_GetById(vParam1, iUsuario));
    end
    else if SameText(oEnvio.Funcao, 'GetVWById') then
    begin
      if not ParamExiste(oEnvio, 'id', vParam1, True) then
        Exit(TRetorno.CreateWithError('Parâmetro "id" não informado ou inválido'));

      Result := ClonaRetorno(FDAOService.DAO_Entidade_GetVwById(vParam1, iUsuario));
    end
    else if SameText(oEnvio.Funcao, 'VWList') then
    begin
      if not ParamExiste(oEnvio, 'sfiltro', vParam1, False) then
        Exit(TRetorno.CreateWithError('Parâmetro "Filtro" não informado ou inválido'));
      if not ParamExiste(oEnvio, 'sOrdem', vParam2, False) then
        Exit(TRetorno.CreateWithError('Parâmetro "Ordem" não informado ou inválido'));
      if not ParamExiste(oEnvio, 'iIdxCombo', vParam3, False) then
        Exit(TRetorno.CreateWithError('Parâmetro "index" não informado ou inválido'));

      Result := ClonaRetorno(FDAOService.DAO_Entidade_VWList(
        vParam1, vParam2, vParam3, iUsuario));
    end
    else
      Result := TRetorno.CreateWithError('Função não localizada: ' + oEnvio.Funcao);
  end
  else
    Result := TRetorno.CreateWithError('Entidade não localizada: ' + oEnvio.Entity);
end;
 }
function TBffService.ExecutaGenerico(oEnvio: TEnvio): TRetorno;
var
  Ctx        : TRttiContext;
  RttiType   : TRttiType;
  Metodo     : TRttiMethod;
  sNomeMetodo: string;
  Params     : TArray<TRttiParameter>;
  Args       : TArray<TValue>;
  JSONObj    : TJSONObject;
  JSONVal    : TJSONValue;
  i, j       : Integer;
  Param      : TRttiParameter;
  ParamJSON  : TJSONValue;
  Resultado  : TValue;
begin
          inc(ivz);
MainForm.addMens('vz '+ivz.ToString);
MainForm.addMens('ewntity '+oenvio.Entity);
MainForm.addMens('func '+oenvio.Funcao);
MainForm.addMens('param '+oenvio.Parametros);
  if not ValidaEnvio(oEnvio) then
    Exit(TRetorno.CreateWithError(
      'Solicitação inválida: campos obrigatórios ausentes ou JSON inválido'));

  MainForm.addMens('ExecutaGenerico: iniciando cliente');
  if not FClientOk then
  begin
    try
      CriaClient;
      MainForm.addMens('ExecutaGenerico: cliente ok');
    except
      on E: Exception do
        Exit(TRetorno.CreateWithError(E.Message));
    end;
  end;

  sNomeMetodo := Format('DAO_%s_%s', [oEnvio.Entity, oEnvio.Funcao]);
  MainForm.addMens('ExecutaGenerico: método alvo = ' + sNomeMetodo);

  Ctx      := TRttiContext.Create;
  RttiType := Ctx.GetType(TypeInfo(IDAOService));
  Metodo   := RttiType.GetMethod(sNomeMetodo);

  if not Assigned(Metodo) then
    Exit(TRetorno.CreateWithError(
      Format('Método não localizado: %s', [sNomeMetodo])));

  Params  := Metodo.GetParameters;
  JSONVal := TJSONObject.ParseJSONValue(oEnvio.Parametros);

  if not Assigned(JSONVal) or not (JSONVal is TJSONObject) then
  begin
    // JSONVal pode ser nil — guarda antes de tentar liberar
    if Assigned(JSONVal) then
      JSONVal.Free;
    Exit(TRetorno.CreateWithError('JSON de parâmetros inválido'));
  end;

  JSONObj := TJSONObject(JSONVal);
  try
    SetLength(Args, Length(Params));

    for i := 0 to High(Params) do
    begin
      Param     := Params[i];
      ParamJSON := nil;

      // Busca case-insensitive no JSON
      for j := 0 to JSONObj.Count - 1 do
      begin
        if SameText(JSONObj.Pairs[j].JsonString.Value, Param.Name) then
        begin
          ParamJSON := JSONObj.Pairs[j].JsonValue;
          Break;
        end;
      end;

      // Parâmetro especial de usuário — injeta do contexto autenticado
      if SameText(Param.Name, 'iUsuario') or
         SameText(Param.Name, 'AIdUser')  or
         SameText(Param.Name, 'aIdUser')  then
      begin
        TValue.Make(@iUsuario, TypeInfo(Integer), Args[i]);
        Continue;
      end;

      if not Assigned(ParamJSON) then
        Exit(TRetorno.CreateWithError(
          Format('Parâmetro "%s" não encontrado no JSON', [Param.Name])));

      // Converte conforme o tipo declarado no método
      if Param.ParamType.Handle = TypeInfo(Integer) then
      begin
        var iVal: Integer := TJSONNumber(ParamJSON).AsInt;
        TValue.Make(@iVal, TypeInfo(Integer), Args[i]);
      end
      else if Param.ParamType.Handle = TypeInfo(string) then
        Args[i] := TValue.From<string>(TJSONString(ParamJSON).Value)
      else if Param.ParamType.Handle = TypeInfo(Double) then
      begin
        var dVal: Double := TJSONNumber(ParamJSON).AsDouble;
        TValue.Make(@dVal, TypeInfo(Double), Args[i]);
      end
      else if Param.ParamType.Handle = TypeInfo(Boolean) then
      begin
        var bVal: Boolean := TJSONBool(ParamJSON).AsBoolean;
        TValue.Make(@bVal, TypeInfo(Boolean), Args[i]);
      end
      else
        Args[i] := TValue.From<string>(ParamJSON.ToString);
    end;

  finally
    JSONVal.Free;
  end;

  MainForm.addMens('ExecutaGenerico: invocando ' + sNomeMetodo);

  try
    Resultado := Metodo.Invoke(
      TValue.From<IDAOService>(FDAOService), Args);

    // Clona sem liberar AOrigem — FClient é o dono do objeto desserializado
    Result := ClonaRetorno(Resultado.AsType<TRetorno>);
  except
    on E: Exception do
      Result := TRetorno.CreateWithError(
        Format('Erro ao executar %s: %s', [sNomeMetodo, E.Message]));
  end;
end;

initialization
  RegisterServiceType(TBffService);

end.
