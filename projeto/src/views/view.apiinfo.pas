unit View.ApiInfo;

// Cadastro  de dados da Api

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, EditExt, Forms, Controls, Graphics, Dialogs, ExtCtrls,
  Buttons, StdCtrls, DBGrids, DividerBevel;

type

  { TfrmApiInfo }

  TfrmApiInfo = class(TForm)
    DividerBevel1: TDividerBevel;
    DividerBevel2: TDividerBevel;
    edtApiUrlLogo: TEditExt;
    edtApiID: TEdit;
    edtApiDescricao: TEditExt;
    edtApiFooter1: TEditExt;
    edtApiFooter2: TEditExt;
    edtApiHeader1: TEditExt;
    edtApiHeader2: TEditExt;
    edtApiHeader3: TEditExt;
    edtApiNome: TEditExt;
    edtApiPrefixo: TEditExt;
    edtApiHost: TEditExt;
    edtApiVisaoGeral: TMemo;
    Label1: TLabel;
    Label10: TLabel;
    Label11: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    panApi: TPanel;
    panTitulo: TPanel;
    spbProcurar: TSpeedButton;
    spbNovo: TSpeedButton;
    spbExcluir: TSpeedButton;
    spbSalvar: TSpeedButton;
    procedure edtApiVisaoGeralClick(Sender: TObject);
    procedure edtApiVisaoGeralEnter(Sender: TObject);
    procedure edtApiVisaoGeralExit(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure spbProcurarClick(Sender: TObject);
    procedure spbExcluirClick(Sender: TObject);
    procedure spbNovoClick(Sender: TObject);
    procedure spbSalvarClick(Sender: TObject);
  private
    FIdSelecionado: Integer;
    FRetorno_Id: Integer;
    FRetorno_IdApi: Integer;
    FRetorno_Nome: String;
    FRetorno_NomeApi: String;
    procedure Api_Ler(AIdApi: Integer);
    procedure Api_Salvar(AIdApi: Integer);
    procedure Api_Excluir(AIdApi: Integer);
    procedure LimparCampos;
    procedure MemoExterno(var Sender: TObject);
  public
    property IDSelecionado: Integer read FIdSelecionado write FIDSelecionado default 0;
    property Retorno_IDApi: Integer read FRetorno_IdApi write FRetorno_IdApi default 0;
    property Retorno_NomeApi: String read FRetorno_NomeApi write FRetorno_NomeApi;
  end;

var
  frmApiInfo: TfrmApiInfo;

implementation

uses
  LCLType,
  View.ApiLista, View.Memo, Service.ApiInfo, Util.Config;

{$R *.lfm}

{ TfrmApiInfo }

procedure TfrmApiInfo.FormShow(Sender: TObject);
begin
  if IDSelecionado > 0 then
    Api_Ler(IDSelecionado);
end;

procedure TfrmApiInfo.spbProcurarClick(Sender: TObject);
var
  frm: TfrmApiLista;
begin
  frm := TfrmApiLista.Create(nil);
  frm.ShowModal;

  if frm.IDSelecionado > 0 then
    Api_Ler(frm.IDSelecionado);

  FreeAndNil(frm);
end;

procedure TfrmApiInfo.spbExcluirClick(Sender: TObject);
begin
  if QuestionDlg('Atenção','Deseja excluir esta API ?', mtConfirmation, [mrYes, 'Sim', mrNo, 'Não', 'IsDefault'], '') = mrNo then
    exit;

  Api_Excluir( StrToIntDef(edtApiID.Text, 0) );
end;

procedure TfrmApiInfo.spbNovoClick(Sender: TObject);
begin
  LimparCampos;
  edtApiNome.SetFocus;
end;

procedure TfrmApiInfo.spbSalvarClick(Sender: TObject);
begin
  if Trim(edtApiNome.Text).IsEmpty then begin
     ShowMessage('Informe o nome da API!');
     Exit;
  end;

  if Trim(edtApiHeader1.Text).IsEmpty then begin
    ShowMessage('Informe o Header 1 da API!');
    Exit;
  end;

  if Trim(edtApiVisaoGeral.Text).IsEmpty then begin
    ShowMessage('Informe o campo Visão Geral da API!');
    Exit;
  end;

  if Trim(edtApiFooter1.Text).IsEmpty then begin
    ShowMessage('Informe o Footer 1 da API');
    Exit;
  end;

  if StrToIntDef(edtApiID.Text, 0) >0 then
    if QuestionDlg('Alteração','Confirma as alterações nesta API ?', mtConfirmation, [mrYes, 'Sim', mrNo, 'Não', 'IsDefault'], '') = mrNo then
       exit;

  //Tudo ok, vamos salvar os dados
  Api_Salvar( StrToIntDef(edtApiID.Text, 0) );
end;

procedure TfrmApiInfo.Api_Ler(AIdApi: Integer);
// ler dados de uma api
var
  api: TServiceAPIInfo;
begin
  LimparCampos;

  api := TServiceAPIInfo.Create;

  if api.Ler(AIdApi) then begin
    Retorno_IDApi         := api.IdApi;
    Retorno_NomeApi       := api.Nome;
    edtApiID.Text         := IntToStr(AIdApi);
    edtApiNome.Text       := api.Nome;
    edtApiPrefixo.Text    := api.Prefixo;
    edtApiDescricao.Text  := api.Descricao;
    edtApiHeader1.Text    := api.Header_Texto1;
    edtApiHeader2.Text    := api.Header_Texto2;
    edtApiHeader3.Text    := api.Header_Texto3;
    edtApiUrlLogo.Text    := api.Url_Logo;
    edtApiVisaoGeral.Text := api.Visao_Geral;
    edtApiFooter1.Text    := api.Footer_Texto1;
    edtApiFooter2.Text    := api.Footer_Texto2;
    edtApiHost.Text       := api.Host;
  end else
    ShowMessage(api.GetErroMsg);

  FreeAndNil(api);
end;

procedure TfrmApiInfo.Api_Salvar(AIdApi: Integer);
// salva dados da api
var
  api: TServiceAPIInfo;
begin
  api := TServiceAPIInfo.Create;

  api.Nome          := Trim(edtApiNome.Text);
  api.Prefixo       := Trim(edtApiPrefixo.Text);
  api.Descricao     := Trim(edtApiDescricao.Text);
  api.Header_Texto1 := Trim(edtApiHeader1.Text);
  api.Header_Texto2 := Trim(edtApiHeader2.Text);
  api.Header_Texto3 := Trim(edtApiHeader3.Text);
  api.Url_Logo      := Trim(edtApiUrlLogo.Text);
  api.Visao_Geral   := Trim(edtApiVisaoGeral.Text);
  api.Footer_Texto1 := Trim(edtApiFooter1.Text);
  api.Footer_Texto2 := Trim(edtApiFooter2.Text);
  api.Host          := Trim(edtApiHost.Text);

  if api.Salvar( StrToIntDef(edtApiID.Text, 0) ) then begin
    edtApiID.Text   := IntToStr(api.IdApi);
    Retorno_IDApi   := api.IdApi;
    Retorno_NomeApi := api.Nome;
    ShowMessage('API salva com sucesso!');
  end else
    ShowMessage(api.GetErroMsg);

  FreeAndNil(api);
end;

procedure TfrmApiInfo.Api_Excluir(AIdApi: Integer);
// exclui esta api
var
  api: TServiceAPIInfo;
begin
  api := TServiceAPIInfo.Create;

  if api.Excluir( StrToIntDef(edtApiID.Text, 0) ) then begin
    LimparCampos;
    Retorno_IDApi := -1;
    Retorno_NomeApi := 'API Deletada!';
    ShowMessage('API Excluída com sucesso!');
    spbNovoClick(spbNovo);
  end else
    ShowMessage(api.GetErroMsg);

  FreeAndNil(api);
end;

procedure TfrmApiInfo.LimparCampos;
// limpa os campos
begin
  IDSelecionado   := 0;
  Retorno_IDApi   := 0;
  Retorno_NomeApi := '';
  edtApiID.Text   := '0';
  edtApiNome.Clear;
  edtApiPrefixo.Clear;
  edtApiDescricao.Clear;
  edtApiHeader1.Clear;
  edtApiHeader2.Clear;
  edtApiHeader3.Clear;
  edtApiUrlLogo.Clear;
  edtApiVisaoGeral.Clear;
  edtApiFooter1.Clear;
  edtApiFooter2.Clear;
  edtApiHost.Clear;
end;

procedure TfrmApiInfo.MemoExterno(var Sender: TObject);
// tela de edição
var
  frm: TfrmMemo;
begin
  frm := TfrmMemo.Create(nil);
  frm.SetMemoField := TMemo(Sender);
  frm.ShowModal;
  FreeAndNil(frm);
end;

procedure TfrmApiInfo.edtApiVisaoGeralClick(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiInfo.edtApiVisaoGeralEnter(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmApiInfo.edtApiVisaoGeralExit(Sender: TObject);
begin
  Configuracao.TextBox(Sender, False);
end;

procedure TfrmApiInfo.FormCreate(Sender: TObject);
begin
  FIdSelecionado := 0;
  FRetorno_Id    :=  0;
  FRetorno_Nome  := '';
end;

end.

