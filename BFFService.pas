unit BffService;

interface

uses
  XData.Service.Common, app.entity, dto.dao.param, System.JSON;

type
  [ServiceContract]
  IBffService = interface(IInvokable)
    ['{8FBA2A8A-E858-4228-B2B4-548CF4F4817B}']
  //  [HttpGet] function executaDao(oEnvio: TEnvio): TRetorno;
    [HttpGet] function ExecutaGenerico(oEnvio: TEnvio): TRetorno;
    // ClonaRetorno removida da interface — é detalhe de implementação privado
  end;

implementation

initialization
  RegisterServiceType(TypeInfo(IBffService));

end.
