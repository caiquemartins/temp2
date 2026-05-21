unit App.Types;

interface

uses
  Bcl.Rtti.Common,System.Generics.Collections, WEBLib.Controls, Vcl.Controls, Vcl.StdCtrls, WEBLib.StdCtrls;

type
  tprocString = reference to procedure(sMens:String);
  TProc_Erro  = reference to procedure(sMens: string);
  TProc_Sucesso = reference to procedure;
  tprocBool = reference to procedure(iVal:boolean);
  TProcStatus = procedure(iId: Integer) of object;
  TProcSimples = procedure of object;
  tProcMensagemIni = reference to procedure(sTitulo, sSubtitulo: string);
  tprocStringcomID = reference to procedure(iId:integer;sMens:String);

  tColecao = TDictionary<Integer, string>;

  type
  TParamTipo = (
    ptString,
    ptInteger,
    ptFloat,
    ptBoolean,
    ptNull
  );

implementation


end.
