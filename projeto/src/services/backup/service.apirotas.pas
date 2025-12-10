unit Service.ApiRotas;

// Rotas
// Ex: /produtos

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, ZDataset, DB;

type

  { TServiceApiRotas }

  TServiceApiRotas = class
    private
      FDescricao: String;
      FErroMsg: String;
      FHost, FPrefixo: String;
      FIdApi: Integer;
      FIdRota: Integer;
      FPrioridade: Integer;
      FRota: String;
    public
      constructor Create(AIdApi: Integer);
      function Salvar(AIdRota: Integer): Boolean;
      function Ler(AIdRota: Integer): Boolean;
      function Excluir(AIdRota: Integer): Boolean;
      function QueryLista(APesquisa: String): TZQuery;
      function DataSetLista(APesquisa: String): TDataSource;
      property IdRota: Integer read FIdRota write FIdRota;
      property IdApi: Integer read FIdApi write FIdApi;
      property Rota: String read FRota write FRota;
      property Descricao: String read FDescricao write FDescricao;
      property Prioridade: Integer read FPrioridade write FPrioridade;
      property APIHost: String read FHost;
      property APIPrefixo: String read FPrefixo;
      property GetErroMsg: String read FErroMsg;
  end;

implementation

uses
  dm.bancodados;

{ TServiceApiRotas }

constructor TServiceApiRotas.Create(AIdApi: Integer);
begin
  FIdApi := AIdApi; // id da api selecionada a qual esta rota está vinculada
end;

function TServiceApiRotas.Salvar(AIdRota: Integer): Boolean;
// salva a rota
var
  q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;

  if IdApi < 1 then begin
    FErroMsg := 'ID da API é inválido!';
    Exit;
  end;

  q := ServidorDB.NewQuery();

  if AIdRota < 1 then begin
    q.SQL.Add('insert into api_rotas ');
    q.SQL.Add('(idapi, rota, descricao, prioridade) ');
    q.SQL.Add('values(:idapi, :rota, :descricao, :prioridade) ');
  end else begin
    q.SQL.Add('update api_rotas set ');
    q.SQL.Add('idapi = :idapi, rota = :rota, descricao = :descricao, prioridade = :prioridade ');
    q.SQL.Add('where idrota = ' + IntToStr(AIdRota));
  end;

  q.ParamByName('idapi').AsInteger      := IdApi;
  q.ParamByName('rota').AsString        := Rota;
  q.ParamByName('descricao').AsString   := Descricao;
  q.ParamByName('prioridade').AsInteger := Prioridade;

  try
     q.ExecSQL;
     if AIdRota < 1 then IdRota := ServidorDB.LastInsertedID else IdRota := AIdRota;
     Result := True;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceApiRotas.Ler(AIdRota: Integer): Boolean;
// ler dados da rota
var
  q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;
  q        := ServidorDB.NewQuery();

  q.SQL.Add('select ');
  q.SQL.Add('r.idapi, r.rota, r.descricao, r.prioridade, a.host, a.prefixo ');
  q.SQL.Add('from api_rotas r ');
  q.SQL.Add('join api_info a on a.idapi = r.idapi ');
  q.SQL.Add('where r.idrota = ' + IntToStr(AIdRota));

  try
    q.Open;

    if q.RecordCount = 1 then begin
      IdRota     := AIdRota;
      IdApi      := q.FieldByName('idapi').AsInteger;
      Rota       := q.FieldByName('rota').AsString;
      Descricao  := q.FieldByName('descricao').AsString;
      Prioridade := q.FieldByName('prioridade').AsInteger;
      FHost      := q.FieldByName('host').AsString;
      FPrefixo   := q.FieldByName('prefixo').AsString;
      Result     := True;
    end else
       FErroMsg := 'Rota não encontrada!';

    q.Close;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceApiRotas.Excluir(AIdRota: Integer): Boolean;
var
 q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;
  q        := ServidorDB.NewQuery();
  q.SQL.Add('delete from api_rotas where idrota = ' + IntToStr(AIdRota));

  try
    q.ExecSQL;
    Result := True;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceApiRotas.QueryLista(APesquisa: String): TZQuery;
// Retorna uma lista de rotas da api indicada, se houver endpoints vinculados
begin
  FErroMsg := '';
  Result   := ServidorDB.NewQuery();

  Result.SQL.Add('select ');
  Result.SQL.Add('r.idrota, r.idapi, r.rota, r.descricao, r.prioridade, a.host, a.prefixo ');
  Result.SQL.Add('from api_rotas r ');
  Result.SQL.Add('join api_info a on a.idapi = r.idapi ');
  Result.SQL.Add('where r.idapi = ' + IntToStr(FIdApi) + ' ');

  if Trim(APesquisa) <> '' then
    Result.SQL.Add('and r.rota like :pesquisa ');

  Result.SQL.Add('order by r.prioridade, r.rota asc ');

  if Trim(APesquisa) <> '' then
    Result.ParamByName('pesquisa').AsString := '%' + APesquisa + '%';

  try
    Result.Open;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;
end;

function TServiceApiRotas.DataSetLista(APesquisa: String): TDataSource;
// retorna um dataset para uso em dbgrid, com as rotas da api indicada
var
 q : TZQuery;
begin
  FErroMsg := '';
  Result   := TDataSource.Create(nil);
  q        := ServidorDB.NewQuery();

  q.SQL.Add('select ');
  q.SQL.Add('r.idrota, a.nome, r.rota, r.descricao, r.prioridade, ');
  q.SQL.Add('(select count(*) from api_rotas_itens i where i.idrota = r.idrota) as qde ');
  q.SQL.Add('from api_rotas r ');
  q.SQL.Add('inner join api_info a on a.idapi = r.idapi ');
  q.SQL.Add('where r.idapi = ' + IntToStr(FIdApi) + ' '); //where concat(nome,descricao) like '%api%'

  if Trim(APesquisa) <> '' then
    q.SQL.Add('and r.rota like :pesquisa ');

  q.SQL.Add('order by r.prioridade, r.rota asc ');

  if Trim(APesquisa) <> '' then
    q.ParamByName('pesquisa').AsString := '%' + APesquisa + '%';

  try
    q.Open;
    Result.DataSet := q;
    // fechar lá no destino/cliente
    // q.Close;
  except on ex: Exception do
    FErroMsg := ex.Message;
  end;
end;

end.

