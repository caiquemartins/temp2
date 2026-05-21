unit DAOService;

interface

uses
  XData.Service.Common, app.entity,dto_entidade ;
type
  [ServiceContract]
  IDAOService = interface(IInvokable)
    ['{7169FCB5-2356-4DD9-9BBD-C0FAC794C730}']

    //entidades
    [HttpGet]       function DAO_Entidade_GetById(AId: Integer): TRetorno;
    [HttpDelete]    function DAO_Entidade_delete(AId,AIdUser: Integer): TRetorno;
    [HttpPut]       function DAO_Entidade_Edit(ADto: TEntidadeDTO;AIdUser:integer): TRetorno;
    [HttpPost]      function DAO_Entidade_Add(ADto: TEntidadeDTO;AIdUser:integer): TRetorno;
    [HttpGet]       function DAO_Entidade_VWList(s,sOrdem: string;iIdxCombo:integer;AIdUser:integer): TRetorno;
    [HttpGet]       function DAO_Entidade_List(s,sOrdem: string;iIdxCombo:integer;AIdUser:integer): TRetorno;
    [HttpPut]       function DAO_Entidade_AlteraStatus (AId,AIdUser: Integer)      : TRetorno;

    //municipios
    [HttpGet]       function DAO_Municipio_GetVWById(AId: Integer): TRetorno;
    [HttpGet]       function DAO_Municipio_VWList(s, sOrdem: string): TRetorno;

  end;

implementation

initialization
  RegisterServiceType(TypeInfo(IDAOService));

end.
