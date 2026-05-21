unit dao.rtti.helper;

interface

uses
  Vcl.StdCtrls,
  System.Rtti,
  System.SysUtils,
  DAOService;

// Popula AMemo com todas as funções e parâmetros de IDAOService via RTTI
procedure ListaFuncoesDAO(AMemo: TMemo);

implementation

procedure ListaFuncoesDAO(AMemo: TMemo);
var
  Ctx      : TRttiContext;
  RttiType : TRttiType;
  Metodo   : TRttiMethod;
  Params   : TArray<TRttiParameter>;
  Param    : TRttiParameter;
  sLinha   : string;
  sParams  : string;
  iTotal   : Integer;
  i        : Integer;
begin
  if not Assigned(AMemo) then
    Exit;

  AMemo.Lines.BeginUpdate;
  try
    AMemo.Lines.Clear;
    AMemo.Lines.Add('=== Funções disponíveis em IDAOService ===');
    AMemo.Lines.Add('');

    iTotal := 0;
    Ctx    := TRttiContext.Create;
    try
      RttiType := Ctx.GetType(TypeInfo(IDAOService));

      for Metodo in RttiType.GetMethods do
      begin
        // Ignora métodos herdados de IInterface (_AddRef, _Release, QueryInterface)
        if Metodo.Parent <> RttiType then
          Continue;

        Params  := Metodo.GetParameters;
        sParams := '';

        for i := 0 to High(Params) do
        begin
          Param := Params[i];

          if i > 0 then
            sParams := sParams + '; ';

          sParams := sParams + Param.Name + ': ';

          if Assigned(Param.ParamType) then
            sParams := sParams + Param.ParamType.Name
          else
            sParams := sParams + '?';
        end;

        sLinha := Format('%s(%s)', [Metodo.Name, sParams]);

        if Assigned(Metodo.ReturnType) then
          sLinha := sLinha + ': ' + Metodo.ReturnType.Name;

        AMemo.Lines.Add(sLinha);
        Inc(iTotal);
      end;

      AMemo.Lines.Add('');
      AMemo.Lines.Add(Format('Total: %d função(ões)', [iTotal]));
    finally
      Ctx.Free;
    end;
  finally
    AMemo.Lines.EndUpdate;
  end;
end;

end.
