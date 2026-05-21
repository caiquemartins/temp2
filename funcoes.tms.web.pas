unit funcoes.tms.web;
interface

uses
     System.SysUtils, System.Classes,Vcl.Controls, Vcl.StdCtrls, weblib.RegularExpressions,WEBLib.Forms,WEBLib.Controls ;

     procedure ShowForm2(fAtual, AFormClass: TWebFormClass; iid: TElementID; fChild:TWebForm);
     [async] procedure ShowFormModal2(const AOwner: TComponent; AFormClass: TWebFormClass; pProc: tproc);


implementation

procedure ShowForm2(fAtual, AFormClass: TWebFormClass; iid: TElementID; fChild:TWebForm);
begin
      if (assigned(fAtual)) and (fAtual = AFormClass) then
          exit
     else
          fAtual := AFormClass;
     if assigned(fChild) then
          fChild.Free;
     fAtual := AFormClass;
     Application.CreateForm(AFormClass, iid,fChild);
end;


procedure ShowFormModal2(const AOwner: TComponent; AFormClass: TWebFormClass; pProc: tproc);
var
     newform: TWebForm;
     mr: TModalResult;
begin
     newform := AFormClass.Create(AOwner);
     try
          // newform.iId:=130;
          mr := await(TModalResult, newform.LoadAndExecute);
          // excute form and wait for close
          if mr = mrOK then
          begin
                 pProc
          end
          else
                 pProc;
     finally
          newform.Free;
     end;


end;

end.
