unit Service.ApiInfo;

// Cadastro de API

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, ZDataset, DB;

type

  { TServiceAPIInfo }

  TServiceAPIInfo = class
    private
      FDescricao: String;
      FErroMsg: String;
      FFooter_Texto1: String;
      FFooter_Texto2: String;
      FHeader_Texto1: String;
      FHeader_Texto2: String;
      FHeader_Texto3: String;
      FHost: String;
      FIdApi: Integer;
      FNome: String;
      FPrefixo: String;
      FUrl_Logo: String;
      FVisao_Geral: String;
    public
      constructor Create;
      function Salvar(AIdApi: Integer): Boolean;
      function Ler(AIdApi: Integer): Boolean;
      function Excluir(AIdApi: Integer): Boolean;
      function QueryLista(APesquisa: String): TZQuery;
      function DataSetLista(APesquisa: String): TDataSource;
      property IdApi: Integer read FIdApi write FIdApi;
      property Nome: String read FNome write FNome;
      property Descricao: String read FDescricao write FDescricao;
      property Header_Texto1: String read FHeader_Texto1 write FHeader_Texto1;
      property Header_Texto2: String read FHeader_Texto2 write FHeader_Texto2;
      property Header_Texto3: String read FHeader_Texto3 write FHeader_Texto3;
      property Url_Logo: String read FUrl_Logo write FUrl_Logo;
      property Visao_Geral: String read FVisao_Geral write FVisao_Geral;
      property Prefixo: String read FPrefixo write FPrefixo;
      property Footer_Texto1: String read FFooter_Texto1 write FFooter_Texto1;
      property Footer_Texto2: String read FFooter_Texto2 write FFooter_Texto2;
      property Host: String read FHost write FHost;
      property GetErroMsg: String read FErroMsg;
  end;

implementation

uses
  dm.bancodados;

{ TServiceAPIInfo }

constructor TServiceAPIInfo.Create;
begin
  //
end;

function TServiceAPIInfo.Salvar(AIdApi: Integer): Boolean;
// salva os dados
var
  q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;

  // remove a última barra /
  while RightStr(Host, 1) = '/' do
    Host := LeftStr(Host, Length(Host)-1);

  q        := ServidorDB.NewQuery();

  if AIdApi < 1 then begin
    q.SQL.Add('insert into api_info ');
    q.SQL.Add('(nome, descricao, header_texto1, header_texto2, header_texto3, ');
    q.SQL.Add('url_logo, visao_geral, prefixo, footer_texto1, footer_texto2, host) ');
    q.SQL.Add('values(:nome, :descricao, :header_texto1, :header_texto2, :header_texto3, ');
    q.SQL.Add(':url_logo, :visao_geral, :prefixo, :footer_texto1, :footer_texto2, :host) ');
  end else begin
    q.SQL.Add('update api_info set ');
    q.SQL.Add('nome = :nome, descricao = :descricao, header_texto1 = :header_texto1, header_texto2 = :header_texto2, ');
    q.SQL.Add('header_texto3 = :header_texto3, url_logo = :url_logo, visao_geral = :visao_geral, prefixo = :prefixo, ');
    q.SQL.Add('footer_texto1 = :footer_texto1, footer_texto2 = :footer_texto2, host = :host ');
    q.SQL.Add('where idapi = ' + IntToStr(AIdApi));
  end;

  q.ParamByName('nome').AsString          := Nome;
  q.ParamByName('descricao').AsString     := Descricao;
  q.ParamByName('header_texto1').AsString := Header_Texto1;
  q.ParamByName('header_texto2').AsString := Header_Texto2;
  q.ParamByName('header_texto3').AsString := Header_Texto3;
  q.ParamByName('url_logo').AsString      := Url_Logo;
  q.ParamByName('visao_geral').AsString   := Visao_Geral;
  q.ParamByName('prefixo').AsString       := Prefixo;
  q.ParamByName('footer_texto1').AsString := Footer_Texto1;
  q.ParamByName('footer_texto2').AsString := Footer_Texto2;
  q.ParamByName('host').AsString          := Host;

  try
     q.ExecSQL;
     if AIdApi < 1 then IdApi := ServidorDB.LastInsertedID else IdApi := AIdApi;
     Result := True;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceAPIInfo.Ler(AIdApi: Integer): Boolean;
// ler dados
var
  q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;
  q        := ServidorDB.NewQuery();

  q.SQL.Add('select ');
  q.SQL.Add('nome, descricao, header_texto1, header_texto2, header_texto3, url_logo, visao_geral, ');
  q.SQL.Add('prefixo, footer_texto1, footer_texto2, host ');
  q.SQL.Add('from api_info ');
  q.SQL.Add('where idapi = ' + IntToStr(AIdApi));

  try
    q.Open;

    if q.RecordCount = 1 then begin
      IdApi         := AIdApi;
      Nome          := q.FieldByName('nome').AsString;
      Descricao     := q.FieldByName('descricao').AsString;
      Header_Texto1 := q.FieldByName('header_texto1').AsString;
      Header_Texto2 := q.FieldByName('header_texto2').AsString;
      Header_Texto3 := q.FieldByName('header_texto3').AsString;
      Url_Logo      := q.FieldByName('url_logo').AsString;
      Visao_Geral   := q.FieldByName('visao_geral').AsString;
      Prefixo       := q.FieldByName('prefixo').AsString;
      Footer_Texto1 := q.FieldByName('footer_texto1').AsString;
      Footer_Texto2 := q.FieldByName('footer_texto2').AsString;
      Host          := q.FieldByName('host').AsString;
      Result        := True;
    end else
       FErroMsg := 'API não encontrada!';

    q.Close;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceAPIInfo.Excluir(AIdApi: Integer): Boolean;
// deleta o registro
var
 q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;
  q        := ServidorDB.NewQuery();
  q.SQL.Add('delete from api_info where idapi = ' + IntToStr(AIdApi));

  try
    q.ExecSQL;
    Result := True;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceAPIInfo.QueryLista(APesquisa: String): TZQuery;
// Retorna uma lista de registros
begin
  FErroMsg := '';
  Result   := ServidorDB.NewQuery();

  Result.SQL.Add('select ');
  Result.SQL.Add('idapi, nome, descricao, header_texto1, header_texto2, header_texto3, ');
  Result.SQL.Add('url_logo, visao_geral, prefixo, footer_texto1, footer_texto2, host ');
  Result.SQL.Add('from api_info ');

  if Trim(APesquisa) <> '' then
    Result.SQL.Add('where nome like :pesquisa ');

  Result.SQL.Add('order by nome asc ');

  if Trim(APesquisa) <> '' then
    Result.ParamByName('pesquisa').AsString := '%' + APesquisa + '%';

  try
    Result.Open;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;
end;

function TServiceAPIInfo.DataSetLista(APesquisa: String): TDataSource;
// retorna um dataset para uso em dbgrid
var
 q : TZQuery;
begin
  FErroMsg := '';
  Result   := TDataSource.Create(nil);
  q        := ServidorDB.NewQuery();

  q.SQL.Add('select ');
  q.SQL.Add('idapi, nome, descricao, prefixo ');
  q.SQL.Add('from api_info ');

  if Trim(APesquisa) <> '' then
    q.SQL.Add('where nome like :pesquisa ');

  q.SQL.Add('order by nome asc ');

  if Trim(APesquisa) <> '' then
    q.ParamByName('pesquisa').AsString := '%' + APesquisa + '%';

  try
    q.Open;
    Result.DataSet := q;
    // fechar lá no destino/cliente
    // q.Close;
  except
    on ex: Exception do
      FErroMsg := ex.Message;
  end;
end;

end.

