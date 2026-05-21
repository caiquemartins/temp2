unit funcoes.txdata;

// =============================================================================
//  funcoes.txdata  —  reescrito para usar helper.txdata
//
//  Responsabilidades removidas (agora em helper.txdata):
//    • gravaDbLongText / lerDbLongText
//    • carregaEditText
//    • ConfigurarLookup
//    • InferFieldType / SetFieldValue / IsISODate / IsISODateTime
//    • PopulateDatasetFromArray / PopulateDatasetFromObject
//    • XDataEnsureConnected
// =============================================================================

interface

uses
  System.SysUtils, System.Classes, app.entity.web,
  JS, Web,
  System.Generics.Collections,
  XData.Web.Client, XData.Web.Connection, XData.Web.Dataset,
  WEBLib.WebCtrls, WEBLib.StdCtrls, WEBLib.DBCtrls, WEBLib.DB,
  WEBLib.Dialogs, WEBLib.ExtCtrls, WEBLib.JSON,
  Data.DB,
  System.Types,
  Bcl.Rtti.Common,
  classes.dto, App.Types,
  XData.Web.JsonDataset;

procedure func_sis_SistemaOnline(
  sCon     : TXDataWebConnection;
  pSucesso : TProcSimples;
  pErro    : TProcString
); async;


procedure func_sis_verificaChave(
  sCon     : TXDataWebConnection;
  sCha     : string;
  pSucesso : TProcSimples;
  pNegado  : TProcString;
  pErro    : TProcString
); async;

procedure func_log_AlteraSenha(
  sCon       : TXDataWebConnection;
  idUser     : Integer;
  iSenhaTemp : Integer;
  idTipo     : Integer;
  sNovaSenha : string;
  sChave     : string;
  pSucesso   : TProcSimples;
  pNegado    : TProcString;
  pErro      : TProcString
); async;

procedure func_sis_CarregaParamsEnt(
  sCon     : TXDataWebConnection;
  iEnt     : Integer;
  pParams  : tColecao;
  pSucesso : TProc_Sucesso;
  pErro    : TProcString
); async;


procedure func_carregaPessoa(
  sCon   : TXDataWebConnection;
  iId    : Integer;
  sCpf   : string;
  sEmail : string;
  oPes   : TPessoa
); async;

procedure func_log_SenhaInicial(
  sCon       : TXDataWebConnection;
  var iRetorno: TRetorno;
  idUser     : Integer;
  sSenhaTemp : string;
  sPrimeira  : string;
  sToken     : string;
  pSucesso   : TProc_Sucesso;
  pErro      : TProc_Erro
); async;

procedure func_log_Login(
  sCon     : TXDataWebConnection;
  sUser    : string;
  sSenha   : string;
  sSucesso : TProcSimples;
  sNegado  : TProcString;
  sErro    : TProcString
); async;

procedure func_log_EsqueciSenha(
  sCon     : TXDataWebConnection;
  sCPF     : string;
  sEmail   : string;
  sIp      : string;
  pSucesso : TProcSimples;
  pErro    : TProcString
); async;

procedure func_CarregaString(
  sCon      : TXDataWebConnection;
  sTabela   : string;
  sCampo    : string;
  sCampoID  : string;
  sCondicao : string;
  iiD       : Integer;
  iIdDoEdit : Integer;
  pSucesso  : tprocStringcomID;
  pErro     : TProcString
); async;

procedure carregaDtDAO(
  sCon    : TXDataWebConnection;
  iEntity : Integer;
  ADataset: TXDataWebDataset;
  sFiltro : string;
  sOrdem  : string;
  iStatus : Integer
); async;

function postDtDAO(
  sCon    : TXDataWebConnection;
  iEntity : Integer;
  ADataset: TXDataWebDataset;
  iOpcao  : Integer   // 1 = Insert, 2 = Edit
): TRetorno; async;


procedure carregaRegInDt(
  sCon    : TXDataWebConnection;
  iEntity : Integer;
  ADataset: TXDataWebDataset;
  iId     : Integer
); async;


procedure execDaoEndpoint(
  sCon     : TXDataWebConnection;
  oEnvio   : TEnvioWeb;
  ADataset : TXDataWebDataset;
  pRetorno : TRetorno
); async;


implementation

uses
  app.vars, DM.connection.Module, funcoes.gerais,
  helper.txdata, uSweetAlert2;   // ← toda a infraestrutura genérica vem daqui


// =============================================================================
//  func_log_Login
//  Id = 1 → sSucesso   |   Id = 0 / outro → sNegado
// =============================================================================
procedure func_log_Login(
  sCon     : TXDataWebConnection;
  sUser    : string;
  sSenha   : string;
  sSucesso : TProcSimples;
  sNegado  : TProcString;
  sErro    : TProcString
); async;
begin
  await(
    XDataInvokeSimples(
      sCon,
      'IMyAuthService.log_Login',
      [sUser, sSenha],
      sSucesso,
      sNegado,
      sErro
    )
  );
end;
// =============================================================================
//  execDaoEndpoint
//  Executa IBffService.ExecutaGenerico com oEnvio e popula ADataset.
//
//  TRetorno.Id=1 e Tag>0  → PopulateDatasetFromArray (array JSON em Retorno)
//  TRetorno.Id=1 e Tag=0  → TSwal.Warning('Nenhum registro encontrado')
//  TRetorno.Id<>1         → TSwal.Warning(Mensagem + Retorno)
// =============================================================================
// =============================================================================
//  execDaoEndpoint
//  Executa IBffService.ExecutaGenerico com oEnvio e popula ADataset.
//
//  pRetorno é sempre preenchido com o resultado do processamento:
//    Id=1  Tag>0  → dataset populado            | Mensagem = 'OK'
//    Id=1  Tag=0  → dataset vazio               | Mensagem = 'Nenhum registro encontrado'
//    Id<>1        → erro do servidor            | Mensagem = Mensagem + Retorno
//    Exceção/rede → erro local                  | Mensagem = descrição do erro
// =============================================================================
procedure execDaoEndpoint(
  sCon     : TXDataWebConnection;
  oEnvio   : TEnvioWeb;
  ADataset : TXDataWebDataset;
  pRetorno : TRetorno
); async;
var
  obj      : TJSObject;
  iId      : Integer;
  iTag     : Integer;
  sMensagem: string;
  sRetorno : string;
  arrValue : TJSArray;

  procedure SetErro(const sMsg: string; iIdErro: Integer = 0);
  begin
    pRetorno.Id       := iIdErro;
    pRetorno.Tag      := 0;
    pRetorno.Mensagem := sMsg;
    pRetorno.Retorno  := '';
  end;

begin
  if not Assigned(pRetorno) then
    raise Exception.Create('execDaoEndpoint: pRetorno não pode ser nil.');

  pRetorno.Id       := 0;
  pRetorno.Tag      := 0;
  pRetorno.Mensagem := '';
  pRetorno.Retorno  := '';

  if ADataset.Active then
    ADataset.Close;
    console.log('enviando pro generico > ');
    console.log(oEnvio.ToJSObject);
  try
    obj := await(
      XDataInvokeAsync(
        sCon,
        'IBffService.ExecutaGenerico',
        [oEnvio.Entity,oEnvio.Funcao,oEnvio.Parametros],          // ← ToJSObject garante nomes corretos
        procedure(sMsg: string)
        begin
          SetErro('Erro ao comunicar com o servidor: ' + sMsg);
        end
      )
    );
  except
    on E: Exception do
    begin
      SetErro('Erro inesperado: ' + E.Message);
      Exit;
    end;
  end;

  if not Assigned(obj) then
    Exit;

  iId       := EnvelopeGetId(obj);
  iTag      := Integer(obj['Tag']);
  sMensagem := string(obj['Mensagem']);
  sRetorno  := EnvelopeGetRetorno(obj);

  pRetorno.Id       := iId;
  pRetorno.Tag      := iTag;
  pRetorno.Mensagem := sMensagem;
  pRetorno.Retorno  := sRetorno;

  if iId <> 1 then
  begin
    pRetorno.Mensagem := sMensagem + ' ' + sRetorno;
    Exit;
  end;

  if iTag = 0 then
  begin
    pRetorno.Mensagem := 'Nenhum registro encontrado';
    Exit;
  end;

  try
    arrValue := TJSArray(TJSJSON.parse(sRetorno));
  except
    on E: Exception do
    begin
      SetErro('Retorno inválido: ' + E.Message);
      Exit;
    end;
  end;

  if not Assigned(arrValue) then
  begin
    SetErro('Retorno inválido: não é um array JSON.');
    Exit;
  end;

  PopulateDatasetFromArray(ADataset, arrValue);

  pRetorno.Mensagem := 'OK';
end;


// =============================================================================
//  func_log_SenhaInicial
//  Preenche iRetorno e chama pSucesso / pErro
// =============================================================================
procedure func_log_SenhaInicial(
  sCon       : TXDataWebConnection;
  var iRetorno: TRetorno;
  idUser     : Integer;
  sSenhaTemp : string;
  sPrimeira  : string;
  sToken     : string;
  pSucesso   : TProc_Sucesso;
  pErro      : TProc_Erro
); async;
var
  obj: TJSObject;
begin
  obj := await(
    XDataInvokeAsync(
      sCon,
      'IMyAuthService.log_SenhaInicial',
      [idUser, sSenhaTemp, sPrimeira, sToken],
      pErro         // pErro é TProcString — compatível com o parâmetro do helper
    )
  );

  if not Assigned(obj) then Exit;   // erro já tratado pelo helper

  iRetorno.Id      := EnvelopeGetId(obj);
  iRetorno.Retorno := EnvelopeGetRetorno(obj);

  if iRetorno.Id = 1 then
    pSucesso
  else
    pErro(iRetorno.Retorno);
end;


// =============================================================================
//  func_sis_SistemaOnline
//  Id = 1 → pSucesso   |   outro → pErro
// =============================================================================
procedure func_sis_SistemaOnline(
  sCon     : TXDataWebConnection;
  pSucesso : TProcSimples;
  pErro    : TProcString
); async;
begin
  // SistemaOnline não tem conceito de "negado" — falha vira pErro
  await(
    XDataInvokeSimples(
      sCon,
      'IMyAuthService.sis_StatusSistema',
      [],
      pSucesso,
      pErro,    // negado também vira erro neste caso
      pErro
    )
  );
end;


// =============================================================================
//  func_log_AlteraSenha
//  Id = 1 → pSucesso   |   outro → pNegado
// =============================================================================
procedure func_log_AlteraSenha(
  sCon       : TXDataWebConnection;
  idUser     : Integer;
  iSenhaTemp : Integer;
  idTipo     : Integer;
  sNovaSenha : string;
  sChave     : string;
  pSucesso   : TProcSimples;
  pNegado    : TProcString;
  pErro      : TProcString
); async;
begin
  await(
    XDataInvokeSimples(
      sCon,
      'IMyAuthService.log_AlteraSenha',
      [idUser, iSenhaTemp, idTipo, sNovaSenha, sChave],
      pSucesso,
      pNegado,
      pErro
    )
  );
end;


// =============================================================================
//  func_sis_verificaChave
//  Id = 1 → desserializa Retorno interno e chama pSucesso
//  Id ≠ 1 → pNegado
// =============================================================================
procedure func_sis_verificaChave(
  sCon     : TXDataWebConnection;
  sCha     : string;
  pSucesso : TProcSimples;
  pNegado  : TProcString;
  pErro    : TProcString
); async;
var
  obj   : TJSObject;
  inner : TJSObject;
  LId   : Integer;
begin
  obj := await(
    XDataInvokeAsync(sCon, 'IMyAuthService.sis_tokenAtivo', [sCha], pErro)
  );

  if not Assigned(obj) then Exit;

  LId := EnvelopeGetId(obj);
  appvars.iRetChave.id := LId;

  if LId = 1 then
  begin
    inner := TJSObject(TJSJSON.parseObject(EnvelopeGetRetorno(obj)));

    appvars.iRetChave.idUser  := Integer(inner['iduser']);
    appvars.iRetChave.tipo    := Integer(inner['id_tipo']);
    appvars.iRetChave.Retorno := 'SUCESSO';

    if Assigned(pSucesso) then pSucesso();
  end
  else
  begin
    appvars.iRetChave.idUser  := 0;
    appvars.iRetChave.tipo    := 0;
    appvars.iRetChave.Retorno := EnvelopeGetRetorno(obj);

    if Assigned(pNegado) then pNegado(appvars.iRetChave.Retorno);
  end;
end;


// =============================================================================
//  func_sis_CarregaParamsEnt
//  Usa xdata.list (OData) — resposta no formato { "value": [...] }
// =============================================================================
procedure func_sis_CarregaParamsEnt(
  sCon     : TXDataWebConnection;
  iEnt     : Integer;
  pParams  : tColecao;
  pSucesso : TProc_Sucesso;
  pErro    : TProcString
); async;
var
  obj      : TJSObject;   // TRetorno serializado pelo XData
  retObj   : TJSObject;   // parse de TRetorno.Retorno
  keys     : TStringDynArray;
  i        : Integer;
  sKey     : string;

  // Leitores explícitos das propriedades de TRetorno
  function RetId: Integer;      begin Result := Integer(obj['Id']);       end;
  function RetMensagem: string; begin Result := string(obj['Mensagem']);  end;
  function RetRetorno: string;  begin Result := string(obj['Retorno']);   end;
  function RetTag: Integer;     begin Result := Integer(obj['Tag']);      end;

begin
  obj := await(
    XDataInvokeAsync(
      sCon,
      'IMyService.GetParamPorEntidade',
      [iEnt],
      pErro
    )
  );

  if not Assigned(obj) then Exit;

  // TRetorno.Id = 1 → sucesso
  if RetId <> 1 then
  begin
    if Assigned(pErro) then pErro(RetMensagem);
    Exit;
  end;

  // TRetorno.Retorno contém o JSON {"1":"2904704","2":"45615000",...}
  retObj := TJSObject(TJSJSON.parseObject(RetRetorno));

  if not Assigned(retObj) then
  begin
    if Assigned(pErro) then pErro('TRetorno.Retorno inválido: JSON não é um objeto.');
    Exit;
  end;

  pParams.Clear;

  keys := TJSObject.Keys(retObj);
  for i := 0 to Length(keys) - 1 do
  begin
    sKey := keys[i];
    pParams.AddOrSetValue(
      StrToIntDef(sKey, 0),    // TRetorno.Retorno → chave  : "1"       → 1
      string(retObj[sKey])     // TRetorno.Retorno → valor  : "2904704"
    );
  end;

  // TRetorno.Tag contém a quantidade de parâmetros retornados
  console.log('Parâmetros carregados: ' + IntToStr(RetTag));

  if Assigned(pSucesso) then pSucesso();
end;


// =============================================================================
//  func_log_EsqueciSenha
//  Id = 1 → pSucesso   |   outro → pErro
// =============================================================================
procedure func_log_EsqueciSenha(
  sCon     : TXDataWebConnection;
  sCPF     : string;
  sEmail   : string;
  sIp      : string;
  pSucesso : TProcSimples;
  pErro    : TProcString
); async;
begin
  await(
    XDataInvokeSimples(
      sCon,
      'IMyAuthService.log_esqueciSenha',
      [sCPF, sEmail, sIp],
      pSucesso,
      pErro,   // negado → pErro (sem distinção neste serviço)
      pErro
    )
  );
end;


// =============================================================================
//  func_CarregaString
//  Id = 1 → pSucesso(iIdDoEdit, Tag)   |   outro → pErro
// =============================================================================
procedure func_CarregaString(
  sCon      : TXDataWebConnection;
  sTabela   : string;
  sCampo    : string;
  sCampoID  : string;
  sCondicao : string;
  iiD       : Integer;
  iIdDoEdit : Integer;
  pSucesso  : tprocStringcomID;
  pErro     : TProcString
); async;
var
  obj: TJSObject;
begin
  obj := await(
    XDataInvokeAsync(
      sCon,
      'IMyService.SIS_retornaString',
      [sTabela, sCampo, sCampoID, sCondicao, iiD],
      pErro
    )
  );

  if not Assigned(obj) then Exit;

  if EnvelopeGetId(obj) = 1 then
  begin
    if Assigned(pSucesso) then
      pSucesso(iIdDoEdit, string(obj['Retorno']));
  end
  else
  begin
    if Assigned(pErro) then
      pErro(EnvelopeGetRetorno(obj));
  end;
end;


// =============================================================================
//  func_carregaPessoa
//  Id = 1 → desserializa Retorno interno em oPes
// =============================================================================
procedure func_carregaPessoa(
  sCon   : TXDataWebConnection;
  iId    : Integer;
  sCpf   : string;
  sEmail : string;
  oPes   : TPessoa
); async;
var
  obj     : TJSObject;
  vRetorno: TJSObject;
begin
  try
    obj := await(
      XDataInvokeAsync(sCon, 'ImyDataService.carregaPessoa', [iId, sCpf, sEmail], nil)
    );

    if not Assigned(obj) then
    begin
      oPes.Id   := 0;
      oPes.Nome := 'Erro: resposta inválida do servidor';
      Exit;
    end;

    if EnvelopeGetId(obj) = 1 then
    begin
      vRetorno := TJSObject(TJSJSON.parseObject(EnvelopeGetRetorno(obj)));

      oPes.Id             := SafeStrToInt(string(vRetorno['idUser']));
      oPes.Nome           := string(vRetorno['nome']);
      oPes.NomeSocial     := string(vRetorno['nome_social']);
      oPes.IdTipo         := SafeStrToInt(string(vRetorno['id_tipo']));
      oPes.DataNascimento := SafeStrToDate(string(vRetorno['data_nascimento']));
      oPes.IsFalecido     := SafeStrToInt(string(vRetorno['is_falecido']));
      oPes.IdSexo         := SafeStrToInt(string(vRetorno['id_sexo']));
      oPes.CpfMask        := string(vRetorno['cpf_cnpj']);
      oPes.EmailMask      := string(vRetorno['email']);
    end
    else
    begin
      oPes.Id   := 0;
      oPes.Nome := EnvelopeGetRetorno(obj);
    end;
  except
    on E: Exception do
    begin
      oPes.Id   := 0;
      oPes.Nome := E.Message;
    end;
  end;
end;


// =============================================================================
//  carregaDtDAO
//  Chama serviço XData, lê array em TRetorno.Retorno e popula ADataset
// =============================================================================
procedure carregaDtDAO(
  sCon    : TXDataWebConnection;
  iEntity : Integer;
  ADataset: TXDataWebDataset;
  sFiltro : string;
  sOrdem  : string;
  iStatus : Integer
); async;

  function GetServiceMethod(iEnt: Integer): string;
  begin
    case iEnt of
      1: Result := 'IDAOService.DAO_Entidade_VWList';
      2: Result := 'IDAOService.DAO_Entidade_List';
      9801: Result := 'IDAOService.DAO_Municipio_VWList';
    else
      raise Exception.CreateFmt('carregaDtDAO: entidade %d não mapeada.', [iEnt]);
    end;
  end;

  function GetParams(iEnt, iStat: Integer; AFiltro, AOrdem: string): array of JSValue;
  begin
    case iEnt of
      1: Result := [AFiltro, AOrdem, iStat];
      2: Result := [AFiltro, AOrdem];
      9801: Result := [AFiltro, AOrdem];
    else
      Result := [];
    end;
  end;

var
  obj      : TJSObject;
  sRetorno : string;
  arrValue : TJSArray;
begin
  if ADataset.Active then
    ADataset.Close;

  try
    obj := await(
      XDataInvokeAsync(
        sCon,
        GetServiceMethod(iEntity),
        GetParams(iEntity, iStatus, sFiltro, sOrdem),
        procedure(sMsg: string)
        begin
          window.alert(Format('Erro ao chamar serviço (entidade %d): %s', [iEntity, sMsg]));
        end
      )
    );
  except
    on E: Exception do
    begin
      window.alert(Format('Erro ao chamar serviço (entidade %d): %s', [iEntity, E.Message]));
      Exit;
    end;
  end;

  if not Assigned(obj) then Exit;

  if EnvelopeGetId(obj) <> 1 then
  begin
    window.alert('Erro: ' + string(obj['Mensagem']));
    Exit;
  end;

  sRetorno := EnvelopeGetRetorno(obj);

  if (sRetorno = '0') or (sRetorno = '') then
  begin
    ADataset.Open;
    Exit;
  end;

  arrValue := TJSArray(TJSJSON.parse(sRetorno));

  if not Assigned(arrValue) then
  begin
    window.alert('Retorno inválido: não é um array JSON.');
    Exit;
  end;

  // Delega toda a criação de FieldDefs + inserção de linhas ao helper
  PopulateDatasetFromArray(ADataset, arrValue);
end;


// =============================================================================
//  carregaRegInDt
//  Chama serviço XData, lê objeto único em TRetorno.Retorno e popula ADataset
// =============================================================================
procedure carregaRegInDt(
  sCon    : TXDataWebConnection;
  iEntity : Integer;
  ADataset: TXDataWebDataset;
  iId     : Integer
); async;

  function GetServiceMethod(iEnt: Integer): string;
  begin
    case iEnt of
      1: Result := 'IDAOService.DAO_Entidade_VWGetById';
      2: Result := 'IDAOService.DAO_Entidade_GetById';
    else
      raise Exception.CreateFmt('carregaRegInDt: entidade %d não mapeada.', [iEnt]);
    end;
  end;

var
  obj      : TJSObject;
  registro : TJSObject;
  sRetorno : string;
begin
  if ADataset.Active then
    ADataset.Close;

  try
    obj := await(
      XDataInvokeAsync(
        sCon,
        GetServiceMethod(iEntity),
        [iId],
        procedure(sMsg: string)
        begin
          window.alert(Format('Erro ao chamar serviço (entidade %d, id %d): %s',
            [iEntity, iId, sMsg]));
        end
      )
    );
  except
    on E: Exception do
    begin
      window.alert(Format('Erro ao chamar serviço (entidade %d, id %d): %s',
        [iEntity, iId, E.Message]));
      Exit;
    end;
  end;

  if not Assigned(obj) then Exit;

  if EnvelopeGetId(obj) <> 1 then
  begin
    window.alert('Erro: ' + string(obj['Mensagem']));
    Exit;
  end;

  sRetorno := EnvelopeGetRetorno(obj);

  if (sRetorno = '0') or (sRetorno = '') then
  begin
    ADataset.Open;
    Exit;
  end;

  registro := TJSObject(TJSJSON.parse(sRetorno));

  if not Assigned(registro) then
  begin
    window.alert('Retorno inválido: JSON não pôde ser interpretado como objeto.');
    Exit;
  end;

  // Delega toda a criação de FieldDefs + inserção do registro ao helper
  PopulateDatasetFromObject(ADataset, registro);
end;




function postDtDAO(
  sCon    : TXDataWebConnection;
  iEntity : Integer;
  ADataset: TXDataWebDataset;
  iOpcao  : Integer   // 1 = Insert, 2 = Edit
): TRetorno; async;

  // ---------------------------------------------------------------------------
  // Mapeamento de entidades + opção → método do serviço
  // ---------------------------------------------------------------------------
  function GetServiceMethod(iEnt, iOpc: Integer): string;
  begin
    case iEnt of
      1:
        case iOpc of
          1: Result := 'IDAOService.DAO_Entidade_Add';
          2: Result := 'IDAOService.DAO_Entidade_Edit';
        else
          raise Exception.CreateFmt('postDtDAO: iOpcao %d não mapeado para entidade %d.', [iOpc, iEnt]);
        end;
    else
      raise Exception.CreateFmt('postDtDAO: entidade %d não mapeada.', [iEnt]);
    end;
  end;

  // ---------------------------------------------------------------------------
  // Lê os campos do ADataset e monta o TJSObject que representa o DTO
  // ---------------------------------------------------------------------------
  function DatasetToJSObject(iEnt: Integer): TJSObject;
  var
    obj: TJSObject;

    function FieldStr(const sNome: string): JSValue;
    begin
      Result := ADataset.FieldByName(sNome).AsString;
    end;

    function FieldInt(const sNome: string): JSValue;
    begin
      Result := ADataset.FieldByName(sNome).AsInteger;
    end;

    function FieldIntNull(const sNome: string): JSValue;
    begin
      if ADataset.FieldByName(sNome).IsNull then
        Result := null
      else
        Result := ADataset.FieldByName(sNome).AsInteger;
    end;

  begin
    obj := TJSObject.new;

    case iEnt of
      1: // TEntidadeDTO
        begin
          obj['id']                         := FieldInt    ('id');
          obj['nome']                       := FieldStr    ('nome');
          obj['abreviacao']                 := FieldStr    ('abreviacao');
          obj['cnpj']                       := FieldStr    ('cnpj');
          obj['status_id']                  := FieldInt    ('status_id');
          obj['responsavel_id']             := FieldIntNull('responsavel_id');
          obj['coord_transporte_id']        := FieldIntNull('coord_transporte_id');
          obj['endereco_cep']               := FieldStr    ('endereco_cep');
          obj['endereco_logradouro']        := FieldStr    ('endereco_logradouro');
          obj['endereco_numero']            := FieldStr    ('endereco_numero');
          obj['endereco_complemento']       := FieldStr    ('endereco_complemento');
          obj['endereco_bairro']            := FieldStr    ('endereco_bairro');
          obj['municipio_id']               := FieldIntNull('municipio_id');
          obj['telefone_ddd']               := FieldStr    ('telefone_ddd');
          obj['telefone']                   := FieldStr    ('telefone');
          obj['codigo_org_regional_ensino'] := FieldStr    ('codigo_org_regional_ensino');
          obj['linha1']                     := FieldStr    ('linha1');
          obj['linha2']                     := FieldStr    ('linha2');
          obj['obs']                        := FieldStr    ('obs');
          obj['email']                      := FieldStr    ('email');
          obj['criadoPor_id']               := FieldIntNull('criadoPor_id');
          obj['alteradoPor_id']             := FieldIntNull('alteradoPor_id');
        end;
    else
      raise Exception.CreateFmt('postDtDAO: DatasetToJSObject — entidade %d não mapeada.', [iEnt]);
    end;

    Result := obj;
  end;

  // ---------------------------------------------------------------------------
  // Monta um TRetorno de erro sem depender do servidor
  // ---------------------------------------------------------------------------
  function RetornoErro(const sMsg: string): TRetorno;
  begin
    Result          := TRetorno.Create;
    Result.Id       := 0;
    Result.Mensagem := sMsg;
    Result.Retorno  := 'ERRO LOCAL';
  end;

var
  obj    : TJSObject;
  dtoObj : TJSObject;
begin
  Result := nil;

  // --- 0. Valida dataset ----------------------------------------------------
  if not ADataset.Active then
  begin
    Result := RetornoErro('postDtDAO: dataset não está aberto.');
    Exit;
  end;

  // --- 1. Lê os campos do dataset e monta o objeto DTO ----------------------
  try
    dtoObj := DatasetToJSObject(iEntity);
  except
    on E: Exception do
    begin
      Result := RetornoErro(Format('Erro ao ler dataset (entidade %d): %s', [iEntity, E.Message]));
      Exit;
    end;
  end;

  // --- 2. Chama o serviço XData ---------------------------------------------
  try
    obj := await(
      XDataInvokeAsync(
        sCon,
        GetServiceMethod(iEntity, iOpcao),
        [dtoObj, appvars.iRetChave.idUser],
        procedure(sMsg: string)
        begin
          // erro de rede — capturado no bloco except abaixo via obj = nil
        end
      )
    );
  except
    on E: Exception do
    begin
      Result := RetornoErro(Format('Erro ao chamar serviço (entidade %d): %s', [iEntity, E.Message]));
      Exit;
    end;
  end;

  // --- 3. Trata ausência de resposta ----------------------------------------
  if not Assigned(obj) then
  begin
    Result := RetornoErro(Format('Erro ao chamar serviço (entidade %d): sem resposta.', [iEntity]));
    Exit;
  end;

  // --- 4. Mapeia envelope TRetorno → objeto local ---------------------------
  Result          := TRetorno.Create;
  Result.Id       := EnvelopeGetId(obj);
  Result.Mensagem := string(obj['Mensagem']);
  Result.Retorno  := EnvelopeGetRetorno(obj);
end;

end.
