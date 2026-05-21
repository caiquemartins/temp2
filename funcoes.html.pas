unit funcoes.html;
 interface

uses
     System.SysUtils, System.Classes,Vcl.Controls, Vcl.StdCtrls, app.vars,weblib.RegularExpressions,WEBLib.StdCtrls,web ;

      function retornaTitulo(const iTipo,iTag:integer): string;
      function retornaIcon(const iTipo,iTag:integer): string;
      procedure ativaButton(bOp:boolean; iPadraoOn, iPadraoOf: integer;tBt:twebbutton;const sAdd:string = '');
      procedure ativaOCultaButton(bOp:boolean; iPadraoOn, iPadraoOf: integer;tBt:twebbutton;const sAdd:string = '');



implementation

procedure ativaButton(bOp:boolean; iPadraoOn, iPadraoOf: integer;
  tBt: twebbutton;const sAdd:string = '');
begin
          with tBt do
          begin
                    enabled:=bOp;
                    if enabled then
                              ElementClassName:=appvars.sPadraoButton[iPadraoOn]+' '+sAdd
                    else
                              ElementClassName:=appvars.sPadraoButton[iPadraoOf]+' '+sAdd;
          end;
end;

procedure ativaOcultaButton(bOp:boolean; iPadraoOn, iPadraoOf: integer;
  tBt: twebbutton;const sAdd:string = '');
begin
          with tBt do
          begin
                    enabled:=bOp;
                    visible:=bOp;
                    if enabled then
                              ElementClassName:=appvars.sPadraoButton[iPadraoOn]+' '+sAdd
                    else
                              ElementClassName:=appvars.sPadraoButton[iPadraoOf]+' '+sAdd;
          end;
end;


function retornaIcon(const iTipo,iTag:integer): string;
var
          sBase: string;
begin
          if (iTipo=1) and (assigned(appvars.sIcon[iTag])) then
          begin
                    sbase:=appvars.sIconBaseformLista;
                    sbase:=format(sBase,[appvars.sIcon[iTag]]);
          end
          else if (iTipo=2) and (assigned(appvars.sIcon[iTag])) then
          begin
                    sbase:=appvars.sIconBaseFormEdita;
                    sbase:=format(sBase,[appvars.sIcon[iTag]]);
          end
          else
                    sBase:='INDEFINIDO';
          result:=sBase;
end;

function retornaTitulo(const iTipo,iTag:integer): string;
var
          sBase: string;
begin
          if (iTipo=1) and (assigned(appvars.spanel[iTag])) then
          begin
                    sbase:=appvars.sBaseTituloPanel;
                    sbase:=format(sBase,[appvars.spanel[iTag]]);
          end
          else if (iTipo=2) and (assigned(appvars.spanel[iTag])) then
          begin
                    sbase:=appvars.sBaseTituloEdita;
                    sbase:=format(sBase,[appvars.spanel[iTag]]);
          end
          else
                    sBase:='INDEFINIDO';
          result:=sBase;


end;
end.
