unit helper.async;

// =============================================================================
//  helper.async
//  -----------------------------------------------------------------------------
//  Wrappers async para funções de funcoes.txdata que usam callbacks.
//  Permite uso com await no lugar de pSucesso/pErro aninhados.
//
//  Conteúdo:
//    1. WaitMs                   — aguarda N milissegundos
//    2. CarregaParamsEntAsync    — wrapper de func_sis_CarregaParamsEnt
//    3. CarregaStringAsync       — wrapper de func_CarregaString
//    4. LoginAsync               — wrapper de func_log_Login
//    5. EsqueciSenhaAsync        — wrapper de func_log_EsqueciSenha
//    6. AlteraSenhaAsync         — wrapper de func_log_AlteraSenha
//    7. VerificaChaveAsync       — wrapper de func_sis_verificaChave
//    8. SistemaOnlineAsync       — wrapper de func_sis_SistemaOnline
// =============================================================================

interface

uses
  System.SysUtils,
  JS, Web,
  XData.Web.Connection,
  classes.dto,
  App.Types;

// ---------------------------------------------------------------------------
// 1. Aguarda N milissegundos sem bloquear a UI
// ---------------------------------------------------------------------------
procedure WaitMs(Ms: Integer); async;

// ---------------------------------------------------------------------------
// 2. Carrega parâmetros de entidade
//    Retorna True = sucesso | Exception em caso de erro
// ---------------------------------------------------------------------------
function CarregaParamsEntAsync(
  sCon    : TXDataWebConnection;
  iEnt    : Integer;
  pParams : tColecao
): Boolean; async;

// ---------------------------------------------------------------------------
// 3. Carrega string de campo de tabela
//    Retorna o valor do campo | Exception em caso de erro
// ---------------------------------------------------------------------------
function CarregaStringAsync(
  sCon      : TXDataWebConnection;
  sTabela   : string;
  sCampo    : string;
  sCampoID  : string;
  sCondicao : string;
  iId       : Integer
): string; async;

// ---------------------------------------------------------------------------
// 4. Login
//    Retorna True = sucesso | False = negado | Exception em erro de rede
// ---------------------------------------------------------------------------
function LoginAsync(
  sCon   : TXDataWebConnection;
  sUser  : string;
  sSenha : string
): Boolean; async;

// ---------------------------------------------------------------------------
// 5. Esqueci senha
//    Retorna True = sucesso | Exception em caso de erro
// ---------------------------------------------------------------------------
function EsqueciSenhaAsync(
  sCon   : TXDataWebConnection;
  sCPF   : string;
  sEmail : string;
  sIp    : string
): Boolean; async;

// ---------------------------------------------------------------------------
// 6. Altera senha
//    Retorna True = sucesso | False = negado | Exception em erro de rede
// ---------------------------------------------------------------------------
function AlteraSenhaAsync(
  sCon       : TXDataWebConnection;
  idUser     : Integer;
  iSenhaTemp : Integer;
  idTipo     : Integer;
  sNovaSenha : string;
  sChave     : string
): Boolean; async;

// ---------------------------------------------------------------------------
// 7. Verifica chave/token
//    Retorna True = sucesso | False = negado | Exception em erro de rede
// ---------------------------------------------------------------------------
function VerificaChaveAsync(
  sCon : TXDataWebConnection;
  sCha : string
): Boolean; async;

// ---------------------------------------------------------------------------
// 8. Verifica se sistema está online
//    Retorna True = online | Exception se offline/erro
// ---------------------------------------------------------------------------
function SistemaOnlineAsync(
  sCon : TXDataWebConnection
): Boolean; async;


implementation

uses
  funcoes.txdata;


// =============================================================================
// Utilitário interno — resolve uma Promise após N ms
// =============================================================================
procedure WaitMs(Ms: Integer); async;
begin
  await(
    TJSPromise.new(
      procedure(res, rej: TJSPromiseResolver)
      begin
        window.setTimeout(procedure begin res(nil) end, Ms);
      end
    )
  );
end;

// =============================================================================
// Utilitário interno — loop de espera até flag ser True
// =============================================================================
procedure WaitUntilDone(var Done: Boolean); async;
begin
  while not Done do
    await(WaitMs(10));
end;


// =============================================================================
// 2. CarregaParamsEntAsync
// =============================================================================
function CarregaParamsEntAsync(
  sCon    : TXDataWebConnection;
  iEnt    : Integer;
  pParams : tColecao
): Boolean; async;
var
  Done  : Boolean;
  sErro : string;
begin
  Done  := False;
  sErro := '';

  func_sis_CarregaParamsEnt(
    sCon, iEnt, pParams,

    procedure                       // pSucesso
    begin
      Done := True;
    end,

    procedure(sMsg: string)         // pErro
    begin
      sErro := sMsg;
      Done  := True;
    end
  );

  await(WaitUntilDone(Done));

  if sErro <> '' then
    raise Exception.Create(sErro);

  Result := True;
end;


// =============================================================================
// 3. CarregaStringAsync
// =============================================================================
function CarregaStringAsync(
  sCon      : TXDataWebConnection;
  sTabela   : string;
  sCampo    : string;
  sCampoID  : string;
  sCondicao : string;
  iId       : Integer
): string; async;
var
  Done   : Boolean;
  sErro  : string;
  sValor : string;
begin
  Done   := False;
  sErro  := '';
  sValor := '';

  func_CarregaString(
    sCon, sTabela, sCampo, sCampoID, sCondicao, iId,
    0,                                  // iIdDoEdit — não usado aqui

    procedure(iIdDoEdit: Integer; sVal: string)   // pSucesso
    begin
      sValor := sVal;
      Done   := True;
    end,

    procedure(sMsg: string)             // pErro
    begin
      sErro := sMsg;
      Done  := True;
    end
  );

  await(WaitUntilDone(Done));

  if sErro <> '' then
    raise Exception.Create(sErro);

  Result := sValor;
end;


// =============================================================================
// 4. LoginAsync
// =============================================================================
function LoginAsync(
  sCon   : TXDataWebConnection;
  sUser  : string;
  sSenha : string
): Boolean; async;
var
  Done   : Boolean;
  sErro  : string;
  Sucesso: Boolean;
begin
  Done    := False;
  sErro   := '';
  Sucesso := False;

  func_log_Login(
    sCon, sUser, sSenha,

    procedure                       // sSucesso
    begin
      Sucesso := True;
      Done    := True;
    end,

    procedure(sMsg: string)         // sNegado
    begin
      Sucesso := False;
      Done    := True;
    end,

    procedure(sMsg: string)         // sErro
    begin
      sErro := sMsg;
      Done  := True;
    end
  );

  await(WaitUntilDone(Done));

  if sErro <> '' then
    raise Exception.Create(sErro);

  Result := Sucesso;
end;


// =============================================================================
// 5. EsqueciSenhaAsync
// =============================================================================
function EsqueciSenhaAsync(
  sCon   : TXDataWebConnection;
  sCPF   : string;
  sEmail : string;
  sIp    : string
): Boolean; async;
var
  Done  : Boolean;
  sErro : string;
begin
  Done  := False;
  sErro := '';

  func_log_EsqueciSenha(
    sCon, sCPF, sEmail, sIp,

    procedure                       // pSucesso
    begin
      Done := True;
    end,

    procedure(sMsg: string)         // pErro
    begin
      sErro := sMsg;
      Done  := True;
    end
  );

  await(WaitUntilDone(Done));

  if sErro <> '' then
    raise Exception.Create(sErro);

  Result := True;
end;


// =============================================================================
// 6. AlteraSenhaAsync
// =============================================================================
function AlteraSenhaAsync(
  sCon       : TXDataWebConnection;
  idUser     : Integer;
  iSenhaTemp : Integer;
  idTipo     : Integer;
  sNovaSenha : string;
  sChave     : string
): Boolean; async;
var
  Done    : Boolean;
  sErro   : string;
  Sucesso : Boolean;
begin
  Done    := False;
  sErro   := '';
  Sucesso := False;

  func_log_AlteraSenha(
    sCon, idUser, iSenhaTemp, idTipo, sNovaSenha, sChave,

    procedure                       // pSucesso
    begin
      Sucesso := True;
      Done    := True;
    end,

    procedure(sMsg: string)         // pNegado
    begin
      Sucesso := False;
      Done    := True;
    end,

    procedure(sMsg: string)         // pErro
    begin
      sErro := sMsg;
      Done  := True;
    end
  );

  await(WaitUntilDone(Done));

  if sErro <> '' then
    raise Exception.Create(sErro);

  Result := Sucesso;
end;


// =============================================================================
// 7. VerificaChaveAsync
// =============================================================================
function VerificaChaveAsync(
  sCon : TXDataWebConnection;
  sCha : string
): Boolean; async;
var
  Done    : Boolean;
  sErro   : string;
  Sucesso : Boolean;
begin
  Done    := False;
  sErro   := '';
  Sucesso := False;

  func_sis_verificaChave(
    sCon, sCha,

    procedure                       // pSucesso
    begin
      Sucesso := True;
      Done    := True;
    end,

    procedure(sMsg: string)         // pNegado
    begin
      Sucesso := False;
      Done    := True;
    end,

    procedure(sMsg: string)         // pErro
    begin
      sErro := sMsg;
      Done  := True;
    end
  );

  await(WaitUntilDone(Done));

  if sErro <> '' then
    raise Exception.Create(sErro);

  Result := Sucesso;
end;


// =============================================================================
// 8. SistemaOnlineAsync
// =============================================================================
function SistemaOnlineAsync(
  sCon : TXDataWebConnection
): Boolean; async;
var
  Done  : Boolean;
  sErro : string;
begin
  Done  := False;
  sErro := '';

  func_sis_SistemaOnline(
    sCon,

    procedure                       // pSucesso
    begin
      Done := True;
    end,

    procedure(sMsg: string)         // pErro
    begin
      sErro := sMsg;
      Done  := True;
    end
  );

  await(WaitUntilDone(Done));

  if sErro <> '' then
    raise Exception.Create(sErro);

  Result := True;
end;


end.
