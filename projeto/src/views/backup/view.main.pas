unit View.Main;

// Tela principal de controle de APIs

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, LCLIntf, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, Buttons, Grids, DBGrids, EditExt, DB, dm.bancodados, ZDataset;

type

  { TfrmMain }

  TfrmMain = class(TForm)
    dgEndpoints: TDBGrid;
    dgRotas: TDBGrid;
    edtRotaPesquisa: TEditExt;
    edtEndPointPesquisa: TEditExt;
    imgIcones: TImageList;
    Label1: TLabel;
    Label2: TLabel;
    lblApiRodapeTitulo: TLabel;
    lblApiTitulo1: TLabel;
    lblApiRodapeTitulo1: TLabel;
    lblApiRodapeTitulo2: TLabel;
    lblAutor: TLabel;
    lblApiNome: TLabel;
    lblApiRota: TLabel;
    lblApiEndPoint: TLabel;
    lblApiTitulo2: TLabel;
    lblApiTitulo3: TLabel;
    lblAutor1: TLabel;
    panApiRodape: TPanel;
    panApiEndPoint: TPanel;
    panApiRotas: TPanel;
    panApiInfo: TPanel;
    panRodape: TPanel;
    panTitulo: TPanel;
    spbGerarDocumento: TSpeedButton;
    spbConfigurarAPI: TSpeedButton;
    spbRotaNova: TSpeedButton;
    spbAbrirApi: TSpeedButton;
    spbEndPointNovo: TSpeedButton;
    spbRotaEditar: TSpeedButton;
    spbEndPointEditar: TSpeedButton;
    procedure dgEndpointsCellClick(Column: TColumn);
    procedure dgEndpointsPrepareCanvas(sender: TObject; DataCol: Integer;
      Column: TColumn; AState: TGridDrawState);
    procedure dgRotasCellClick(Column: TColumn);
    procedure dgRotasPrepareCanvas(sender: TObject; DataCol: Integer;
      Column: TColumn; AState: TGridDrawState);
    procedure edtEndPointPesquisaChange(Sender: TObject);
    procedure edtRotaPesquisaChange(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure spbAbrirApiClick(Sender: TObject);
    procedure spbConfigurarAPIClick(Sender: TObject);
    procedure spbEndPointEditarClick(Sender: TObject);
    procedure spbEndPointNovoClick(Sender: TObject);
    procedure spbGerarDocumentoClick(Sender: TObject);
    procedure spbRotaEditarClick(Sender: TObject);
    procedure spbRotaNovaClick(Sender: TObject);
    procedure OnDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure OnDrawColumnTitle(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
  private
    FIdApi: Integer;
    FIdRota: Integer;
    FIdEndPoint: Integer;
    procedure Api_LimparTudo;
    procedure Api_Ler(AIdApi: Integer);
    procedure Api_GerarDocumento(AIdApi: Integer);
    procedure Rota_Limpar;
    procedure Rota_Ler(AIdRota: Integer);
    procedure EndPoint_Limpar;
    procedure EndPoint_Ler(AIdEndPoint: Integer);
    procedure CarregaGridRotas(APesquisa: String);
    procedure CarregaGridEndPoints(APesquisa: String);
  public

  end;

var
  frmMain: TfrmMain;

implementation

uses
  View.Splash,
  View.ApiInfo, View.ApiLista, View.ApiRotas, View.ApiEndPoints,
  Service.ApiInfo, Service.ApiRotas, Service.ApiEndPoints,
  Service.ApiHtml, Util.Config;

{$R *.lfm}

{ TfrmMain }

procedure TfrmMain.spbConfigurarAPIClick(Sender: TObject);
// gerenciar API
var
  frm: TfrmApiInfo;
begin
  frm := TfrmApiInfo.Create(nil);
  frm.IDSelecionado := FIdApi;
  frm.ShowModal;
  FIdApi  := frm.Retorno_IDApi;
  FIdRota := 0;
  FIdEndPoint := 0;
  FreeAndNil(frm);

  Api_Ler(FIdApi);
 end;

procedure TfrmMain.spbEndPointEditarClick(Sender: TObject);
// editar endpoint
var
  frm: TfrmApiEndPoints;
begin
  if FIdApi < 1 then begin
     ShowMessage('Selecione a API para gerenciar EndPoint!');
     Exit;
  end;
  if FIdRota < 1 then begin
     ShowMessage('Selecione uma Rota para gerenciar EndPoint!');
     Exit;
  end;
  if FIdEndPoint < 1 then begin
     ShowMessage('Selecione um EndPoint para gerenciar!');
     Exit;
  end;

  frm := TfrmApiEndPoints.Create(nil);
  frm.IdApi  := FIdApi;
  frm.IdRota := FIdRota;
  frm.IDSelecionado := FIdEndPoint;
  frm.ShowModal;
  FIdEndPoint := frm.Retorno_IdEndPoint;
  FreeAndNil(frm);
  CarregaGridEndPoints('');
  EndPoint_Ler(FIdEndPoint);
end;

procedure TfrmMain.spbEndPointNovoClick(Sender: TObject);
// novo endpoint
var
  frm: TfrmApiEndPoints;
begin
  if FIdApi < 1 then begin
     ShowMessage('Selecione a API para gerenciar EndPoint!');
     Exit;
  end;
  if FIdRota < 1 then begin
     ShowMessage('Selecione uma Rota para gerenciar EndPoint!');
     Exit;
  end;

  frm := TfrmApiEndPoints.Create(nil);
  frm.IdApi  := FIdApi;
  frm.IdRota := FIdRota;
  frm.IDSelecionado := FIdEndPoint;
  frm.ShowModal;
  FIdEndPoint := frm.Retorno_IdEndPoint;
  FreeAndNil(frm);
  CarregaGridEndPoints('');
  EndPoint_Ler(FIdEndPoint);
end;

procedure TfrmMain.spbGerarDocumentoClick(Sender: TObject);
begin
  if FIdApi < 1 then begin
     ShowMessage('Nenhuma API foi selecionada');
     Exit;
  end;

  Api_GerarDocumento( FIdApi );
end;

procedure TfrmMain.spbRotaEditarClick(Sender: TObject);
// editar a rota atual
var
  frm: TfrmApiRotas;
begin
  if FIdApi < 1 then begin
     ShowMessage('Selecione a API para gerenciar Rotas!');
     Exit;
  end;
  if FIdRota < 1 then begin
     ShowMessage('Selecione uma Rota para editar!');
     Exit;
  end;

  frm := TfrmApiRotas.Create(nil);
  frm.IdApi := FIdApi;
  frm.IDSelecionado := FIdRota;
  frm.ShowModal;
  FIdRota := frm.Retorno_IdRota;
  FreeAndNil(frm);
  Rota_Ler(FIdRota);
end;

procedure TfrmMain.spbRotaNovaClick(Sender: TObject);
// nova Rota
var
  frm: TfrmApiRotas;
begin
  if FIdApi < 1 then begin
     ShowMessage('Selecione a API para gerenciar Rotas!');
     Exit;
  end;

  frm := TfrmApiRotas.Create(nil);
  frm.IdApi := FIdApi;
  frm.IDSelecionado := FIdRota;
  frm.ShowModal;
  FIdRota := frm.Retorno_IdRota;
  FreeAndNil(frm);

  CarregaGridRotas('');
  Rota_Ler(FIdRota);
end;

procedure TfrmMain.Api_LimparTudo;
begin
  dgRotas.ClearRows;
  dgEndpoints.ClearRows;
  FIdRota := 0;
  FIdEndPoint := 0;

  //header
  lblApiNome.Caption := 'API - NOME';
  lblApiTitulo1.Caption := 'TITULO 1';
  lblApiTitulo2.Caption := 'TITULO 2';
  lblApiTitulo3.Caption := 'TITULO 3';

  Rota_Limpar;
  EndPoint_Limpar;

  //rodapé
  lblApiRodapeTitulo1.Caption := 'TITULO 1';
  lblApiRodapeTitulo2.Caption := 'TITULO 2';
end;

procedure TfrmMain.Api_Ler(AIdApi: Integer);
// ler dados da api indicada
var
  api: TServiceAPIInfo;
begin
  Api_LimparTudo;

  api := TServiceAPIInfo.Create;

  if api.Ler(AIdApi) then begin
    FIdApi      := api.IdApi;
    FIdRota     := 0;
    FIdEndPoint := 0;

    // header
    lblApiNome.Caption := 'API -  [ ' + api.Nome.ToUpper + ' ]';
    lblApiTitulo1.Caption := api.Header_Texto1;
    lblApiTitulo2.Caption := api.Header_Texto2;
    lblApiTitulo3.Caption := api.Header_Texto3;

    // rodapé
    lblApiRodapeTitulo1.Caption := api.Footer_Texto1;
    lblApiRodapeTitulo2.Caption := api.Footer_Texto2;

    // carrega as rotas da api
    CarregaGridRotas('');
    CarregaGridEndPoints('');
  end else if AIdApi > 0 then
    ShowMessage(api.GetErroMsg);

  FreeAndNil(api);
end;

procedure TfrmMain.Api_GerarDocumento(AIdApi: Integer);
// gera a documentação da api
var
  doc: TServiceApiDocumento;
begin
  //if MessageDlg('Documentação','Deseja gerar a documentação desta API ?', mtConfirmation, mbYesNo, 0) = mrNo then Exit;
  if QuestionDlg('Atenção','Deseja gerar a documentação desta API ?', mtConfirmation, [mrYes, 'Sim', mrNo, 'Não', 'IsDefault'], '') = mrNo then
     exit;

  doc := TServiceApiDocumento.Create;

  if doc.GeraDocumento( FIdApi ) then begin
    if QuestionDlg('Documento','Documento gerado com sucesso!' + sLineBreak + sLineBreak + 'Deseja exibir o documento ?', mtConfirmation, [mrYes, 'Sim', mrNo, 'Não', 'IsDefault'], '') = mrYes then
      OpenURL(doc.GetDocumentoPath); // LCLIntf
  end else
    ShowMessage(doc.GetErroMsg);

  FreeAndNil(doc);
end;

procedure TfrmMain.Rota_Limpar;
begin
  lblApiRota.Caption := 'ROTA';
end;

procedure TfrmMain.Rota_Ler(AIdRota: Integer);
// ler dados da rota
var
  r: TServiceApiRotas;
begin
  FIdRota := 0;
  FIdEndPoint := 0;

  Rota_Limpar;
  EndPoint_Limpar;

  r := TServiceApiRotas.Create(FIdApi);

  if r.Ler(AIdRota) then begin
    lblApiRota.Caption := 'ROTA  -  [ ' + r.Rota.ToUpper + ' ]';
    FIdRota := r.IdRota;
  end;

  FreeAndNil(r);
  CarregaGridEndPoints('');
end;

procedure TfrmMain.EndPoint_Limpar;
begin
  lblApiEndPoint.Caption := 'ENDPOINT';
end;

procedure TfrmMain.EndPoint_Ler(AIdEndPoint: Integer);
// ler dados do endpoint
var
  ep: TServiceApiEndPoints;
begin
  FIdEndPoint := 0;
  EndPoint_Limpar;

  ep := TServiceApiEndPoints.Create(FIdRota);

  if ep.Ler(AIdEndPoint) then begin
    lblApiEndPoint.Caption := 'ENDPOINT  -  [ ' + ep.EndPoint + ' ]';
    FIdEndPoint := ep.IdEndPoint;
  end;

  FreeAndNil(ep);
end;

procedure TfrmMain.CarregaGridRotas(APesquisa: String);
// carrega a grid com as Rotas
begin
  dgRotas.ClearRows;

  with TServiceApiRotas.Create(FIdApi) do begin
    dgRotas.DataSource := DataSetLista(APesquisa);
    Free;
  end;
end;

procedure TfrmMain.CarregaGridEndPoints(APesquisa: String);
// carrega a grid com os EndPoints
begin
  dgEndpoints.ClearRows;

  with TServiceApiEndPoints.Create(FIdRota) do begin
    dgEndpoints.Datasource := DataSetLista(APesquisa);
    Free;
  end;
end;

procedure TfrmMain.spbAbrirApiClick(Sender: TObject);
// carregar dados de uma api
var
  frm: TfrmApiLista;
begin
  frm := TfrmApiLista.Create(nil);
  frm.ShowModal;

  if frm.IDSelecionado > 0 then
    Api_Ler(frm.IDSelecionado);

  FreeAndNil(frm);
end;

procedure TfrmMain.FormShow(Sender: TObject);
begin
  // $00E9CF1E = Azul Claro
  // $001EE9BB = Verde Claro
  dgRotas.SelectedColor := Configuracao.CorSelecaoGrid;
  dgEndpoints.SelectedColor := Configuracao.CorSelecaoGrid;

  FIdApi := 0;
  FIdRota := 0;
  FIdEndPoint := 0;
  Api_LimparTudo;

  CarregaGridRotas('');
  CarregaGridEndPoints('');
end;

procedure TfrmMain.dgRotasCellClick(Column: TColumn);
// clicou em um idem da lista/grid
begin
  if dgRotas.DataSource.DataSet.RecordCount > 0 then
    Rota_Ler( dgRotas.Columns.Items[0].Field.AsInteger );
end;

procedure TfrmMain.OnDrawColumnTitle(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
// desenha a linha de títulos da células
begin
  if (Sender as TDBGrid).Name = 'dgRotas' then
    Configuracao.OnDBGridDrawColumnTitle(Sender, Rect, DataCol, Column, State, True);

  if (Sender as TDBGrid).Name = 'dgEndpoints' then
    Configuracao.OnDBGridDrawColumnTitle(Sender, Rect, DataCol, Column, State, True);
end;

procedure TfrmMain.OnDrawColumnCell(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
// desenha a linha de dados
begin
  if (Sender as TDBGrid).Name = 'dgRotas' then
    Configuracao.OnDBGridDrawColumnCell(Sender, Rect, DataCol, Column, State, True, TRowColor.rcDefault);

  if (Sender as TDBGrid).Name = 'dgEndpoints' then
    Configuracao.OnDBGridDrawColumnCell(Sender, Rect, DataCol, Column, State, True, TRowColor.rcDefault);
end;

procedure TfrmMain.dgEndpointsCellClick(Column: TColumn);
// clicou em um idem da lista/grid
begin
//  dgEndpoints.DataSource.DataSet.FieldByName('iditem').AsInteger;
  if dgEndpoints.DataSource.DataSet.RecordCount > 0 then
    EndPoint_Ler( dgEndpoints.Columns.Items[0].Field.AsInteger );
end;

procedure TfrmMain.dgEndpointsPrepareCanvas(sender: TObject; DataCol: Integer; Column: TColumn; AState: TGridDrawState);
// altera a cor da fonte quando selecionado uma linha na grid
begin
  dgEndpoints.Canvas.Font.Color := clBlack;
  dgEndpoints.SelectedColor  := Configuracao.CorSelecaoGrid;
  dgEndpoints.AlternateColor := COnfiguracao.CorAlternadaGrid;
end;

procedure TfrmMain.dgRotasPrepareCanvas(sender: TObject; DataCol: Integer; Column: TColumn; AState: TGridDrawState);
// altera a cor da fonte quando selecionado uma linha na grid
begin
  dgRotas.Canvas.Font.Color := clBlack;
  dgRotas.SelectedColor  := Configuracao.CorSelecaoGrid;
  dgRotas.AlternateColor := COnfiguracao.CorAlternadaGrid;
end;

procedure TfrmMain.edtEndPointPesquisaChange(Sender: TObject);
begin
  CarregaGridEndPoints(edtEndPointPesquisa.Text);
end;

procedure TfrmMain.edtRotaPesquisaChange(Sender: TObject);
begin
  CarregaGridRotas(edtRotaPesquisa.Text);
end;

procedure TfrmMain.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if dgRotas.DataSource<>nil then dgRotas.DataSource.DataSet.Close;
  if dgEndpoints.DataSource<>nil then dgEndpoints.DataSource.DataSet.Close;
end;

procedure TfrmMain.FormCreate(Sender: TObject);
// tela de apresentação (splash)
var
  f: TfrmSplash;
begin
  f := TfrmSplash.Create(nil);
  f.ShowModal;
  f.Destroy;

  Show;
end;

end.

