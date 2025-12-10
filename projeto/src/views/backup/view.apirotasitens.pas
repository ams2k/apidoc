unit View.ApiRotasEndPoints;

// Cadastro de EndPoints da Rota Raiz

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Buttons, DBGrids, EditExt, DB, dm.bancodados, ZDataset, Grids, LCLType;

type

  { TfrmApiRotasEndPoints }

  TfrmApiRotasEndPoints = class(TForm)
    cboVerbo: TComboBox;
    chkProducao: TCheckBox;
    dgEndpoints: TDBGrid;
    dsEndpoints: TDataSource;
    edtResponseErrorCode: TEditExt;
    edtAlteracoes: TMemo;
    edtResponseOKMessage: TMemo;
    edtParametros: TMemo;
    edtBody: TMemo;
    edtHeaderKey1: TEditExt;
    edtEndPoint: TEditExt;
    edtDescricaoBreve: TEditExt;
    edtAuthorization: TEditExt;
    edtHeaderKey2: TEditExt;
    edtResponseOKCode: TEditExt;
    edtHeaderVal1: TEditExt;
    edtHeaderVal2: TEditExt;
    edtResponseErrorMessage: TMemo;
    edtRota: TEdit;
    edtIdItem: TEdit;
    edtPrioridade: TEditExt;
    Label1: TLabel;
    Label10: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    Label15: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    Label18: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    edtDescricaoLonga: TMemo;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    panTitulo: TPanel;
    spbExcluir: TSpeedButton;
    spbNovo: TSpeedButton;
    spbSalvar: TSpeedButton;
    zqEndpoints: TZQuery;
    procedure dgEndpointsCellClick(Column: TColumn);
    procedure dgEndpointsPrepareCanvas(sender: TObject; DataCol: Integer;
      Column: TColumn; AState: TGridDrawState);
    procedure edtAlteracoesClick(Sender: TObject);
    procedure edtAlteracoesEnter(Sender: TObject);
    procedure edtAlteracoesExit(Sender: TObject);
    procedure edtBodyClick(Sender: TObject);
    procedure edtBodyEnter(Sender: TObject);
    procedure edtBodyExit(Sender: TObject);
    procedure edtParametrosClick(Sender: TObject);
    procedure edtParametrosEnter(Sender: TObject);
    procedure edtParametrosExit(Sender: TObject);
    procedure edtResponseErrorCodeKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure edtResponseErrorMessageClick(Sender: TObject);
    procedure edtResponseErrorMessageEnter(Sender: TObject);
    procedure edtResponseErrorMessageExit(Sender: TObject);
    procedure edtResponseOKCodeKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure edtResponseOKMessageClick(Sender: TObject);
    procedure edtResponseOKMessageEnter(Sender: TObject);
    procedure edtResponseOKMessageExit(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormShow(Sender: TObject);
    procedure spbExcluirClick(Sender: TObject);
    procedure spbNovoClick(Sender: TObject);
    procedure spbSalvarClick(Sender: TObject);
    procedure MemoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FIdApi: Integer;
    FIdRota: Integer;
    FIdEndPoint: Integer;
    FNomeEndPoint: String;
    FIdSelecionado: Integer;
    procedure CarregaGrid(APesquisa: String);
    procedure EndPoint_Salvar(AIdItem: Integer);
    procedure EndPoint_Ler(AIdItem: Integer);
    procedure EndPoint_Excluir(AIdItem: Integer);
    procedure LimparCampos;
    procedure MemoExterno(var Sender: TObject);
    procedure CarregaRota;
  public
    property IDSelecionado: Integer read FIdSelecionado write FIdSelecionado default 0;
    property IdApi: Integer read FIdApi write FIdApi default 0;
    property IdRota: Integer read FIdRota write FIdRota default 0;
    property Retorno_IdEndPoint: Integer read FIdEndPoint write FIdEndPoint default 0;
    property Retorno_NomeEndPoint: String read FNomeEndPoint  write FNomeEndPoint;
  end;

var
  frmApiRotasItens: TfrmApiRotasEndPoints;

implementation

uses
  Service.ApiRotasEndPoints, Service.ApiRotas, Util.Config, View.Memo, View.ResponseCodeHelp;

{$R *.lfm}

{ TfrmApiRotasEndPoints }

procedure TfrmApiRotasEndPoints.FormShow(Sender: TObject);
begin
  dgEndpoints.SelectedColor := Configuracao.CorSelecaoGrid;
  CarregaGrid('');
  CarregaRota;

  if IDSelecionado > 0 then
    EndPoint_Ler(IDSelecionado);
end;

procedure TfrmApiRotasEndPoints.dgEndpointsCellClick(Column: TColumn);
// clicou em um idem da lista/grid
begin
  if dgEndpoints.DataSource.DataSet.RecordCount > 0 then
    EndPoint_Ler( dgEndpoints.Columns.Items[0].Field.AsInteger );
end;

procedure TfrmApiRotasEndPoints.dgEndpointsPrepareCanvas(sender: TObject; DataCol: Integer; Column: TColumn; AState: TGridDrawState);
// altera a cor da fonte quando selecionado uma linha na grid
begin
  dgEndpoints.Canvas.Font.Color := clBlack;
  dgEndpoints.SelectedColor := Configuracao.CorSelecaoGrid;
end;

procedure TfrmApiRotasEndPoints.edtAlteracoesClick(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiRotasEndPoints.edtAlteracoesEnter(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiRotasEndPoints.edtAlteracoesExit(Sender: TObject);
begin
  Configuracao.TextBox(Sender, False);
end;

procedure TfrmApiRotasEndPoints.edtBodyClick(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiRotasEndPoints.edtBodyEnter(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiRotasEndPoints.edtBodyExit(Sender: TObject);
begin
  Configuracao.TextBox(Sender, False);
end;

procedure TfrmApiRotasEndPoints.edtParametrosClick(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiRotasEndPoints.edtParametrosEnter(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiRotasEndPoints.edtParametrosExit(Sender: TObject);
begin
  Configuracao.TextBox(Sender, False);
end;

procedure TfrmApiRotasEndPoints.edtResponseErrorCodeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  f: TfrmResponseCode;
begin
  if Key = VK_F1 then begin
    Key := 0;
    f := TfrmResponseCode.Create(Self);
    f.PageControl1.TabIndex := 3;
    f.Show;
  end;
end;

procedure TfrmApiRotasEndPoints.edtResponseErrorMessageClick(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiRotasEndPoints.edtResponseErrorMessageEnter(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiRotasEndPoints.edtResponseErrorMessageExit(Sender: TObject);
begin
  Configuracao.TextBox(Sender, False);
end;

procedure TfrmApiRotasEndPoints.edtResponseOKCodeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  f: TfrmResponseCode;
begin
  if Key = VK_F1 then begin
    Key := 0;
    f := TfrmResponseCode.Create(Self);
    f.PageControl1.TabIndex := 1;
    f.Show;
  end;
end;

procedure TfrmApiRotasEndPoints.edtResponseOKMessageClick(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiRotasEndPoints.edtResponseOKMessageEnter(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiRotasEndPoints.edtResponseOKMessageExit(Sender: TObject);
begin
  Configuracao.TextBox(Sender, False);
end;

procedure TfrmApiRotasEndPoints.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  zqEndpoints.Close;
end;

procedure TfrmApiRotasEndPoints.spbExcluirClick(Sender: TObject);
begin
  //if MessageDlg('Atenção','Deseja excluir esta Rota ?', mtConfirmation, mbYesNo, 0) = mrNo then Exit;
   if QuestionDlg('Atenção','Deseja excluir este EndPoint ?', mtConfirmation, [mrYes, 'Sim', mrNo, 'Não', 'IsDefault'], '') = mrNo then
     exit;

  EndPoint_Excluir( StrToIntDef(edtIdItem.Text, 0) );
end;

procedure TfrmApiRotasEndPoints.spbNovoClick(Sender: TObject);
begin
  LimparCampos;
  edtEndPoint.SetFocus;
end;

procedure TfrmApiRotasEndPoints.spbSalvarClick(Sender: TObject);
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

  if StrToIntDef(edtIdItem.Text, 0) > 0 then
    if QuestionDlg('Alteração','Confirma as alterações deste EndPoint ?', mtConfirmation, [mrYes, 'Sim', mrNo, 'Não', 'IsDefault'], '') = mrNo then
       exit;

  //Tudo ok, vamos salvar os dados
  EndPoint_Salvar( StrToIntDef(edtIdItem.Text, 0) );
end;

procedure TfrmApiRotasEndPoints.MemoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
// TMemo KeyDown comum (Uses LCLType;)
begin
  if Key = VK_F12 then begin
    Key := 0;
    MemoExterno(Sender);
  end;
end;

procedure TfrmApiRotasEndPoints.CarregaGrid(APesquisa: String);
// carrega a grid
begin
  dgEndpoints.ClearRows;

  if not ServidorDB.Conexao_DB.Connected then ServidorDB.ChecaConexao;

  zqEndpoints.Connection := ServidorDB.Conexao_DB;
  zqEndpoints.Close;
  zqEndpoints.SQL.Clear;
  zqEndpoints.SQL.Add('select ');
  zqEndpoints.SQL.Add('i.iditem, r.rota, i.metodo, i.endpoint, i.prioridade ');
  zqEndpoints.SQL.Add('from api_rotas_itens i');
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

procedure TfrmApiRotasEndPoints.EndPoint_Salvar(AIdItem: Integer);
var
  ep: TServiceApiRotasItens;
begin
  ep := TServiceApiRotasItens.Create(FIdRota);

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
  ep.Parametros           := Trim(edtParametros.Text);
  ep.Body                 := Trim(edtBody.Text);
  ep.Response_OK_Code     := Trim(edtResponseOKCode.Text);
  ep.Response_OK_Msg      := Trim(edtResponseOKMessage.Text);
  ep.Response_Error_Code  := Trim(edtResponseErrorCode.Text);
  ep.Response_Error_Msg   := Trim(edtResponseErrorMessage.Text);
  ep.Motivo_Alteracao     := Trim(edtAlteracoes.Text);

  if ep.Salvar( AIdItem ) then begin
    Retorno_IdEndPoint   := ep.IdItem;
    Retorno_NomeEndPoint := ep.EndPoint;
    edtIdItem.Text := IntToStr(ep.IdItem); //id do endpoint
    CarregaGrid('');
    ShowMessage('EndPoint salvo com sucesso!');
    edtEndPoint.SetFocus;
  end else
    ShowMessage(ep.GetErroMsg);

  FreeAndNil(ep);
end;

procedure TfrmApiRotasEndPoints.EndPoint_Ler(AIdItem: Integer);
// ler dados do endpoint
var
 ep: TServiceApiRotasItens;
begin
  LimparCampos;
  ep := TServiceApiRotasItens.Create(FIdRota);

  if ep.Ler( AIdItem ) then begin
    Retorno_IdEndPoint           := ep.IdItem;
    Retorno_NomeEndPoint         := ep.EndPoint;
    //chkProducao.Checked          := (Length(Trim(ep.Motivo_Alteracao))>0);
    edtIdItem.Text               := IntToStr(ep.IdItem); //id do endpoint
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
    edtParametros.Text           := ep.Parametros;
    edtBody.Text                 := ep.Body;
    edtResponseOKCode.Text       := ep.Response_OK_Code;
    edtResponseOKMessage.Text    := ep.Response_OK_Msg;
    edtResponseErrorCode.Text    := ep.Response_Error_Code;
    edtResponseErrorMessage.Text := ep.Response_Error_Msg;
    edtAlteracoes.Text           := ep.Motivo_Alteracao;
  end else
    ShowMessage(ep.GetErroMsg);

  FreeAndNil(ep);
end;

procedure TfrmApiRotasEndPoints.EndPoint_Excluir(AIdItem: Integer);
// exclui este endpoint
var
  ep: TServiceApiRotasItens;
begin
  ep := TServiceApiRotasItens.Create(FIdRota);

  if ep.Excluir( StrToIntDef(edtIdItem.Text, 0) ) then begin
    LimparCampos;
    CarregaGrid('');
    Retorno_IdEndPoint   := -1;
    Retorno_NomeEndPoint := 'EndPoint Excluído';
    ShowMessage('EndPoint Excluído com sucesso!');
    edtEndPoint.SetFocus;
  end else
    ShowMessage(ep.GetErroMsg);

  FreeAndNil(ep);
end;

procedure TfrmApiRotasEndPoints.LimparCampos;
begin
  if cboVerbo.ItemIndex < 0 then cboVerbo.ItemIndex := 0;

  chkProducao.Checked := False;
  IDSelecionado := 0;
  Retorno_IdEndPoint   := 0;
  Retorno_NomeEndPoint := '';
  edtIdItem.Text := '0';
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
  edtResponseOKCode.Clear;
  edtResponseOKMessage.Clear;
  edtResponseErrorCode.Clear;
  edtResponseErrorMessage.Clear;
  edtAlteracoes.Clear;
end;

procedure TfrmApiRotasEndPoints.MemoExterno(var Sender: TObject);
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

procedure TfrmApiRotasEndPoints.CarregaRota;
// obtém dados da rota raiz
var
  r: TServiceApiRotas;
begin
  r := TServiceApiRotas.Create(FIdApi);

  if r.Ler(FIdRota) then bein
     edtRota.Text := r.Rota;

  FreeAndNil(r);
end;

end.

