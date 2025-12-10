unit View.ApiEndPoints;

// Cadastro de EndPoints da Rota Raiz

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls,
  StdCtrls, Buttons, DBGrids, EditExt, DB, dm.bancodados, ZDataset, Grids;

type

  { TfrmApiEndPoints }

  TfrmApiEndPoints = class(TForm)
    cboVerbo: TComboBox;
    CheckBox1: TCheckBox;
    chkProducao: TCheckBox;
    dgEndpoints: TDBGrid;
    dgRespostas: TDBGrid;
    dsEndpoints: TDataSource;
    dsRespostas: TDataSource;
    edtAlteracoes: TMemo;
    edtBody: TMemo;
    edtExemploEndPoint: TEditExt;
    edtParametros: TMemo;
    edtHeaderKey1: TEditExt;
    edtEndPoint: TEditExt;
    edtDescricaoBreve: TEditExt;
    edtAuthorization: TEditExt;
    edtHeaderKey2: TEditExt;
    edtHeaderVal1: TEditExt;
    edtHeaderVal2: TEditExt;
    edtRota: TEdit;
    edtIdEndPoint: TEdit;
    edtPrioridade: TEditExt;
    Label1: TLabel;
    Label10: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    Label15: TLabel;
    lblLerHost: TLabel;
    Label18: TLabel;
    Label19: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    edtDescricaoLonga: TMemo;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    lblAddParam: TLabel;
    panTitulo: TPanel;
    spbExcluir: TSpeedButton;
    spbNovo: TSpeedButton;
    spbSalvar: TSpeedButton;
    spbRespostas: TSpeedButton;
    zqEndpoints: TZQuery;
    zqRespostas: TZQuery;
    procedure dgEndpointsCellClick(Column: TColumn);
    procedure dgEndpointsPrepareCanvas(sender: TObject; DataCol: Integer;
      Column: TColumn; AState: TGridDrawState);
    procedure dgRespostasCellClick(Column: TColumn);
    procedure dgRespostasPrepareCanvas(sender: TObject; DataCol: Integer;
      Column: TColumn; AState: TGridDrawState);
    procedure edtAlteracoesClick(Sender: TObject);
    procedure edtAlteracoesEnter(Sender: TObject);
    procedure edtAlteracoesExit(Sender: TObject);
    procedure edtBodyClick(Sender: TObject);
    procedure edtBodyEnter(Sender: TObject);
    procedure edtBodyExit(Sender: TObject);
    procedure edtEndPointExit(Sender: TObject);
    procedure edtParametrosClick(Sender: TObject);
    procedure edtParametrosEnter(Sender: TObject);
    procedure edtParametrosExit(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormShow(Sender: TObject);
    procedure lblAddParamClick(Sender: TObject);
    procedure lblLerHostClick(Sender: TObject);
    procedure spbExcluirClick(Sender: TObject);
    procedure spbNovoClick(Sender: TObject);
    procedure spbRespostasClick(Sender: TObject);
    procedure spbSalvarClick(Sender: TObject);
    procedure MemoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure OnDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure OnDrawColumnTitle(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
  private
    FIdApi: Integer;
    FIdRota: Integer;
    FIdEndPoint: Integer;
    FNomeEndPoint: String;
    FHost, FPrefixo: String;
    FIdSelecionado: Integer;
    procedure CarregaGridEndPoints(APesquisa: String);
    procedure CarregaGridRespostas(APesquisa: String);
    procedure EndPoint_Salvar(AIdEndPoint: Integer);
    procedure EndPoint_Ler(AIdEndPoint: Integer);
    procedure EndPoint_Excluir(AIdEndPoint: Integer);
    procedure LimparCampos;
    procedure MemoExterno(var Sender: TObject);
    procedure CarregaRota;
    procedure JanelaRespostas(AIdResp: Integer);
    procedure FormatEndPointExemplo;
    procedure PegaParametros;
    function PegaEndpointCompleto: String;
  public
    property IDSelecionado: Integer read FIdSelecionado write FIdSelecionado default 0;
    property IdApi: Integer read FIdApi write FIdApi default 0;
    property IdRota: Integer read FIdRota write FIdRota default 0;
    property Retorno_IdEndPoint: Integer read FIdEndPoint write FIdEndPoint default 0;
    property Retorno_NomeEndPoint: String read FNomeEndPoint  write FNomeEndPoint;
  end;

var
  frmApiEndPoints: TfrmApiEndPoints;

implementation

uses
  LCLType,
  Service.ApiEndPoints, Service.ApiRotas, Service.ApiParametros,
  View.Memo, View.ResponseCodeHelp, View.ApiResponses,
  View.ApiParametros, Util.Config;

{$R *.lfm}

{ TfrmApiEndPoints }

procedure TfrmApiEndPoints.FormShow(Sender: TObject);
begin
  dgEndpoints.SelectedColor := Configuracao.CorSelecaoGrid;
  dgRespostas.SelectedColor := clWhite;
  CarregaGridEndPoints('');
  CarregaGridRespostas('');
  CarregaRota;

  if IDSelecionado > 0 then
    EndPoint_Ler(IDSelecionado);
end;

procedure TfrmApiEndPoints.lblAddParamClick(Sender: TObject);
var
  f: TfrmApiParametros;
begin
  if StrToIntDef(edtIdEndPoint.Text, 0) < 1 then begin
    ShowMessage('Selecione um EndPoint para adicionar Parâmetros!');
    Exit;
  end;

  f := TfrmApiParametros.Create(Self);
  f.IdEndPoint := FIdEndPoint;
  f.edtEndPoint.Text := PegaEndpointCompleto;
  f.IdParam := 0;
  f.ShowModal;
  FreeAndNil(f);

  PegaParametros;
end;

procedure TfrmApiEndPoints.lblLerHostClick(Sender: TObject);
begin
  FormatEndPointExemplo;
end;

procedure TfrmApiEndPoints.dgEndpointsCellClick(Column: TColumn);
// clicou em um idem da lista/grid
begin
  if dgEndpoints.DataSource.DataSet.RecordCount > 0 then
    EndPoint_Ler( dgEndpoints.Columns.Items[0].Field.AsInteger );
end;

procedure TfrmApiEndPoints.OnDrawColumnTitle(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
// desenha a linha de títulos da células
begin
  if (Sender as TDBGrid).Name = 'dgEndpoints' then
    Configuracao.OnDBGridDrawColumnTitle(Sender, Rect, DataCol, Column, State, True);

  if (Sender as TDBGrid).Name = 'dgRespostas' then
    Configuracao.OnDBGridDrawColumnTitle(Sender, Rect, DataCol, Column, State, True);
end;

procedure TfrmApiEndPoints.OnDrawColumnCell(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
// desenha a linha de dados
begin
  if (Sender as TDBGrid).Name = 'dgEndpoints' then
    Configuracao.OnDBGridDrawColumnCell(Sender, Rect, DataCol, Column, State, True, TRowColor.rcDefault);

  if (Sender as TDBGrid).Name = 'dgRespostas' then
    Configuracao.OnDBGridDrawColumnCell(Sender, Rect, DataCol, Column, State, True, TRowColor.rcDefault);
end;

procedure TfrmApiEndPoints.dgEndpointsPrepareCanvas(sender: TObject; DataCol: Integer; Column: TColumn; AState: TGridDrawState);
// altera a cor da fonte quando selecionado uma linha na grid
begin
  dgEndpoints.Canvas.Font.Color := clBlack;
  dgEndpoints.SelectedColor := Configuracao.CorSelecaoGrid;
end;

procedure TfrmApiEndPoints.dgRespostasCellClick(Column: TColumn);
// clicou em um idem da lista/grid
begin
  if dgRespostas.DataSource.DataSet.RecordCount > 0 then begin
    JanelaRespostas( dgRespostas.Columns.Items[0].Field.AsInteger );
  end;
end;

procedure TfrmApiEndPoints.dgRespostasDrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Configuracao.OnDBGridDrawColumnCell(Sender, Rect, DataCol, Column, State, 1, 2);
end;

procedure TfrmApiEndPoints.dgRespostasPrepareCanvas(sender: TObject; DataCol: Integer; Column: TColumn; AState: TGridDrawState);
// altera a cor da fonte quando selecionado uma linha na grid
begin
  dgRespostas.Canvas.Font.Color := clBlack;
  dgRespostas.SelectedColor := clWhite;
end;

procedure TfrmApiEndPoints.edtAlteracoesClick(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiEndPoints.edtAlteracoesEnter(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiEndPoints.edtAlteracoesExit(Sender: TObject);
begin
  Configuracao.TextBox(Sender, False);
end;

procedure TfrmApiEndPoints.edtBodyClick(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiEndPoints.edtBodyEnter(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiEndPoints.edtBodyExit(Sender: TObject);
begin
  Configuracao.TextBox(Sender, False);
end;

procedure TfrmApiEndPoints.edtEndPointExit(Sender: TObject);
begin
  FormatEndPointExemplo;
end;

procedure TfrmApiEndPoints.edtParametrosClick(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiEndPoints.edtParametrosEnter(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiEndPoints.edtParametrosExit(Sender: TObject);
begin
  Configuracao.TextBox(Sender, False);
end;

procedure TfrmApiEndPoints.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  zqEndpoints.Close;
  zqRespostas.Close;
end;

procedure TfrmApiEndPoints.spbExcluirClick(Sender: TObject);
begin
  //if MessageDlg('Atenção','Deseja excluir esta Rota ?', mtConfirmation, mbYesNo, 0) = mrNo then Exit;
  if QuestionDlg('Atenção','Deseja excluir este EndPoint ?', mtConfirmation, [mrYes, 'Sim', mrNo, 'Não', 'IsDefault'], '') = mrNo then
    exit;

  EndPoint_Excluir( StrToIntDef(edtIdEndPoint.Text, 0) );
end;

procedure TfrmApiEndPoints.spbNovoClick(Sender: TObject);
begin
  LimparCampos;
  edtEndPoint.SetFocus;
end;

procedure TfrmApiEndPoints.spbRespostasClick(Sender: TObject);
begin
  if StrToIntDef(edtIdEndPoint.Text, 0) < 1 then
    ShowMessage('Selecione um EndPoint para adicionar Response!')
  else
    JanelaRespostas(0);
end;

procedure TfrmApiEndPoints.spbSalvarClick(Sender: TObject);
begin
  if cboVerbo.ItemIndex < 0 then begin
     ShowMessage('Informe o método / verbo para o EndPoint!');
     Exit;
  end;

  if chkProducao.Checked and Trim(edtAlteracoes.Text).IsEmpty then begin
     ShowMessage('Informe o motivo da alteração deste EndPoint!');
     edtAlteracoes.SetFocus;
     Exit;
  end;

  if StrToIntDef(edtIdEndPoint.Text, 0) > 0 then
    if QuestionDlg('Alteração','Confirma as alterações neste EndPoint ?', mtConfirmation, [mrYes, 'Sim', mrNo, 'Não', 'IsDefault'], '') = mrNo then
       exit;

  //Tudo ok, vamos salvar os dados
  EndPoint_Salvar( StrToIntDef(edtIdEndPoint.Text, 0) );
end;

procedure TfrmApiEndPoints.MemoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
// TMemo KeyDown comum (Uses LCLType;)
begin
  if Key = VK_F12 then begin
    Key := 0;
    MemoExterno(Sender);
  end;
end;

procedure TfrmApiEndPoints.CarregaGridEndPoints(APesquisa: String);
// carrega a grid com os endpoints
begin
  dgEndpoints.ClearRows;

  if not ServidorDB.Conexao_DB.Connected then ServidorDB.ChecaConexao;

  zqEndpoints.Connection := ServidorDB.Conexao_DB;
  zqEndpoints.Close;
  zqEndpoints.SQL.Clear;
  zqEndpoints.SQL.Add('select ');
  zqEndpoints.SQL.Add('i.idendpoint, r.rota, i.metodo, i.endpoint, i.prioridade ');
  zqEndpoints.SQL.Add('from api_endpoints i');
  zqEndpoints.SQL.Add('inner join api_rotas r on r.idrota = i.idrota ');
  zqEndpoints.SQL.Add('where i.idrota = ' + IntToStr(FIdRota) + ' ');

  if Trim(APesquisa) <> '' then
    zqEndpoints.SQL.Add('and i.endpoint like :pesquisa ');  //where concat(nome,descricao) like '%api%'

  zqEndpoints.SQL.Add('order by i.prioridade, i.endpoint asc ');

  if Trim(APesquisa) <> '' then
    zqEndpoints.ParamByName('pesquisa').AsString := '%' + APesquisa + '%';

  try
    zqEndpoints.Open;
  except
    on e: Exception do
       ShowMessage(e.Message);
  end;
end;

procedure TfrmApiEndPoints.CarregaGridRespostas(APesquisa: String);
// carrega a grid de respostas
begin
  dgRespostas.ClearRows;

  if not ServidorDB.Conexao_DB.Connected then ServidorDB.ChecaConexao;

  zqRespostas.Connection := ServidorDB.Conexao_DB;
  zqRespostas.Close;
  zqRespostas.SQL.Clear;
  zqRespostas.SQL.Add('select ');
  zqRespostas.SQL.Add('idresp, idendpoint, codigo, tipo, codigo_txt, resposta ');
  zqRespostas.SQL.Add('from api_responses ');
  zqRespostas.SQL.Add('where idendpoint = ' + Trim(edtIdEndPoint.Text) + ' ');

  if Trim(APesquisa) <> '' then
    zqRespostas.SQL.Add('and codigo_txt like :pesquisa ');  //where concat(nome,descricao) like '%api%'

  zqRespostas.SQL.Add('order by codigo asc ');

  if Trim(APesquisa) <> '' then
    zqRespostas.ParamByName('pesquisa').AsString := '%' + APesquisa + '%';

  try
    zqRespostas.Open;
  except on e: Exception do
    ShowMessage(e.Message);
  end;
end;

procedure TfrmApiEndPoints.EndPoint_Salvar(AIdEndPoint: Integer);
var
  ep: TServiceApiEndPoints;
begin
  ep := TServiceApiEndPoints.Create(FIdRota);

  ep.IsProducao           := chkProducao.Checked;
  ep.Metodo               := Trim(cboVerbo.Text);
  ep.EndPoint             := Trim(edtEndPoint.Text);
  ep.Prioridade           := StrToIntDef(edtPrioridade.Text, 2);
  ep.Descricao            := Trim(edtDescricaoBreve.Text);
  ep.DescricaoLonga       := Trim(edtDescricaoLonga.Text);
  ep.Header_Authorization := Trim(edtAuthorization.Text);
  ep.Header_Key1          := Trim(edtHeaderKey1.Text);
  ep.Header_Val1          := Trim(edtHeaderVal1.Text);
  ep.Header_Key2          := Trim(edtHeaderKey2.Text);
  ep.Header_Val2          := Trim(edtHeaderVal2.Text);
  ep.Body                 := Trim(edtBody.Text);
  ep.Motivo_Alteracao     := Trim(edtAlteracoes.Text);
  ep.Exemplo              := Trim(edtExemploEndPoint.Text);

  if ep.Salvar( AIdEndPoint ) then begin
    Retorno_IdEndPoint   := ep.IdEndPoint;
    Retorno_NomeEndPoint := ep.EndPoint;
    edtIdEndPoint.Text   := IntToStr(ep.IdEndPoint); //id do endpoint
    CarregaGridEndPoints('');
    CarregaGridRespostas('');
    ShowMessage('EndPoint salvo com sucesso!');
  end else
    ShowMessage(ep.GetErroMsg);

  FreeAndNil(ep);
end;

procedure TfrmApiEndPoints.EndPoint_Ler(AIdEndPoint: Integer);
// ler dados do endpoint
var
 ep: TServiceApiEndPoints;
begin
  LimparCampos;
  ep := TServiceApiEndPoints.Create(FIdRota);

  if ep.Ler( AIdEndPoint ) then begin
    FIdEndPoint                  := AIdEndPoint ;
    Retorno_IdEndPoint           := ep.IdEndPoint;
    Retorno_NomeEndPoint         := ep.EndPoint;
    //chkProducao.Checked          := (Length(Trim(ep.Motivo_Alteracao))>0);
    edtIdEndPoint.Text           := IntToStr(ep.IdEndPoint); //id do endpoint
    cboVerbo.Text                := ep.Metodo;
    edtEndPoint.Text             := ep.EndPoint;
    edtPrioridade.Text           := IntToStr(ep.Prioridade);
    edtDescricaoBreve.Text       := ep.Descricao;
    edtDescricaoLonga.Text       := ep.DescricaoLonga;
    edtAuthorization.Text        := ep.Header_Authorization;
    edtHeaderKey1.Text           := ep.Header_Key1;
    edtHeaderVal1.Text           := ep.Header_Val1;
    edtHeaderKey2.Text           := ep.Header_Key2;
    edtHeaderVal2.Text           := ep.Header_Val2;
    edtBody.Text                 := ep.Body;
    edtAlteracoes.Text           := ep.Motivo_Alteracao;
    edtExemploEndPoint.Text      := ep.Exemplo;

    CarregaGridRespostas('');
    PegaParametros;
  end else
    ShowMessage(ep.GetErroMsg);

  FreeAndNil(ep);
end;

procedure TfrmApiEndPoints.EndPoint_Excluir(AIdEndPoint: Integer);
// exclui este endpoint
var
  ep: TServiceApiEndPoints;
begin
  ep := TServiceApiEndPoints.Create(FIdRota);

  if ep.Excluir( AIdEndPoint ) then begin
    LimparCampos;
    CarregaGridEndPoints('');
    FIdEndPoint := 0;
    Retorno_IdEndPoint   := -1;
    Retorno_NomeEndPoint := 'EndPoint Excluído';
    ShowMessage('EndPoint Excluído com sucesso!');
  end else
    ShowMessage(ep.GetErroMsg);

  FreeAndNil(ep);
end;

procedure TfrmApiEndPoints.LimparCampos;
begin
  if cboVerbo.ItemIndex < 0 then cboVerbo.ItemIndex := 0;

  chkProducao.Checked := False;
  IDSelecionado := 0;
  Retorno_IdEndPoint   := 0;
  Retorno_NomeEndPoint := '';
  edtIdEndPoint.Text := '0';
  edtEndPoint.Clear;
  edtPrioridade.Text := '2';
  edtDescricaoBreve.Clear;
  edtDescricaoLonga.Clear;
  edtAuthorization.Clear;
  edtHeaderKey1.Clear;
  edtHeaderVal1.Clear;
  edtHeaderKey2.Clear;
  edtHeaderVal2.Clear;
  edtParametros.Clear;
  edtBody.Clear;
  edtAlteracoes.Clear;
  edtExemploEndPoint.Text := FHost;
  CarregaGridRespostas('');
end;

procedure TfrmApiEndPoints.MemoExterno(var Sender: TObject);
// tela de edição
// https://wiki.lazarus.freepascal.org/key_down
// https://wiki.lazarus.freepascal.org/OnKeyPress
var
  frm: TfrmMemo;
begin
  frm := TfrmMemo.Create(nil);
  frm.SetMemoField := TMemo(Sender);
  frm.ShowModal;
  FreeAndNil(frm);
end;

procedure TfrmApiEndPoints.CarregaRota;
// obtém dados da rota raiz
begin
  with TServiceApiRotas.Create(FIdApi) do begin
    if Ler(FIdRota) then begin
      edtRota.Text := Rota;
      FHost        := APIHost;
      FPrefixo     := APIPrefixo;
    end;
    Free;
  end;
end;

procedure TfrmApiEndPoints.JanelaRespostas(AIdResp: Integer);
//janela de edição de respostas
var
  f: TfrmApiResponse;
begin
  if StrToIntDef(edtIdEndPoint.Text, 0) > 0 then begin
    f := TfrmApiResponse.Create(Self);
    f.IdEndPoint := StrToIntDef(edtIdEndPoint.Text, 0);
    f.edtEndPoint.Text := PegaEndpointCompleto;
    f.IdResp := AIdResp;
    f.ShowModal;
    FreeAndNil(f);
    CarregaGridRespostas('');
  end;
end;

procedure TfrmApiEndPoints.FormatEndPointExemplo;
// formata a url de exemplo para o endpoint
var
  s: string;
begin
  s := FHost + StringReplace('/' + FPrefixo + '/' + Trim(edtRota.Text) + '/' + Trim(edtEndPoint.Text), '//', '/', [rfReplaceAll]);
  while RightStr(s, 1) = '/' do
    s := LeftStr(s, Length(s)-1);

  edtExemploEndPoint.Text := s;
  s := '';
end;

procedure TfrmApiEndPoints.PegaParametros;
//pega lista de parâmetros
begin
  edtParametros.Clear;
  with TServiceApiParametros.Create(FIdEndPoint) do begin
    edtParametros.Text := GetParametros();
    Free;
  end;
end;

function TfrmApiEndPoints.PegaEndpointCompleto: String;
// retorna o endpoint completo, com a rota raiz
begin
  Result := StringReplace('/' + Trim(edtRota.Text) + '/' + Trim(edtEndPoint.Text), '//', '/', [rfReplaceAll]);
  while RightStr(Result, 1) = '/' do
    Result := LeftStr(Result, Length(Result)-1);
end;

end.

