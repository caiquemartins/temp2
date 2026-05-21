unit DAOServiceImplementation;

interface

uses
  XData.Server.Module,app.entity,dao_entidade, XData.Sys.Exceptions,dao_helper,
  XData.Service.Common, FireDAC.DApt,fireDAC.Stan.Intf,dao.municipios,
  FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf,
  FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys,
  FireDAC.Phys.MySQL, FireDAC.Phys.MySQLDef, FireDAC.VCLUI.Wait, dto.view,
  FireDAC.Comp.Client, Data.DB, dto_entidade,
  DAOService;

type
  [ServiceImplementation]
  TDAOService = class(TInterfacedObject, IDAOService)
  private
          //entidades
     function DAO_Entidade_GetById(AId: Integer): TRetorno;
     function DAO_Entidade_GetVWById(AId: Integer): TRetorno;
     function DAO_Entidade_Delete(AId,AIdUser: Integer): TRetorno;
     function DAO_Entidade_Edit(ADto: TEntidadeDTO;AIdUser:integer): TRetorno;
     function DAO_Entidade_Add(ADto: TEntidadeDTO;AIdUser:integer): TRetorno;
     function DAO_Entidade_VWList(s,sOrdem: string;iIdxCombo:integer): TRetorno;
     function DAO_Entidade_List(s,sOrdem: string;iIdxCombo:integer): TRetorno;
     function DAO_Entidade_AlteraStatus (AId,AIdUser: Integer)      : TRetorno;

     function DAO_Municipio_GetVWById(AId: Integer): TRetorno;
     function DAO_Municipio_VWList(s, sOrdem: string): TRetorno;
  end;

implementation

uses server.container, funcoes.rest;

{ TDAOService }

////ENTIDADES

function TDAOService.DAO_Entidade_Delete(AId,AIdUser: Integer): TRetorno;
var
  conn: TFDConnection;
  dao : TDAOEntidade;
  DAOUtil: TDAOUteis;
begin
  if AId <= 0 then
    raise EXDataHttpException.Create(400, 'Parâmetro id inválido.');

   DAOUtil := TDAOUteis.Create;
  conn := DAOUtil.AbrirConexao;
  try
    dao := TDAOEntidade.Create(conn,AIdUser);
    try
      Result := dao.Delete(AId);  // TRetorno criado dentro do DAO
      // XData serializa e libera o objeto automaticamente
    finally
      dao.Free;
    end;
  finally
    DAOUtil.Free;
  end;

end;

function TDAOService.DAO_Entidade_Edit(ADto: TEntidadeDTO;AIdUser:integer): TRetorno;
var
  conn: TFDConnection;
  dao : TDAOEntidade;
  DAOUtil: TDAOUteis;
begin
  // ── Guarda de entrada ────────────────────────────────────────────────────
  if not Assigned(ADto) then
    raise EXDataHttpException.Create(400, 'Registro não informado.');

  if ADto.id <= 0 then
    raise EXDataHttpException.Create(400, 'Parâmetro id inválido.');

   DAOUtil := TDAOUteis.Create;
  conn := DAOUtil.AbrirConexao;
  try
    dao := TDAOEntidade.Create(conn,aIdUser);
    try
      Result := dao.Edit(ADto);
    finally
      dao.Free;
    end;
  finally
    DAOUtil.Free;
  end;
end;

function TDAOService.DAO_Entidade_AlteraStatus(AId, AIdUser: Integer): TRetorno;
var
  conn: TFDConnection;
  dao : TDAOEntidade;
  DAOUtil: TDAOUteis;
begin
  // ── Guarda de entrada ────────────────────────────────────────────────────
  if aID <= 0 then
    raise EXDataHttpException.Create(400, 'Parâmetro id inválido.');

   DAOUtil := TDAOUteis.Create;
  conn := DAOUtil.AbrirConexao;
  try
    dao := TDAOEntidade.Create(conn,aIdUser);
    try
      Result := dao.AlteraStatus(AId);
    finally
      dao.Free;
    end;
  finally
    DAOUtil.Free;
  end;
end;

function TDAOService.DAO_Entidade_Add(ADto: TEntidadeDTO;AIdUser:integer): TRetorno;
var
  conn: TFDConnection;
  dao : TDAOEntidade;
  DAOUtil: TDAOUteis;
begin
  // ── Guarda de entrada ────────────────────────────────────────────────────
  if not Assigned(ADto) then
    raise EXDataHttpException.Create(400, 'Registro não informado.');


   DAOUtil := TDAOUteis.Create;
  conn := DAOUtil.AbrirConexao;
  try
    dao := TDAOEntidade.Create(conn,aIdUser);
    try
      Result := dao.Add(ADto);
    finally
      dao.Free;
    end;
  finally
    DAOUtil.Free;
  end;
end;


function TDAOService.DAO_Entidade_GetById(AId: Integer): TRetorno;
var
  conn: TFDConnection;
  dao : TDAOEntidade;
  DAOUtil: TDAOUteis;
begin
  if AId <= 0 then
    raise EXDataHttpException.Create(400, 'Parâmetro id inválido.');

   DAOUtil := TDAOUteis.Create;
  conn := DAOUtil.AbrirConexao;
  try
    dao := TDAOEntidade.Create(conn,0);
    try
      Result := dao.GetById(AId);  // TRetorno criado dentro do DAO
      // XData serializa e libera o objeto automaticamente
    finally
      dao.Free;
    end;
  finally
    DAOUtil.Free;
  end;
end;

function TDAOService.DAO_Entidade_GetVWById(AId: Integer): TRetorno;
var
  conn: TFDConnection;
  dao : TDAOEntidade;
  DAOUtil: TDAOUteis;
begin
  if AId <= 0 then
    raise EXDataHttpException.Create(400, 'Parâmetro id inválido.');

   DAOUtil := TDAOUteis.Create;
  conn := DAOUtil.AbrirConexao;
  try
    dao := TDAOEntidade.Create(conn,0);
    try
      Result := dao.GetVWById(AId);  // TRetorno criado dentro do DAO
      // XData serializa e libera o objeto automaticamente
    finally
      dao.Free;
    end;
  finally
    DAOUtil.Free;
  end;
end;


function TDAOService.DAO_Entidade_VWList(s,sOrdem: string;iIdxCombo:integer): TRetorno;
var
  conn: TFDConnection;
  dao : TDAOEntidade;
  DAOUtil: TDAOUteis;
begin

   DAOUtil := TDAOUteis.Create;
  conn := DAOUtil.AbrirConexao;
  try
    dao := TDAOEntidade.Create(conn,0);
    try
      Result := dao.VWList(s,sOrdem, iIdxCombo);  // TRetorno criado dentro do DAO
      // XData serializa e libera o objeto automaticamente
    finally
      dao.Free;
    end;
  finally
    DAOUtil.Free;
  end;

end;

function TDAOService.DAO_Entidade_List(s,sOrdem: string;iIdxCombo:integer): TRetorno;
var
  conn: TFDConnection;
  dao : TDAOEntidade;
  DAOUtil: TDAOUteis;
begin

   DAOUtil := TDAOUteis.Create;
  conn := DAOUtil.AbrirConexao;
  try
    dao := TDAOEntidade.Create(conn,0);
    try
      Result := dao.List(s,sOrdem, iIdxCombo);  // TRetorno criado dentro do DAO
      // XData serializa e libera o objeto automaticamente
    finally
      dao.Free;
    end;
  finally
    DAOUtil.Free;
  end;

end;


/////////municipios
function TDAOService.DAO_Municipio_GetVWById(AId: Integer): TRetorno;
var
  conn   : TFDConnection;
  dao    : TDAOMunicipios;
  DAOUtil: TDAOUteis;
begin
  if AId <= 0 then
    raise EXDataHttpException.Create(400, 'Parâmetro id inválido.');

  DAOUtil := TDAOUteis.Create;
  conn := DAOUtil.AbrirConexao;
  try
    dao := TDAOMunicipios.Create(conn, 0);
    try
      Result := dao.GetVWById(AId);
    finally
      dao.Free;
    end;
  finally
    DAOUtil.Free;
  end;
end;


function TDAOService.DAO_Municipio_VWList(s, sOrdem: string): TRetorno;
var
  conn   : TFDConnection;
  dao    : TDAOMunicipios;
  DAOUtil: TDAOUteis;
begin
  DAOUtil := TDAOUteis.Create;
  conn := DAOUtil.AbrirConexao;
  try
    dao := TDAOMunicipios.Create(conn, 0);
    try
      Result := dao.VWList(s, sOrdem);
    finally
      dao.Free;
    end;
  finally
    DAOUtil.Free;
  end;
end;




initialization
  RegisterServiceType(TDAOService);

end.
