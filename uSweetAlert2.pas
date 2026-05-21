unit uSweetAlert2;

{ ===========================================================================
  uSweetAlert2.pas  –  Wrapper SweetAlert2 para TMS Web Core / Pas2JS
  ---------------------------------------------------------------------------
  Uso:
    1. Inclua no HTML principal (antes do </body>):
       <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

    2. Uses uSweetAlert2;

    3. Chame direto:
         TSwal.Success('Salvo!', 'Registro gravado com sucesso.');
         TSwal.Error('Erro', 'Falha ao salvar.');
         TSwal.Confirm('Excluir?', 'Esta ação não pode ser desfeita.',
           procedure(AConfirmed: Boolean)
           begin
             if AConfirmed then ExcluirRegistro;
           end);

  Requisitos: SweetAlert2 v11 (CDN ou local)
  =========================================================================== }

interface

uses
  Web, JS;

type
  // Ícones suportados pelo SweetAlert2
  TSwalIcon = (siSuccess, siError, siWarning, siInfo, siQuestion);

  // Posição do toast/popup
  TSwalPosition = (
    spTopStart, spTop, spTopEnd,
    spCenterStart, spCenter, spCenterEnd,
    spBottomStart, spBottom, spBottomEnd
  );

  // Tipo de input no diálogo
  TSwalInputType = (
    sitText, sitEmail, sitPassword, sitNumber, sitTel,
    sitUrl, sitSearch, sitTextarea, sitSelect, sitRadio,
    sitCheckbox, sitFile, sitRange
  );

  // Callback simples (sem parâmetro)
  TSwalProc = reference to procedure;

  // Callback com resultado booleano (Confirm / Deny / Cancel)
  TSwalBoolProc = reference to procedure(AConfirmed: Boolean);

  // Callback com valor string (Input dialogs)
  TSwalStringProc = reference to procedure(AValue: string);

  // Opções completas para Swal.fire()
  TSwalOptions = record
    Title          : string;
    Text           : string;
    Html           : string;
    Icon           : TSwalIcon;
    HasIcon        : Boolean;   // False = sem ícone
    Footer         : string;
    Timer          : Integer;   // ms; 0 = desativado
    TimerProgress  : Boolean;
    Toast          : Boolean;
    Position       : TSwalPosition;
    ShowConfirmBtn : Boolean;
    ShowDenyBtn    : Boolean;
    ShowCancelBtn  : Boolean;
    heightAuto     : Boolean;
    ConfirmText    : string;
    DenyText       : string;
    CancelText     : string;
    ConfirmColor   : string;    // ex: '#3085d6'
    DenyColor      : string;
    CancelColor    : string;
    AllowOutsideClick: Boolean;
    AllowEscKey    : Boolean;
    Width          : string;    // ex: '400px' ou '50em'
    Padding        : string;    // ex: '1em'
    Background     : string;
    CustomClass    : string;    // classe CSS extra para o popup
    InputType      : TSwalInputType;
    InputLabel     : string;
    InputPlaceholder: string;
    InputValue     : string;
    ShowInput      : Boolean;
    ReverseButtons : Boolean;
    FocusConfirm   : Boolean;
    FocusDeny      : Boolean;
    FocusCancel    : Boolean;
  end;

  // Resultado retornado pelo SweetAlert2
  TSwalResult = record
    IsConfirmed : Boolean;
    IsDenied    : Boolean;
    IsDismissed : Boolean;
    Value       : string;   // valor do input ou 'true'/'false'
  end;

  // Callback avançado recebendo o resultado completo
  TSwalResultProc = reference to procedure(AResult: TSwalResult);

  { TSwal – ponto de entrada principal }
  TSwal = class
  private
    class function IconStr(AIcon: TSwalIcon): string;
    class function PositionStr(APos: TSwalPosition): string;
    class function InputTypeStr(AInputType: TSwalInputType): string;
    class function BuildOptions(const AOpts: TSwalOptions): TJSObject;
  public
    // -----------------------------------------------------------------------
    // Atalhos rápidos
    // -----------------------------------------------------------------------

    { Popup de sucesso simples }
    class procedure Success(const ATitle: string; const AText: string = '');

    { Popup de erro simples }
    class procedure Error(const ATitle: string; const AText: string = '');

    { Popup de aviso simples }
    class procedure Warning(const ATitle: string; const AText: string = '');

    { Popup informativo simples }
    class procedure Info(const ATitle: string; const AText: string = '');

    { Popup de pergunta simples }
    class procedure Question(const ATitle: string; const AText: string = '');

    { Popup de confirmação (OK / Cancel).
      ACallback(True) = confirmou; ACallback(False) = cancelou }
    class procedure Confirm(const ATitle, AText: string;
                            ACallback: TSwalBoolProc;
                            const AConfirmText: string = 'Sim';
                            const ACancelText: string  = 'Cancelar';
                            AIcon: TSwalIcon = siWarning);

    { Popup com três botões: Confirm / Deny / Cancel }
    class procedure TripleChoice(
      const ATitle, AText: string;
      ACallback: TSwalResultProc;
      const AConfirmText: string = 'Sim';
      const ADenyText   : string = 'Não';
      const ACancelText : string = 'Cancelar';
      AIcon: TSwalIcon = siQuestion);

    { Toast (canto da tela, fecha sozinho) }
    class procedure Toast(const ATitle: string;
                          AIcon: TSwalIcon = siSuccess;
                          ATimer: Integer = 3000;
                          APos: TSwalPosition = spTopEnd);

    { Diálogo com input de texto }
    class procedure InputText(const ATitle, AText, APlaceholder: string;
                              ACallback: TSwalStringProc;
                              const AConfirmText: string = 'OK';
                              const ACancelText : string = 'Cancelar');

    { Diálogo com input numérico }
    class procedure InputNumber(const ATitle, AText: string;
                                ACallback: TSwalStringProc;
                                const APlaceholder: string = '';
                                const AConfirmText: string = 'OK';
                                const ACancelText : string = 'Cancelar');

    { Diálogo com input de senha }
    class procedure InputPassword(const ATitle, AText, APlaceholder: string;
                                  ACallback: TSwalStringProc;
                                  const AConfirmText: string = 'OK';
                                  const ACancelText : string = 'Cancelar');

    { Loading (sem botões, sem fechar) – use TSwal.Close para fechar }
    class procedure Loading(const ATitle: string;
                            const AText: string = 'Aguarde...');

    { Fecha o popup atual programaticamente }
    class procedure Close;

    // -----------------------------------------------------------------------
    // API completa (usando TSwalOptions)
    // -----------------------------------------------------------------------

    { Dispara um popup com opções completas. ACallback recebe TSwalResult. }
    class procedure Fire(const AOpts: TSwalOptions;
                         ACallback: TSwalResultProc = nil);

    { Retorna um TSwalOptions com valores default razoáveis }
    class function DefaultOptions: TSwalOptions;
  end;

implementation

{ ---------------------------------------------------------------------------
  Helpers privados
  --------------------------------------------------------------------------- }

class function TSwal.IconStr(AIcon: TSwalIcon): string;
begin
  case AIcon of
    siSuccess : Result := 'success';
    siError   : Result := 'error';
    siWarning : Result := 'warning';
    siInfo    : Result := 'info';
    siQuestion: Result := 'question';
  else
    Result := 'info';
  end;
end;

class function TSwal.PositionStr(APos: TSwalPosition): string;
begin
  case APos of
    spTopStart    : Result := 'top-start';
    spTop         : Result := 'top';
    spTopEnd      : Result := 'top-end';
    spCenterStart : Result := 'center-start';
    spCenter      : Result := 'center';
    spCenterEnd   : Result := 'center-end';
    spBottomStart : Result := 'bottom-start';
    spBottom      : Result := 'bottom';
    spBottomEnd   : Result := 'bottom-end';
  else
    Result := 'center';
  end;
end;

class function TSwal.InputTypeStr(AInputType: TSwalInputType): string;
begin
  case AInputType of
    sitText     : Result := 'text';
    sitEmail    : Result := 'email';
    sitPassword : Result := 'password';
    sitNumber   : Result := 'number';
    sitTel      : Result := 'tel';
    sitUrl      : Result := 'url';
    sitSearch   : Result := 'search';
    sitTextarea : Result := 'textarea';
    sitSelect   : Result := 'select';
    sitRadio    : Result := 'radio';
    sitCheckbox : Result := 'checkbox';
    sitFile     : Result := 'file';
    sitRange    : Result := 'range';
  else
    Result := 'text';
  end;
end;

class function TSwal.BuildOptions(const AOpts: TSwalOptions): TJSObject;
var
  LObj: TJSObject;
  LCC : TJSObject;
begin
  LObj := TJSObject.New;

  // Título e texto
  if AOpts.Title <> '' then
    LObj['title'] := AOpts.Title;

  if AOpts.Html <> '' then
    LObj['html'] := AOpts.Html
  else if AOpts.Text <> '' then
    LObj['text'] := AOpts.Text;

  // Ícone
  if AOpts.HasIcon then
    LObj['icon'] := IconStr(AOpts.Icon);

  // Rodapé
  if AOpts.Footer <> '' then
    LObj['footer'] := AOpts.Footer;

  // Timer
  if AOpts.Timer > 0 then
  begin
    LObj['timer'] := AOpts.Timer;
    LObj['timerProgressBar'] := AOpts.TimerProgress;
  end;

  // Toast / Position
  LObj['toast']    := AOpts.Toast;
  LObj['position'] := PositionStr(AOpts.Position);

  // Botões
  LObj['showConfirmButton'] := AOpts.ShowConfirmBtn;
  LObj['showDenyButton']    := AOpts.ShowDenyBtn;
  LObj['showCancelButton']  := AOpts.ShowCancelBtn;

  if AOpts.ConfirmText <> '' then LObj['confirmButtonText'] := AOpts.ConfirmText;
  if AOpts.DenyText    <> '' then LObj['denyButtonText']    := AOpts.DenyText;
  if AOpts.CancelText  <> '' then LObj['cancelButtonText']  := AOpts.CancelText;

  if AOpts.ConfirmColor <> '' then LObj['confirmButtonColor'] := AOpts.ConfirmColor;
  if AOpts.DenyColor    <> '' then LObj['denyButtonColor']    := AOpts.DenyColor;
  if AOpts.CancelColor  <> '' then LObj['cancelButtonColor']  := AOpts.CancelColor;

  // Comportamento
  LObj['allowOutsideClick'] := AOpts.AllowOutsideClick;
  LObj['allowEscapeKey']    := AOpts.AllowEscKey;
  LObj['reverseButtons']    := AOpts.ReverseButtons;
  LObj['focusConfirm']      := AOpts.FocusConfirm;
  LObj['focusDeny']         := AOpts.FocusDeny;
  LObj['focusCancel']       := AOpts.FocusCancel;

  // Estilo
  if AOpts.Width      <> '' then LObj['width']      := AOpts.Width;
  if AOpts.Padding    <> '' then LObj['padding']    := AOpts.Padding;
  if AOpts.Background <> '' then LObj['background'] := AOpts.Background;
  if AOpts.CustomClass <> '' then
  begin
    LCC := TJSObject.New;
    LCC['popup'] := AOpts.CustomClass;
    LObj['customClass'] := LCC;
  end;

  // Input
  if AOpts.ShowInput then
  begin
    LObj['input'] := InputTypeStr(AOpts.InputType);
    if AOpts.InputLabel       <> '' then LObj['inputLabel']       := AOpts.InputLabel;
    if AOpts.InputPlaceholder <> '' then LObj['inputPlaceholder'] := AOpts.InputPlaceholder;
    if AOpts.InputValue       <> '' then LObj['inputValue']       := AOpts.InputValue;
  end;

  Result := LObj;
end;

{ ---------------------------------------------------------------------------
  DefaultOptions
  --------------------------------------------------------------------------- }

class function TSwal.DefaultOptions: TSwalOptions;
begin
  Result.Title           := '';
  Result.Text            := '';
  Result.Html            := '';
  Result.Icon            := siInfo;
  Result.HasIcon         := True;
  Result.Footer          := '';
  Result.Timer           := 0;
  Result.TimerProgress   := True;
  Result.Toast           := False;
  Result.Position        := spCenter;
  Result.ShowConfirmBtn  := True;
  Result.ShowDenyBtn     := False;
  Result.ShowCancelBtn   := False;
  Result.ConfirmText     := 'OK';
  Result.DenyText        := 'Não';
  Result.CancelText      := 'Cancelar';
  Result.ConfirmColor    := '';
  Result.DenyColor       := '';
  Result.CancelColor     := '';
  Result.AllowOutsideClick := True;
  Result.AllowEscKey     := True;
  Result.heightAuto      := false;
  Result.Width           := '';
  Result.Padding         := '';
  Result.Background      := '';
  Result.CustomClass     := '';
  Result.InputType       := sitText;
  Result.InputLabel      := '';
  Result.InputPlaceholder:= '';
  Result.InputValue      := '';
  Result.ShowInput       := False;
  Result.ReverseButtons  := False;
  Result.FocusConfirm    := True;
  Result.FocusDeny       := False;
  Result.FocusCancel     := False;
end;

{ ---------------------------------------------------------------------------
  Fire (API completa)
  --------------------------------------------------------------------------- }

class procedure TSwal.Fire(const AOpts: TSwalOptions;
                           ACallback: TSwalResultProc);
var
  LJsOpts: TJSObject;
  LCB    : TSwalResultProc;
begin
  LJsOpts := BuildOptions(AOpts);
  LCB     := ACallback;

  asm
    Swal.fire(LJsOpts).then(function(result) {
      if (LCB) {
        var r = {};
        r.IsConfirmed  = result.isConfirmed  || false;
        r.IsDenied     = result.isDenied     || false;
        r.IsDismissed  = result.isDismissed  || false;
        r.Value        = (result.value !== undefined && result.value !== null)
                         ? String(result.value) : '';
        LCB(r);
      }
    });
  end;
end;

{ ---------------------------------------------------------------------------
  Atalhos rápidos
  --------------------------------------------------------------------------- }

class procedure TSwal.Success(const ATitle: string; const AText: string);
begin
  asm
    Swal.fire({ icon: 'success', title: ATitle, text: AText });
  end;
end;

class procedure TSwal.Error(const ATitle: string; const AText: string);
begin
  asm
    Swal.fire({ icon: 'error', title: ATitle, text: AText });
  end;
end;

class procedure TSwal.Warning(const ATitle: string; const AText: string);
begin
  asm
    Swal.fire({ icon: 'warning', title: ATitle, text: AText });
  end;
end;

class procedure TSwal.Info(const ATitle: string; const AText: string);
begin
  asm
    Swal.fire({ icon: 'info', title: ATitle, text: AText });
  end;
end;

class procedure TSwal.Question(const ATitle: string; const AText: string);
begin
  asm
    Swal.fire({ icon: 'question', title: ATitle, text: AText });
  end;
end;

class procedure TSwal.Close;
begin
  asm
    Swal.close();
  end;
end;

{ ---------------------------------------------------------------------------
  Confirm
  --------------------------------------------------------------------------- }

class procedure TSwal.Confirm(const ATitle, AText: string;
                              ACallback: TSwalBoolProc;
                              const AConfirmText: string;
                              const ACancelText : string;
                              AIcon: TSwalIcon);
var
  LIconStr    : string;
  LCB         : TSwalBoolProc;
begin
  LIconStr := IconStr(AIcon);
  LCB      := ACallback;

  asm
    Swal.fire({
      title              : ATitle,
      text               : AText,
      icon               : LIconStr,
      showCancelButton   : true,
      confirmButtonText  : AConfirmText,
      cancelButtonText   : ACancelText,
      reverseButtons     : true
    }).then(function(result) {
      if (LCB) LCB(result.isConfirmed === true);
    });
  end;
end;

{ ---------------------------------------------------------------------------
  TripleChoice
  --------------------------------------------------------------------------- }

class procedure TSwal.TripleChoice(
  const ATitle, AText: string;
  ACallback: TSwalResultProc;
  const AConfirmText: string;
  const ADenyText   : string;
  const ACancelText : string;
  AIcon: TSwalIcon);
var
  LIconStr : string;
  LCB      : TSwalResultProc;
begin
  LIconStr := IconStr(AIcon);
  LCB      := ACallback;

  asm
    Swal.fire({
      title             : ATitle,
      text              : AText,
      icon              : LIconStr,
      showDenyButton    : true,
      showCancelButton  : true,
      confirmButtonText : AConfirmText,
      denyButtonText    : ADenyText,
      cancelButtonText  : ACancelText,
      reverseButtons    : true
    }).then(function(result) {
      if (LCB) {
        var r = {};
        r.IsConfirmed = result.isConfirmed  || false;
        r.IsDenied    = result.isDenied     || false;
        r.IsDismissed = result.isDismissed  || false;
        r.Value       = '';
        LCB(r);
      }
    });
  end;
end;

{ ---------------------------------------------------------------------------
  Toast
  --------------------------------------------------------------------------- }

class procedure TSwal.Toast(const ATitle: string;
                            AIcon: TSwalIcon;
                            ATimer: Integer;
                            APos: TSwalPosition);
var
  LIconStr: string;
  LPosStr : string;
begin
  LIconStr := IconStr(AIcon);
  LPosStr  := PositionStr(APos);

  asm
    Swal.fire({
      toast             : true,
      position          : LPosStr,
      icon              : LIconStr,
      title             : ATitle,
      showConfirmButton : false,
      timer             : ATimer,
      timerProgressBar  : true
    });
  end;
end;

{ ---------------------------------------------------------------------------
  Input dialogs
  --------------------------------------------------------------------------- }

class procedure TSwal.InputText(const ATitle, AText, APlaceholder: string;
                                ACallback: TSwalStringProc;
                                const AConfirmText: string;
                                const ACancelText : string);
var
  LCB: TSwalStringProc;
begin
  LCB := ACallback;
  asm
    Swal.fire({
      title             : ATitle,
      text              : AText,
      input             : 'text',
      inputPlaceholder  : APlaceholder,
      showCancelButton  : true,
      confirmButtonText : AConfirmText,
      cancelButtonText  : ACancelText,
      inputValidator    : function(value) {
        if (!value) return 'O campo não pode estar vazio.';
      }
    }).then(function(result) {
      if (result.isConfirmed && LCB) LCB(result.value || '');
    });
  end;
end;

class procedure TSwal.InputNumber(const ATitle, AText: string;
                                  ACallback: TSwalStringProc;
                                  const APlaceholder: string;
                                  const AConfirmText: string;
                                  const ACancelText : string);
var
  LCB: TSwalStringProc;
begin
  LCB := ACallback;
  asm
    Swal.fire({
      title             : ATitle,
      text              : AText,
      input             : 'number',
      inputPlaceholder  : APlaceholder,
      showCancelButton  : true,
      confirmButtonText : AConfirmText,
      cancelButtonText  : ACancelText
    }).then(function(result) {
      if (result.isConfirmed && LCB) LCB(String(result.value || ''));
    });
  end;
end;

class procedure TSwal.InputPassword(const ATitle, AText, APlaceholder: string;
                                    ACallback: TSwalStringProc;
                                    const AConfirmText: string;
                                    const ACancelText : string);
var
  LCB: TSwalStringProc;
begin
  LCB := ACallback;
  asm
    Swal.fire({
      title             : ATitle,
      text              : AText,
      input             : 'password',
      inputPlaceholder  : APlaceholder,
      showCancelButton  : true,
      confirmButtonText : AConfirmText,
      cancelButtonText  : ACancelText,
      inputValidator    : function(value) {
        if (!value) return 'Digite a senha.';
      }
    }).then(function(result) {
      if (result.isConfirmed && LCB) LCB(result.value || '');
    });
  end;
end;

{ ---------------------------------------------------------------------------
  Loading
  --------------------------------------------------------------------------- }

class procedure TSwal.Loading(const ATitle: string; const AText: string);
begin
  asm
    Swal.fire({
      title             : ATitle,
      text              : AText,
      allowOutsideClick : false,
      allowEscapeKey    : false,
      showConfirmButton : false,
      didOpen           : function() { Swal.showLoading(); }
    });
  end;
end;

end.
