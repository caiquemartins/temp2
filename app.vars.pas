unit app.vars;

interface

uses
  System.SysUtils, System.Classes, JS, Web, WEBLib.Modules, System.Generics.Collections,classes.dto,Vcl.Graphics, app.types;

type
  TAlertIcon = (aiNone, aiSuccess, aiError, aiWarning, aiInfo, aiQuestion);
  Tappvars = class(TWebDataModule)

    procedure WebDataModuleCreate(Sender: TObject);
  private
    { Private declarations }
  public
          isOnLine,bCOnectando: boolean;
          sToken,schave,sIconBaseformLista,sIconBaseFormEdita,sBaseTituloPanel, sBaseTituloEdita: string;
          oFocus: tobject;
          iRetChave: tretChave;
          oUsuario: tUsuario;
          iMinutosSessao,iIdGerado,iServSel,iPessoaSel, iTabSel,iMunicipioSel: integer;
          tHoraInicio,tHoraFim: tdatetime;
          funcMensagemIni: tProcMensagemIni;
          sIcon,sParamEnt,sPanel,sPadraoButton,sIconOpcao,sTabelas: tColecao;
          obEntidade: tEntidade;
          sStatus,sOpcao: array[0..3] of string;

          function retornaParamEntidade(iOp:integer):string;


    { Public declarations }
  end;

var
  appvars: Tappvars;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

uses uSweetAlert2;



{$R *.dfm}
procedure ConfigFormatSettings;
var
  FormatSet: TFormatSettings;
begin
  FormatSet                      := TFormatSettings.Create('pt-BR');
  FormatSet.DecimalSeparator     := ',';
  FormatSet.ThousandSeparator    := '`';
  FormatSet.CurrencyDecimals     := 2;
  FormatSet.DateSeparator        := '/';
  FormatSet.ShortDateFormat      := 'dd/mm/yyyy';
  FormatSet.LongDateFormat       := 'dd/mm/yyyy';
  FormatSet.TimeSeparator        := ':';
  FormatSet.TimeAMString         := 'AM';
  FormatSet.TimePMString         := 'PM';
  FormatSet.ShortTimeFormat      := 'hh:nn';
  FormatSet.LongTimeFormat       := 'hh:nn:ss';

  System.SysUtils.FormatSettings   := FormatSet;
end;



function Tappvars.retornaParamEntidade(iOp: integer): string;
begin
          if assigned(sParamEnt[iOp]) then
                    result:=sParamEnt[Iop]
          else
                    result:='0';

end;


procedure Tappvars.WebDataModuleCreate(Sender: TObject);
begin
          ConfigFormatSettings;
          oUsuario:= Tusuario.create;
          iRetChave:= tRetChave.Create;
          iMinutosSessao:=3;

          sIconBaseformLista:='fa-sharp fa-thin %s icon-normal fa-3x';
          sIconBaseFormEdita:='fa-thin %s';


          sPanel := tColecao.Create;
          sTabelas:=tColecao.Create;

          sIcon:= tColecao.Create;

          sParamEnt:= tColecao.Create;

          sPadraoButton:= tColecao.Create;

          obEntidade:=Tentidade.Create;
          sIconOpcao:=tColecao.create;

          spanel.AddOrSetValue(1,'Entidades');
          spanel.AddOrSetValue(2,'Pessoas');
          spanel.AddOrSetValue(3,'Usuários');
          spanel.AddOrSetValue(5,'Servidores');

          sIcon.AddOrSetValue(1,format(sIconBaseformLista,['fa-house']));
          sIcon.AddOrSetValue(3,format(sIconBaseformLista,['fa-users']));
          sIcon.AddOrSetValue(2,format(sIconBaseformLista,['fa-people']));
          sIcon.AddOrSetValue(5,format(sIconBaseformLista,['fa-users']));

          sIconOpcao.AddOrSetValue(1,format(sIconBaseFormEdita,['fa-pen-to-square']));
          sBaseTituloPanel:='Cadastro de %s(s)';

          sBaseTituloEdita:='Edição de dados - %s';

           sStatus[0] := 'ativação';
           sStatus[1] := 'desativação';
           sStatus[2] := 'ativação';
           sOpcao[1] := 'Novo';
           sOpcao[2] := 'Edição';
           sOpcao[3] := 'Consulta';


           sPadraoButton.AddOrSetValue(0,'buttonActionOFF');
           //gravar
           sPadraoButton.AddOrSetValue(1,'buttonActionPrimary');
           //cancelar
           sPadraoButton.AddOrSetValue(2,'buttonActionDanger');

           //gravar secundario
           sPadraoButton.AddOrSetValue(3,'flex items-center px-1 pr-2 py-1 bg-normal text-white rounded-full shadow-[0_2px_4px_rgba(0,0,0,0.6)] '+
                        'hover:bg-[var(--dark)] transform hover:scale-105 transition duration-200 ease-in-out mr-2');

           //cancelar secundario
           sPadraoButton.AddOrSetValue(4,'flex items-center px-1 pr-2 py-1 bg-red-600 text-white rounded-full shadow-[0_2px_4px_rgba(0,0,0,0.6)] '+
                        'hover:bg-[var(--dark)] transform hover:scale-105 transition duration-200 ease-in-out mr-2');

           sPadraoButton.AddOrSetValue(5,'flex items-center px-1 pr-2 py-1 hover:bg-[var(--dark)] transform hover:scale-105 transition duration-200 ease-in-out ');

           //botoes internos para tabs
           //ativo
           sPadraoButton.AddOrSetValue(6,'buttonIntTab');
           //desaitvado
           sPadraoButton.AddOrSetValue(7,'buttonIntTab_off');

           //desaitvado Temp
           sPadraoButton.AddOrSetValue(10,'buttonIntTab_off_temp');

           //buton redondo on
           sPadraoButton.AddOrSetValue(8,'buttonRound1');

           //buton redondo off
           sPadraoButton.AddOrSetValue(9,'buttonRound1_off');

           sTabelas.AddOrSetValue(502,'sec_servidores_lotacoes');
           sTabelas.AddOrSetValue(503,'sec_servidores_afastamentos');
           sTabelas.AddOrSetValue(504,'sec_servidores_ocorrencias');

           //////////apagar
           obentidade.id:=1;
           //////////apagar

end;



end.
