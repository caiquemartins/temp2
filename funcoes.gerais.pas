unit funcoes.gerais;
 interface

uses
      System.SysUtils, System.Classes, WEBLib.Graphics, WEBLib.Forms,system.variants,
     WEBLib.Dialogs, Vcl.Controls, Vcl.StdCtrls, Math, WEBLib.StdCtrls, Web, JS,   WEBLib.rest, WEBLib.JSON,
     WEBLib.Lists,  WEBLib.Controls, WEBLib.Grids,RTTI,weblib.RegularExpressions,
      WEBLib.ExtCtrls;

function IsValidEmail(const AEmail: string): Boolean;

function geraNomeImagem(sOpcao:string;iId:integer):string;
function SafeStrToInt(const S: string): Integer;
function IsValidCPF(const ACPF: string): Boolean;
function IsNumeric(const S: string): Boolean;
function IsValidCNPJ(pCNPJ: string): boolean;
function OnlyNumbers(const AValue: string): string;
function RemoveAccents(const S: string): string;
function DataBRtoUSA(const Data: TDateTime): string;
function geraFiltro(sPesquisa: string): string;
 function isValidCep(const Cep: string): Boolean;
 function IsEmpty(const S: string): Boolean;
function FormatDataCustom(const DataStr: string): string;
function ValidarNovaSenha(const Senha: string): Boolean;
function SafeStrToDate(const S: string): TDateTime;
function NomeDoMes(Mes: Integer): string;
function SleepAsync(ms: Integer): TJSPromise;
procedure ConsultarCEP(const CEP: string; OnResult: TProc<TJSONObject>);
function LimpaTexto(const ATexto: string): string;
      function limpaInject(sValor: string): string;


implementation

function limpaInject(sValor: string): string;
const
  // Principais palavras-chave usadas em SQL Injection
  SQLKeywords: array[0..9] of string = (
    'select', 'insert', 'update', 'delete', 'drop', 'exec', 'union', '--', ';',' or '
  );
var
  sLimpo: string;
  i: Integer;
begin
  sLimpo := sValor;

  // Remove palavras-chave SQL (case-insensitive)
  for i := Low(SQLKeywords) to High(SQLKeywords) do
    sLimpo := TRegEx.Replace(sLimpo, SQLKeywords[i], '', [roIgnoreCase]);

  // Remove aspas simples e duplas
  sLimpo := StringReplace(sLimpo, '''', '', [rfReplaceAll]);
  sLimpo := StringReplace(sLimpo, '"', '', [rfReplaceAll]);

  // Remove sinais de igual, maior, menor
  sLimpo := StringReplace(sLimpo, '=', '', [rfReplaceAll]);
  sLimpo := StringReplace(sLimpo, '>', '', [rfReplaceAll]);
  sLimpo := StringReplace(sLimpo, '<', '', [rfReplaceAll]);

  Result := sLimpo;
end;



function LimpaTexto(const ATexto: string): string;
var
  i: Integer;
  C: Char;
  UltimoFoiEspaco: Boolean;
begin
  Result := '';
  UltimoFoiEspaco := False;

  for i := 1 to Length(ATexto) do
  begin
    C := ATexto[i];

    if C = ' ' then
    begin
      if not UltimoFoiEspaco then
      begin
        Result := Result + ' ';
        UltimoFoiEspaco := True;
      end;
    end
    else if C in ['A'..'Z', 'a'..'z', '0'..'9'] then
    begin
      Result := Result + C;
      UltimoFoiEspaco := False;
    end;
    // qualquer outro caractere é ignorado
  end;

  // Remove espaço no início e no fim, se houver
  Result := Trim(Result);
end;

function SleepAsync(ms: Integer): TJSPromise;
begin
  Result := TJSPromise.New(
    procedure(resolve, reject: TJSPromiseResolver)
    begin
      window.setTimeout(
        procedure
        begin
          resolve(nil);
        end,
        ms
      );
    end
  );
end;


function NomeDoMes(Mes: Integer): string;
const
  Meses: array[1..12] of string = (
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
  );
begin
  if (Mes >= 1) and (Mes <= 12) then
    Result := Meses[Mes]
  else
    Result := 'Mês inválido';
end;

function ValidarNovaSenha(const Senha: string): Boolean;
var
  TemMaiuscula, TemMinuscula, TemNumero, TemSimbolo: Boolean;
  i: Integer;
begin
  // 1. Verifica se tem pelo menos 6 caracteres
  if Length(Senha) < 6 then
    Exit(False);

  TemMaiuscula := False;
  TemMinuscula := False;
  TemNumero    := False;
  TemSimbolo   := False;

  // 2, 3, 4, 5. Verifica maiúscula, minúscula, número e símbolo
  for i := 1 to Length(Senha) do
  begin
    if Senha[i] in ['A'..'Z'] then
      TemMaiuscula := True
    else if Senha[i] in ['a'..'z'] then
      TemMinuscula := True
    else if Senha[i] in ['0'..'9'] then
      TemNumero := True
    else if Senha[i] in ['@', '#', '$', '%', '*', '&', ':'] then
      TemSimbolo := True;
  end;

  Result := TemMaiuscula and TemMinuscula and TemNumero and TemSimbolo;
end;
function FormatDataCustom(const DataStr: string): string;
var
  Ano, Mes, Dia: Integer;
  Data: TDate;
begin
  // Extrai ano, mês e dia da string 'YYYY-MM-DD'
  Ano := StrToInt(Copy(DataStr, 1, 4));
  Mes := StrToInt(Copy(DataStr, 6, 2));
  Dia := StrToInt(Copy(DataStr, 9, 2));
  Data := EncodeDate(Ano, Mes, Dia);

  // Retorna no formato 'dd/mm/yyyy'
  Result := FormatDateTime('dd/mm/yyyy', Data);
end;

function IsEmpty(const S: string): Boolean;
begin
  Result := ((Trim(S) = ''));
end;

function isValidCep(const Cep: string): Boolean;
begin
  Result := TRegEx.IsMatch(Cep, '^\d{5}-\d{3}$');
end;

function OnlyNumbers(const AValue: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(AValue) do
    if AValue[I] in ['0'..'9'] then
      Result := Result + AValue[I];
end;

function IsNumeric(const S: string): Boolean;
var
  I: Integer;
begin
  Result := Length(S) > 0;
  for I := 1 to Length(S) do
    if not (S[I] in ['0'..'9']) then
    begin
      Result := False;
      Break;
    end;
end;

function IsValidEmail(const AEmail: string): Boolean;
var
  AtPos, DotPos: Integer;
begin
  Result := False;
  AtPos := Pos('@', AEmail);
  if AtPos > 1 then
  begin
    DotPos := LastDelimiter('.', AEmail);
    Result := (DotPos > AtPos + 1) and (DotPos < Length(AEmail));
  end;
end;

function IsValidCPF(const ACPF: string): Boolean;
var
  Num: string;
  I, Soma, Resto, Dig1, Dig2: Integer;
begin
  Result := False;
  Num := OnlyNumbers(ACPF);
  if Length(Num) <> 11 then Exit;
  if Num = StringOfChar(Num[1], 11) then Exit;

  // Primeiro dígito
  Soma := 0;
  for I := 1 to 9 do
    Soma := Soma + StrToInt(Num[I]) * (11 - I);
  Resto := Soma mod 11;
  if Resto < 2 then Dig1 := 0 else Dig1 := 11 - Resto;

  // Segundo dígito
  Soma := 0;
  for I := 1 to 9 do
    Soma := Soma + StrToInt(Num[I]) * (12 - I);
  Soma := Soma + Dig1 * 2;
  Resto := Soma mod 11;
  if Resto < 2 then Dig2 := 0 else Dig2 := 11 - Resto;

  Result := (Dig1 = StrToInt(Num[10])) and (Dig2 = StrToInt(Num[11]));
end;

function RemoveAccents(const S: string): string;
const
  ACENTUADOS    = 'áàãâäéèêëíìîïóòõôöúùûüçÁÀÃÂÄÉÈÊËÍÌÎÏÓÒÕÔÖÚÙÛÜÇ';
  NAO_ACENTUADOS = 'aaaaaeeeeiiiiooooouuuucAAAAAEEEEIIIIOOOOOUUUUC';
var
  i, j: Integer;
  c: Char;
begin
  Result := s;
  for i := 1 to Length(Result) do
  begin
    c := Result[i];
    j := Pos(c, ACENTUADOS);
    if j > 0 then
      Result[i] := NAO_ACENTUADOS[j];
    // se não for acentuado, permanece o caractere original (inclusive espaço)
  end;
end;

function geraFiltro(sPesquisa: string): string;
var
  is_id, is_cpf, is_email, is_nome: boolean;
  s: string;
begin
  s := Trim(sPesquisa);
  is_id    := False;
  is_cpf   := False;
  is_email := False;
  is_nome  := False;

  // Checa se é ID
  if IsNumeric(s) and (Length(s) < 11) then
    is_id := True
  else
  begin
    // Checa se é CPF (tamanho 11+ e válido)
    if Length(OnlyNumbers(s)) >= 11 then
    begin
      if IsValidCPF(s) then
        is_cpf := True;
    end;

    // Se não for id nem cpf, testa email
    if not is_id and not is_cpf then
    begin
      if IsValidEmail(s) then
        is_email := True
      else
        is_nome := True; // Se nada for, é nome
    end;
  end;

  if is_id then
    Result :=  '?%24filter=id%20eq%20' + s
  else if is_cpf then
    Result :=  '?%24filter=cpf_cnpj%20eq%20' + OnlyNumbers(s)
  else if is_email then
    Result :=  '?%24filter=email%20eq%20' + s
  else if is_nome then
    Result :=  '?%24filter=contains(NOME,'''+s+''')'
  else
    Result := '';
end;



function IsValidCNPJ(pCNPJ: string): boolean;
var
          v: array [1 .. 2] of Word;
          cnpj: array [1 .. 14] of Byte;
          I: Byte;
begin
          result := False;

          { Verificando se tem 11 caracteres }
          if length(pCNPJ) <> 14 then
          begin
                    Exit;
          end;

          { Conferindo se todos dígitos são iguais }
          if pCNPJ = StringOfChar('0', 14) then
                    Exit;

          if pCNPJ = StringOfChar('1', 14) then
                    Exit;

          if pCNPJ = StringOfChar('2', 14) then
                    Exit;

          if pCNPJ = StringOfChar('3', 14) then
                    Exit;

          if pCNPJ = StringOfChar('4', 14) then
                    Exit;

          if pCNPJ = StringOfChar('5', 14) then
                    Exit;

          if pCNPJ = StringOfChar('6', 14) then
                    Exit;

          if pCNPJ = StringOfChar('7', 14) then
                    Exit;

          if pCNPJ = StringOfChar('8', 14) then
                    Exit;

          if pCNPJ = StringOfChar('9', 14) then
                    Exit;

          try
                    for I := 1 to 14 do
                              cnpj[I] := StrToInt(pCNPJ[I]);

                    // Nota: Calcula o primeiro dígito de verificação.
                    v[1] := 5 * cnpj[1] + 4 * cnpj[2] + 3 * cnpj[3] + 2
                      * cnpj[4];
                    v[1] := v[1] + 9 * cnpj[5] + 8 * cnpj[6] + 7 * cnpj[7] + 6
                      * cnpj[8];
                    v[1] := v[1] + 5 * cnpj[9] + 4 * cnpj[10] + 3 * cnpj[11] + 2
                      * cnpj[12];
                    v[1] := 11 - v[1] mod 11;
                    v[1] := IfThen(v[1] >= 10, 0, v[1]);

                    // Nota: Calcula o segundo dígito de verificação.
                    v[2] := 6 * cnpj[1] + 5 * cnpj[2] + 4 * cnpj[3] + 3
                      * cnpj[4];
                    v[2] := v[2] + 2 * cnpj[5] + 9 * cnpj[6] + 8 * cnpj[7] + 7
                      * cnpj[8];
                    v[2] := v[2] + 6 * cnpj[9] + 5 * cnpj[10] + 4 * cnpj[11] + 3
                      * cnpj[12];
                    v[2] := v[2] + 2 * v[1];
                    v[2] := 11 - v[2] mod 11;
                    v[2] := IfThen(v[2] >= 10, 0, v[2]);

                    // Nota: Verdadeiro se os dígitos de verificação são os esperados.
                    result := ((v[1] = cnpj[13]) and (v[2] = cnpj[14]));
          except
                    on E: Exception do
                              result := False;
          end;
end;


function geraNomeImagem(sOpcao:string;iId:integer):string;
begin
     result:=sOpcao+formatfloat('000000',iId)+'.jpg';
end;


function SafeStrToInt(const S: string): Integer;
begin
  if S = '' then
    Result := 0
  else
    Result := StrToIntDef(S, 0);
end;

function SafeStrToDate(const S: string): TDateTime;
begin
  if S = '' then
    Result := 0
  else
    Result := strtodate(FormatDataCustom(S));
end;


function DataBRtoUSA(const Data: TDateTime): string;
begin
  Result := FormatDateTime('yyyy-mm-dd', Data);
end;

procedure ConsultarCEP(const CEP: string; OnResult: TProc<TJSONObject>);
var
  Request: TWebHttpRequest;
begin
  Request := TWebHttpRequest.Create(nil);
  Request.URL := Format('https://viacep.com.br/ws/%s/json', [CEP]);
  Request.command := httpGET;

     Request.Execute(

      procedure(AResponse: string; AReq: TJSXMLHttpRequest)
        var
               JSON: TJSONObject;
      begin
       JSON := TJSONObject.ParseJSONValue(AResponse) as TJSONObject;

           try
             if Assigned(JSON) then
               OnResult(JSON)
             else
               OnResult(nil);
           finally
             JSON.Free;
           end;
      end,
      procedure( AReq: TJSXMLHttpRequest)
      begin

               OnResult(nil);
      end
  );


end;
end.
