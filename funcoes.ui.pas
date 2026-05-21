unit funcoes.ui;
 interface

uses
     System.SysUtils, System.Classes, WEBLib.Graphics, WEBLib.Forms,
     WEBLib.Dialogs, Vcl.Controls, Vcl.StdCtrls, Math, WEBLib.StdCtrls, Web, JS,app.types,
     WEBLib.Lists,  WEBLib.Controls, WEBLib.Grids,weblib.RegularExpressions,
      WEBLib.ExtCtrls;

procedure mensagem(sSelf: TComponent; sMens: string; dDialogo: TProcStatus);
implementation

uses view.mensagem;

procedure mensagem(sSelf: TComponent; sMens: string; dDialogo: TProcStatus);
var
    newform: TviewMensagem;
begin
    newform := TviewMensagem.Create(sSelf);
{    newform.LoadAndShow(
        procedure(AResult: TModalResult)
        begin
            if AResult = mrOk then
                dDialogo(1)
            else
                dDialogo(0);
            newform.Free;
        end
    );}
end;




end.
