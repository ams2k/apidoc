unit View.ApiRotas;

// Cadastro de Rota Raiz para os EndPoints

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Buttons, DBGrids, EditExt, DB, dm.bancodados, ZDataset, Grids;

type

  { TfrmApiRotas }

  TfrmApiRotas = class(TForm)
    dgRotas: TDBGrid;
    dsRotas: TDataSource;
    edtPesquisar: TEditExt;
    edtRota: TEditExt;
    edtIdRota: TEdit;
    edtPrioridade: TEditExt;
    edtDescricao: TEditExt;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label6: TLabel;
    panTitulo: TPanel;
    spbExcluir: TSpeedButton;
    spbNovo: TSpeedButton;
    spbSalvar: TSpeedButton;
    zqRotas: TZQuery;
    procedure dgRotasCellClick(Column: TColumn);
    procedure dgRotasPrepareCanvas(sender: TObject; DataCol: Integer;
      Column: TColumn; AState: TGridDrawState);
    procedure edtPesquisarChange(Sender: TObject);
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
    FIdApi: Integer;
    FIdRota: Integer;
    FIdSelecionado: Integer;
    FNomeRota: String;
    procedure CarregaGrid(APesquisa: String);
    procedure Rota_Salvar(AIdRota: Integer);
    procedure Rota_Ler(AIdRota: Integer);
    procedure Rota_Excluir(AIdRota: Integer);
    procedure LimparCampos;
  public
     property IDSelecionado: Integer read FIdSelecionado write FIdSelecionado default 0;
     property IdApi: Integer read FIdApi write FIdApi default 0;
     property Retorno_IdRota: Integer read FIdRota  write FIdRota default 0;
     property Retorno_NomeRota: String read FNomeRota  write FNomeRota;
  end;

var
  frmApiRotas: TfrmApiRotas;

implementation

uses
  Service.ApiRotas, util.Config;

{$R *.lfm}

{ TfrmApiRotas }

procedure TfrmApiRotas.edtPesquisarChange(Sender: TObject);
begin
  CarregaGrid(edtPesquisar.Text);
end;

procedure TfrmApiRotas.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
   zqRotas.Close;
end;

procedure TfrmApiRotas.FormShow(Sender: TObject);
begin
  dgRotas.SelectedColor := Configuracao.CorSelecaoGrid;
  CarregaGrid('');

  if FIdSelecionado > 0 then
    Rota_Ler( FIdSelecionado );
  end;

procedure TfrmApiRotas.spbExcluirClick(Sender: TObject);
begin
  //if MessageDlg('Atenção','Deseja excluir esta Rota ?', mtConfirmation, mbYesNo, 0) = mrNo then Exit;
  if QuestionDlg('Atenção','Deseja excluir esta Rota ?', mtConfirmation, [mrYes, 'Sim', mrNo, 'Não', 'IsDefault'], '') = mrNo then
    exit;

  Rota_Excluir( StrToIntDef(edtIdRota.Text, 0) );
end;

procedure TfrmApiRotas.spbNovoClick(Sender: TObject);
begin
  LimparCampos;
  edtRota.SetFocus;
end;

procedure TfrmApiRotas.spbSalvarClick(Sender: TObject);
begin
  if Trim(edtRota.Text).IsEmpty then begin
     ShowMessage('Informe o nome da Rota!');
     Exit;
  end;

  if StrToIntDef(edtIdRota.Text, 0) >0 then
    if QuestionDlg('Alteração','Confirma as alterações nesta Rota ?', mtConfirmation, [mrYes, 'Sim', mrNo, 'Não', 'IsDefault'], '') = mrNo then
       exit;

  //Tudo ok, vamos salvar os dados
  Rota_Salvar( StrToIntDef(edtIdRota.Text, 0) );
end;

procedure TfrmApiRotas.OnDrawColumnCell(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Configuracao.OnDBGridDrawColumnCell(Sender, Rect, DataCol, Column, State, True, TRowColor.rcDefault);
end;

procedure TfrmApiRotas.OnDrawColumnTitle(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Configuracao.OnDBGridDrawColumnTitle(Sender, Rect, DataCol, Column, State, True);
end;

procedure TfrmApiRotas.CarregaGrid(APesquisa: String);
// carrega a grid
begin
  dgRotas.ClearRows;

  if not ServidorDB.Conexao_DB.Connected then ServidorDB.ChecaConexao;

  zqRotas.Connection := ServidorDB.Conexao_DB;
  zqRotas.Close;
  zqRotas.SQL.Clear;
  zqRotas.SQL.Add('select ');
  zqRotas.SQL.Add('idrota, idapi, rota, descricao, prioridade ');
  zqRotas.SQL.Add('from api_rotas ');
  zqRotas.SQL.Add('where idapi = ' + IntToStr(FIdApi) + ' ');  //where concat(nome,descricao) like '%api%'

  if Trim(APesquisa) <> '' then
    zqRotas.SQL.Add('and rota like :pesquisa ');

  zqRotas.SQL.Add('order by prioridade, rota asc ');

  if Trim(APesquisa) <> '' then
    zqRotas.ParamByName('pesquisa').AsString := '%' + APesquisa + '%';

  try
    zqRotas.Open;
  except
    on e: Exception do
       ShowMessage(e.Message);
  end;
end;

procedure TfrmApiRotas.Rota_Salvar(AIdRota: Integer);
// salva a rota
var
  r: TServiceApiRotas;
begin
  r := TServiceApiRotas.Create(FIdApi);

  r.Rota       := Trim(edtRota.Text);
  r.Descricao  := Trim(edtDescricao.Text);
  r.Prioridade := StrToIntDef(edtPrioridade.Text, 2);

  if r.Salvar( AIdRota ) then begin
    Retorno_IdRota   := r.IdRota;
    Retorno_NomeRota := r.Rota;
    edtIdRota.Text   := IntToStr(r.IdRota);
    CarregaGrid('');
    ShowMessage('Rota salva com sucesso!');
    spbNovoClick(spbNovo);
  end else
    ShowMessage(r.GetErroMsg);

  FreeAndNil(r);
end;

procedure TfrmApiRotas.Rota_Ler(AIdRota: Integer);
// ler dados da rota
var
  r: TServiceApiRotas;
begin
  LimparCampos;
  r := TServiceApiRotas.Create(FIdApi);

  if r.Ler( AIdRota ) then begin
    Retorno_IdRota     := r.IdRota;
    Retorno_NomeRota   := r.Rota;
    edtIdRota.Text     := IntToStr(r.IdRota);
    edtRota.Text       := r.Rota;
    edtDescricao.Text  := r.Descricao;
    edtPrioridade.Text := IntToStr(r.Prioridade);
  end else
    ShowMessage(r.GetErroMsg);

  FreeAndNil(r);
end;

procedure TfrmApiRotas.Rota_Excluir(AIdRota: Integer);
// Exclui a rota
var
  r: TServiceApiRotas;
begin
  r := TServiceApiRotas.Create(FIdApi);

  if r.Excluir( AIdRota ) then begin
    LimparCampos;
    CarregaGrid('');
    Retorno_IdRota   := -1;
    Retorno_NomeRota := 'Rota Excluída!';
    ShowMessage('Rota Excluída com sucesso!');
    spbNovoClick(spbNovo);
  end else
    ShowMessage(r.GetErroMsg);

  FreeAndNil(r);
end;

procedure TfrmApiRotas.LimparCampos;
begin
  IDSelecionado := 0;
  Retorno_IdRota   := 0;
  Retorno_NomeRota := '';
  edtIdRota.Text := '0';
  edtRota.Clear;
  edtPrioridade.Text := '2';
  edtDescricao.Clear;
end;

procedure TfrmApiRotas.dgRotasCellClick(Column: TColumn);
// clicou em um idem da lista/grid
begin
  if dgRotas.DataSource.DataSet.RecordCount > 0 then
    Rota_Ler( dgRotas.Columns.Items[0].Field.AsInteger ); //idrota
end;

procedure TfrmApiRotas.dgRotasDrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Configuracao.OnDBGridDrawColumnCell(Sender, Rect, DataCol, Column, State, 2, 4);
end;

procedure TfrmApiRotas.dgRotasPrepareCanvas(sender: TObject; DataCol: Integer; Column: TColumn; AState: TGridDrawState);
// altera a cor da fonte quando selecionado uma linha na grid
begin
  dgRotas.Canvas.Font.Color := clBlack;
  dgRotas.SelectedColor := Configuracao.CorSelecaoGrid;
end;

end.

