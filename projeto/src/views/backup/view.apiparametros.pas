unit View.ApiParametros;

// controle de parâmetros do endpoint

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons,
  ExtCtrls, DBGrids, EditExt, DB, dm.bancodados, ZDataset, Grids;

type

  { TfrmApiParametros }

  TfrmApiParametros = class(TForm)
    cboParamTipos: TComboBox;
    dgParametros: TDBGrid;
    dsParametros: TDataSource;
    edtIdParam: TEdit;
    edtEndPoint: TEdit;
    edtParamDescricao: TMemo;
    edtParamPrioridade: TEditExt;
    edtParamNome: TEditExt;
    Label14: TLabel;
    Label16: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label6: TLabel;
    panTitulo: TPanel;
    spbExcluir: TSpeedButton;
    spbNovo: TSpeedButton;
    spbSalvar: TSpeedButton;
    zqParametros: TZQuery;
    procedure dgParametrosCellClick(Column: TColumn);
    procedure dgParametrosPrepareCanvas(sender: TObject; DataCol: Integer;
      Column: TColumn; AState: TGridDrawState);
    procedure edtParamDescricaoEnter(Sender: TObject);
    procedure edtParamDescricaoExit(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormShow(Sender: TObject);
    procedure spbExcluirClick(Sender: TObject);
    procedure spbNovoClick(Sender: TObject);
    procedure spbSalvarClick(Sender: TObject);
    procedure OnDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure OnDrawColumnTitle(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
  private
    FIdEndPoint: Integer;
    FIdParam: Integer;
    procedure CarregaGrid(APesquisa: String);
    procedure Param_Salvar(AIdParam: Integer);
    procedure Param_Ler(AIdParam: Integer);
    procedure Param_Excluir(AIdParam: Integer);
    procedure LimparCampos;
  public
    property IdEndPoint: Integer read FIdEndPoint write FIdEndPoint;
    property IdParam: Integer read FIdParam write FIdParam;
  end;

var
  frmApiResponse: TfrmApiParametros;

implementation

uses
  Service.ApiParametros, Util.Config;

{$R *.lfm}

{ TfrmApiParametros }

procedure TfrmApiParametros.dgParametrosCellClick(Column: TColumn);
// clicou em um idem da lista/grid
begin
  if dgParametros.DataSource.DataSet.RecordCount > 0 then
    Param_Ler( dgParametros.Columns.Items[0].Field.AsInteger );
end;

procedure TfrmApiParametros.dgParametrosDrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Configuracao.OnDBGridDrawColumnCell(Sender, Rect, DataCol, Column, State, 1, 2);
end;

procedure TfrmApiParametros.dgParametrosPrepareCanvas(sender: TObject; DataCol: Integer; Column: TColumn; AState: TGridDrawState);
// altera a cor da fonte quando selecionado uma linha na grid
begin
  dgParametros.Canvas.Font.Color := clBlack;
  dgParametros.SelectedColor := Configuracao.CorSelecaoGrid;
end;

procedure TfrmApiParametros.edtParamDescricaoEnter(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiParametros.edtParamDescricaoExit(Sender: TObject);
begin
  Configuracao.TextBox(Sender, False);
end;

procedure TfrmApiParametros.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  zqParametros.Close;
end;

procedure TfrmApiParametros.FormShow(Sender: TObject);
begin
  dgParametros.SelectedColor := Configuracao.CorSelecaoGrid;
  CarregaGrid('');
  LimparCampos;

  if IdParam > 0 then
    Param_Ler(IdParam);
end;

procedure TfrmApiParametros.spbExcluirClick(Sender: TObject);
begin
  if QuestionDlg('Atenção','Deseja excluir este Parâmetro ?', mtConfirmation, [mrYes, 'Sim', mrNo, 'Não', 'IsDefault'], '') = mrNo then
    exit;

  Param_Excluir( StrToIntDef(edtIdParam.Text, 0) );
end;

procedure TfrmApiParametros.spbNovoClick(Sender: TObject);
begin
  LimparCampos;
  edtParamNome.SetFocus;
end;

procedure TfrmApiParametros.spbSalvarClick(Sender: TObject);
begin
  if FIdEndPoint < 1 then begin
     ShowMessage('Não foi informado o ID do Endpoint!');
     Exit;
  end;

  if Trim(edtParamNome.Text) = '' then begin
     ShowMessage('Informe o nome do parâmetro!');
     Exit;
  end;

  if StrToIntDef(edtIdParam.Text, 0) > 0 then
    if QuestionDlg('Alteração','Confirma as alterações deste Parâmetro ?', mtConfirmation, [mrYes, 'Sim', mrNo, 'Não', 'IsDefault'], '') = mrNo then
       exit;

  //Tudo ok, vamos salvar os dados
  Param_Salvar( StrToIntDef(edtIdParam.Text, 0) );
end;

procedure TfrmApiParametros.OnDrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Configuracao.OnDBGridDrawColumnCell(Sender, Rect, DataCol, Column, State, True, TRowColor.rcDefault);
end;

procedure TfrmApiParametros.OnDrawColumnTitle(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Configuracao.OnDBGridDrawColumnTitle(Sender, Rect, DataCol, Column, State, True);
end;

procedure TfrmApiParametros.CarregaGrid(APesquisa: String);
// carrega a grid
begin
  dgParametros.ClearRows;

  if not ServidorDB.Conexao_DB.Connected then ServidorDB.ChecaConexao;

  zqParametros.Connection := ServidorDB.Conexao_DB;
  zqParametros.Close;
  zqParametros.SQL.Clear;
  zqParametros.SQL.Add('select ');
  zqParametros.SQL.Add('idparam, nome, tipo ');
  zqParametros.SQL.Add('from api_parametros ');
  zqParametros.SQL.Add('where idendpoint = ' + IntToStr(FIdEndPoint) + ' ');

  if Trim(APesquisa) <> '' then
    zqParametros.SQL.Add('and nome like :pesquisa ');  //where concat(nome,descricao) like '%api%'

  zqParametros.SQL.Add('order by prioridade asc ');

  if Trim(APesquisa) <> '' then
    zqParametros.ParamByName('pesquisa').AsString := '%' + APesquisa + '%';

  try
    zqParametros.Open;
  except on e: Exception do
    ShowMessage(e.Message);
  end;
end;

procedure TfrmApiParametros.Param_Salvar(AIdParam: Integer);
// salva o parâmetro
var
  ep: TServiceApiParametros;
begin
  ep := TServiceApiParametros.Create(FIdEndPoint);

  ep.Nome       := Trim(edtParamNome.Text);
  ep.Tipo       := Trim(cboParamTipos.Text);
  ep.Descricao  := Trim(edtParamDescricao.Text);
  ep.Prioridade := StrToIntDef(edtParamPrioridade.Text, 1);

  if ep.Salvar( AIdParam ) then begin
    edtIdParam.Text := IntToStr(ep.IdParam);
    CarregaGrid('');
    ShowMessage('Parâmetro salvo com sucesso!');
    LimparCampos;
    edtParamNome.SetFocus;
  end else
    ShowMessage(ep.GetErroMsg);

  FreeAndNil(ep);
end;

procedure TfrmApiParametros.Param_Ler(AIdParam: Integer);
// ler a parâmetro
var
  ep: TServiceApiParametros;
begin
  LimparCampos;

  ep := TServiceApiParametros.Create(FIdEndPoint);

  if ep.Ler( AIdParam ) then begin
    FIdParam                := AIdParam;
    edtIdParam.Text         := AIdParam.ToString;
    edtParamNome.Text       := ep.Nome;
    cboParamTipos.Text      := ep.Tipo;
    edtParamDescricao.Text  := ep.Descricao;
    edtParamPrioridade.Text := IntToStr(ep.Prioridade);

    edtParamNome.SetFocus;
  end else
    ShowMessage(ep.GetErroMsg);

  FreeAndNil(ep);
end;

procedure TfrmApiParametros.Param_Excluir(AIdParam: Integer);
// exclui est parâmetro
var
  ep: TServiceApiParametros;
begin
  ep := TServiceApiParametros.Create(FIdEndPoint);

  if ep.Excluir( AIdParam ) then begin
    CarregaGrid('');
    ShowMessage('Parâmetro Excluído com sucesso!');
    LimparCampos;
    edtParamNome.SetFocus;
  end else
    ShowMessage(ep.GetErroMsg);

  FreeAndNil(ep);
end;

procedure TfrmApiParametros.LimparCampos;
begin
  edtIdParam.Text := '0';
  edtParamNome.Clear;
  cboParamTipos.ItemIndex := 1; //string
  edtParamDescricao.Clear;

  try
    edtParamPrioridade.Text := IntToStr( dgParametros.DataSource.DataSet.RecordCount + 1 );
  except
    edtParamPrioridade.Text := '1';
  end;
end;

end.

