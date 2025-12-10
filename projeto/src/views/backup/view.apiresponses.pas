unit View.ApiResponses;

// controle de respostas do endpoint

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons,
  ExtCtrls, DBGrids, EditExt, DB, dm.bancodados, ZDataset, Grids;

type

  { TfrmApiResponse }

  TfrmApiResponse = class(TForm)
    cboCodigos: TComboBox;
    dgRespostas: TDBGrid;
    dsRespostas: TDataSource;
    edtContentType: TEditExt;
    edtIdResp: TEdit;
    edtEndPoint: TEdit;
    edtResponseCode: TEditExt;
    edtResponse: TMemo;
    Label14: TLabel;
    Label15: TLabel;
    Label16: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    lblExemploContentType: TLabel;
    panTitulo: TPanel;
    spbExcluir: TSpeedButton;
    spbNovo: TSpeedButton;
    spbSalvar: TSpeedButton;
    zqRespostas: TZQuery;
    procedure cboCodigosChange(Sender: TObject);
    procedure dgRespostasCellClick(Column: TColumn);
    procedure dgRespostasPrepareCanvas(sender: TObject; DataCol: Integer;
      Column: TColumn; AState: TGridDrawState);
    procedure edtContentTypeEnter(Sender: TObject);
    procedure edtResponseClick(Sender: TObject);
    procedure edtResponseCodeExit(Sender: TObject);
    procedure edtResponseEnter(Sender: TObject);
    procedure edtResponseExit(Sender: TObject);
    procedure edtResponseKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormShow(Sender: TObject);
    procedure lblExemploContentTypeClick(Sender: TObject);
    procedure spbExcluirClick(Sender: TObject);
    procedure spbNovoClick(Sender: TObject);
    procedure spbSalvarClick(Sender: TObject);
    procedure OnDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure OnDrawColumnTitle(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
  private
    FIdEndPoint: Integer;
    FIdResp: Integer;
    procedure CarregaGrid(APesquisa: String);
    procedure Response_Salvar(AIdResp: Integer);
    procedure Response_Ler(AIdResp: Integer);
    procedure Response_Excluir(AIdResp: Integer);
    procedure LimparCampos;
    procedure MemoExterno(var Sender: TObject);
    procedure SelecionaComboCodigos(AValor: String);
  public
    property IdEndPoint: Integer read FIdEndPoint write FIdEndPoint;
    property IdResp: Integer read FIdResp write FIdResp;
  end;

var
  frmApiResponse: TfrmApiResponse;

implementation

uses
  LCLType, LCLIntf,
  Service.ApiResponses, View.Memo, View.ResponseCodeHelp, Util.Config;

{$R *.lfm}

{ TfrmApiResponse }

procedure TfrmApiResponse.dgRespostasCellClick(Column: TColumn);
// clicou em um idem da lista/grid
begin
  if dgRespostas.DataSource.DataSet.RecordCount > 0 then
    Response_Ler( dgRespostas.Columns.Items[0].Field.AsInteger );
end;

procedure TfrmApiResponse.dgRespostasDrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Configuracao.OnDBGridDrawColumnCell(Sender, Rect, DataCol, Column, State, 1, 2);
end;

procedure TfrmApiResponse.cboCodigosChange(Sender: TObject);
// código selecionado
begin
  if (cboCodigos.ItemIndex > 0) then
    edtResponseCode.Text := Trim(LeftStr(cboCodigos.Text, 5));
end;

procedure TfrmApiResponse.dgRespostasPrepareCanvas(sender: TObject; DataCol: Integer; Column: TColumn; AState: TGridDrawState);
// altera a cor da fonte quando selecionado uma linha na grid
begin
  dgRespostas.Canvas.Font.Color := clBlack;
  dgRespostas.SelectedColor := Configuracao.CorSelecaoGrid;
end;

procedure TfrmApiResponse.edtContentTypeEnter(Sender: TObject);
begin
  if Trim(edtContentType.Text).IsEmpty then
    edtContentType.Text := 'application/json';
end;

procedure TfrmApiResponse.edtResponseClick(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiResponse.edtResponseCodeExit(Sender: TObject);
// seleciona na combo
begin
  SelecionaComboCodigos(edtResponseCode.Text);
end;

procedure TfrmApiResponse.edtResponseEnter(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiResponse.edtResponseExit(Sender: TObject);
begin
  Configuracao.TextBox(Sender, False);
end;

procedure TfrmApiResponse.edtResponseKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
// TMemo KeyDown comum (Uses LCLType;)
begin
  if Key = VK_F12 then begin
    Key := 0;
    MemoExterno(Sender);
  end;
end;

procedure TfrmApiResponse.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  zqRespostas.Close;
end;

procedure TfrmApiResponse.FormShow(Sender: TObject);
begin
  dgRespostas.SelectedColor := Configuracao.CorSelecaoGrid;
  CarregaGrid('');

  if IdResp > 0 then
    Response_Ler(IdResp);
end;

procedure TfrmApiResponse.lblExemploContentTypeClick(Sender: TObject);
begin
  try
    OpenURL('https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Content-Type'); // LCLIntf
  except
  end;
end;

procedure TfrmApiResponse.spbExcluirClick(Sender: TObject);
begin
  if QuestionDlg('Atenção','Deseja excluir esta Resposta ?', mtConfirmation, [mrYes, 'Sim', mrNo, 'Não', 'IsDefault'], '') = mrNo then
    exit;

  Response_Excluir( StrToIntDef(edtIdResp.Text, 0) );
end;

procedure TfrmApiResponse.spbNovoClick(Sender: TObject);
begin
  LimparCampos;
  edtEndPoint.SetFocus;
end;

procedure TfrmApiResponse.spbSalvarClick(Sender: TObject);
begin
  if StrToIntDef(edtResponseCode.Text, 0) < 100 then begin
     ShowMessage('Informe o código de resposta!');
     Exit;
  end;

  if Trim(edtContentType.Text) = '' then begin
     ShowMessage('Informe o content-type da resposta!');
     Exit;
  end;

  if StrToIntDef(edtIdResp.Text, 0) > 0 then
    if QuestionDlg('Alteração','Confirma as alterações desta Resposta ?', mtConfirmation, [mrYes, 'Sim', mrNo, 'Não', 'IsDefault'], '') = mrNo then
       exit;

  //Tudo ok, vamos salvar os dados
  Response_Salvar( StrToIntDef(edtIdResp.Text, 0) );
end;

procedure TfrmApiResponse.OnDrawColumnCell(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Configuracao.OnDBGridDrawColumnCell(Sender, Rect, DataCol, Column, State, True, TRowColor.rcDefault);
end;

procedure TfrmApiResponse.OnDrawColumnTitle(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Configuracao.OnDBGridDrawColumnTitle(Sender, Rect, DataCol, Column, State, True);
end;

procedure TfrmApiResponse.CarregaGrid(APesquisa: String);
// carrega a grid
begin
  dgRespostas.ClearRows;

  if not ServidorDB.Conexao_DB.Connected then ServidorDB.ChecaConexao;

  zqRespostas.Connection := ServidorDB.Conexao_DB;
  zqRespostas.Close;
  zqRespostas.SQL.Clear;
  zqRespostas.SQL.Add('select ');
  zqRespostas.SQL.Add('idresp, codigo, codigo_txt ');
  zqRespostas.SQL.Add('from api_responses ');
  zqRespostas.SQL.Add('where idendpoint = ' + IntToStr(FIdEndPoint) + ' ');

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

procedure TfrmApiResponse.Response_Salvar(AIdResp: Integer);
// salva a resposta
var
  ep: TServiceAPIResponse;
begin
  ep := TServiceAPIResponse.Create(FIdEndPoint);

  ep.Codigo   := StrToIntDef(edtResponseCode.Text, 200);
  ep.Tipo     := Trim(edtContentType.Text);
  ep.Resposta := Trim(edtResponse.Text);

  if ep.Salvar( AIdResp ) then begin
    edtIdResp.Text := IntToStr(ep.IdResp);
    CarregaGrid('');
    ShowMessage('Resposta salva com sucesso!');
    LimparCampos;
    edtResponseCode.SetFocus;
  end else
    ShowMessage(ep.GetErroMsg);

  FreeAndNil(ep);
end;

procedure TfrmApiResponse.Response_Ler(AIdResp: Integer);
// ler a resposta
var
  ep: TServiceAPIResponse;
begin
  LimparCampos;

  ep := TServiceAPIResponse.Create(FIdEndPoint);

  if ep.Ler( AIdResp ) then begin
    FIdResp              := AIdResp;
    edtIdResp.Text       := AIdResp.ToString;
    edtResponseCode.Text := ep.Codigo.ToString;
    edtContentType.Text  := ep.Tipo;
    edtResponse.Text     := ep.Resposta;

    SelecionaComboCodigos(ep.Codigo.ToString);
  end else
    ShowMessage(ep.GetErroMsg);

  FreeAndNil(ep);
end;

procedure TfrmApiResponse.Response_Excluir(AIdResp: Integer);
// exclui esta resposta
var
  ep: TServiceAPIResponse;
begin
  ep := TServiceAPIResponse.Create(FIdEndPoint);

  if ep.Excluir( AIdResp ) then begin
    CarregaGrid('');
    ShowMessage('Resposta Excluída com sucesso!');
    LimparCampos;
    edtResponseCode.SetFocus;
  end else
    ShowMessage(ep.GetErroMsg);

  FreeAndNil(ep);
end;

procedure TfrmApiResponse.LimparCampos;
begin
  edtIdResp.Text := '0';
  cboCodigos.ItemIndex := 0; //4= 200 ok
  edtResponseCode.Clear;
  edtContentType.Text := 'application/json';
  edtResponse.Clear;
end;

procedure TfrmApiResponse.MemoExterno(var Sender: TObject);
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

procedure TfrmApiResponse.SelecionaComboCodigos(AValor: String);
//seleciona um item na combo de códigos de response
var
  i: Integer;
begin
  if Pos(AValor, cboCodigos.Text) < 1 then
    for i:= 0 to cboCodigos.Items.Count -1 do begin
      if Trim(LeftStr(cboCodigos.Items[i], 5)) = Trim(AValor) then begin
        cboCodigos.ItemIndex := i;
        Break;
      end;
    end;
end;

end.

