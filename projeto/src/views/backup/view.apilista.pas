unit View.ApiLista;

// Listagem de APIs existentes

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, DB, dm.bancodados, EditExt, Forms, Controls, Graphics,
  Dialogs, ExtCtrls, Grids, DBGrids, Buttons, ZDataset, StdCtrls;

type

  { TfrmApiLista } 

  TfrmApiLista = class(TForm)
    dgApiLista: TDBGrid;
    dsApi: TDataSource;
    dgApi: TDBGrid;
    edtPesquisar: TEditExt;
    Label1: TLabel;
    lblSelecionado: TLabel;
    panTop: TPanel;
    spbConfirmar: TSpeedButton;
    zqApi: TZQuery;
    procedure dgApiListaCellClick(Column: TColumn);
    procedure dgApiListaPrepareCanvas(sender: TObject; DataCol: Integer;
      Column: TColumn; AState: TGridDrawState);
    procedure edtPesquisarChange(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormShow(Sender: TObject);
    procedure spbConfirmarClick(Sender: TObject);
    procedure OnDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure OnDrawColumnTitle(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
  private
    FIdSelecionado: Integer;
    procedure CarregaGrid(APesquisa: String);
  public
     property IDSelecionado: Integer read FIdSelecionado default 0;
  end;

var
  frmApiLista: TfrmApiLista;

implementation

uses
  Service.ApiInfo, Util.Config;

{$R *.lfm}

{ TfrmApiLista }

procedure TfrmApiLista.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
// fecha a query
begin
   zqApi.Close;
end;

procedure TfrmApiLista.dgApiListaCellClick(Column: TColumn);
// clicou em um idem da lista/grid
begin
  if dgApiLista.DataSource.DataSet.RecordCount > 0 then begin
      FIdSelecionado := dgApiLista.Columns.Items[0].Field.AsInteger; //idapi
      lblSelecionado.Caption := dgApiLista.Columns.Items[1].Field.AsString;
  end;
end;

procedure TfrmApiLista.dgApiListaDrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Configuracao.OnDBGridDrawColumnCell(Sender, Rect, DataCol, Column, State, 1, 2);
end;

procedure TfrmApiLista.dgApiListaPrepareCanvas(sender: TObject;
  DataCol: Integer; Column: TColumn; AState: TGridDrawState);
// altera a cor da fonte quando selecionado uma linha na grid
begin
  dgApiLista.Canvas.Font.Color := clBlack;
  dgApiLista.SelectedColor := Configuracao.CorSelecaoGrid;
end;

procedure TfrmApiLista.edtPesquisarChange(Sender: TObject);
begin
  CarregaGrid(edtPesquisar.Text);
end;

procedure TfrmApiLista.FormShow(Sender: TObject);
// configurações iniciais e carga da grid
begin
  lblSelecionado.Caption   := '';
  dgApiLista.SelectedColor := Configuracao.CorSelecaoGrid; // RGBToColor(255,181,106);

  FIdSelecionado := 0;
  CarregaGrid('');
end;

procedure TfrmApiLista.spbConfirmarClick(Sender: TObject);
// retorna o ID da aposta selecionada na grid
begin
  if FIdSelecionado < 1 then begin
     ShowMessage('Selecione um nome de API na lista!');
     Exit;
  end;

  Close;
end;

procedure TfrmApiLista.OnDrawColumnCell(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Configuracao.OnDBGridDrawColumnCell(Sender, Rect, DataCol, Column, State, True, TRowColor.rcDefault);
end;

procedure TfrmApiLista.OnDrawColumnTitle(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  Configuracao.OnDBGridDrawColumnTitle(Sender, Rect, DataCol, Column, State, True);
end;

procedure TfrmApiLista.CarregaGrid(APesquisa: String);
// carrega a grid
begin
  FIdSelecionado := 0;
  dgApiLista.ClearRows;

  if not ServidorDB.Conexao_DB.Connected then ServidorDB.ChecaConexao;

  zqApi.Connection := ServidorDB.Conexao_DB;
  zqApi.Close;
  zqApi.SQL.Clear;
  zqApi.SQL.Add('select ');
  zqApi.SQL.Add('idapi, nome, prefixo ');
  zqApi.SQL.Add('from api_info ');

  if Trim(APesquisa) <> '' then
    zqApi.SQL.Add('where nome like :pesquisa '); //where concat(nome,descricao) like '%api%'

  zqApi.SQL.Add('order by nome asc ');

  if Trim(APesquisa) <> '' then
    zqApi.ParamByName('pesquisa').AsString := '%' + APesquisa + '%';

  try
    zqApi.Open;
  except
    on e: Exception do
       ShowMessage(e.Message);
  end;
end;

end.

