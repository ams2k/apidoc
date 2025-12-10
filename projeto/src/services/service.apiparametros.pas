unit Service.ApiParametros;

// controle de cadastro de parâmetros do endpoint

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, ZDataset, DB;

type

  { TServiceApiParametros }

  TServiceApiParametros = class

  private
    FDescricao: String;
    FErroMsg: String;
    FIdEndPoint: Integer;
    FIdParam: Integer;
    FNome: String;
    FPrioridade: Integer;
    FTipo: String;
    public
      constructor Create(AIdEndPoint: Integer);
      function Salvar(AIdParam: Integer): Boolean;
      function Ler(AIdParam: Integer): Boolean;
      function Excluir(AIdParam: Integer): Boolean;
      function QueryLista(APesquisa: String): TZQuery;
      function DataSetLista(APesquisa: String): TDataSource;
      function GetParametros(): String;
      property IdParam: Integer read FIdParam write FIdParam;
      property IdEndPoint: Integer read FIdEndPoint write FIdEndPoint;
      property Nome: String read FNome write FNome;
      property Tipo: String read FTipo write FTipo;
      property Descricao: String read FDescricao write FDescricao;
      property Prioridade: Integer read FPrioridade write FPrioridade;
      property GetErroMsg: String read FErroMsg;
  end;

implementation

uses
  dm.bancodados;

{ TServiceApiParametros }

constructor TServiceApiParametros.Create(AIdEndPoint: Integer);
begin
  FIdEndPoint := AIdEndPoint;
end;

function TServiceApiParametros.Salvar(AIdParam: Integer): Boolean;
// salva parâmetro do endpoint
var
  q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;

  if FIdEndPoint < 1 then begin
    FErroMsg := 'ID do EndPoint é inválido!';
    Exit;
  end;

  q := ServidorDB.NewQuery();

  if AIdParam < 1 then begin
    q.SQL.Add('insert into api_parametros ');
    q.SQL.Add('(idendpoint, nome, tipo, descricao, prioridade) ');
    q.SQL.Add('values(:idendpoint, :nome, :tipo, :descricao, :prioridade) ');
  end else begin
    q.SQL.Add('update api_parametros set ');
    q.SQL.Add('idendpoint = :idendpoint, nome = :nome, tipo = :tipo, ');
    q.SQL.Add('descricao = :descricao, prioridade = :prioridade ');
    q.SQL.Add('where idparam = ' + IntToStr(AIdParam));
  end;

  q.ParamByName('idendpoint').AsInteger     := FIdEndPoint;
  q.ParamByName('nome').AsString        := Nome;
  q.ParamByName('tipo').AsString        := Tipo;
  q.ParamByName('descricao').AsString   := Descricao;
  q.ParamByName('prioridade').AsInteger := Prioridade;

  try
     q.ExecSQL;
     if AIdParam < 1 then IdParam := ServidorDB.LastInsertedID else IdParam := AIdParam;
     Result := True;
  except on E: Exception do
     FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceApiParametros.Ler(AIdParam: Integer): Boolean;
// ler dados do parâmetro do endpoint
var
  q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;
  q        := ServidorDB.NewQuery();

  q.SQL.Add('select ');
  q.SQL.Add('idparam, idendpoint, nome, tipo, descricao, prioridade ');
  q.SQL.Add('from api_parametros ');
  q.SQL.Add('where idparam = ' + IntToStr(AIdParam));

  try
     q.Open;

     if q.RecordCount = 1 then begin
       IdParam    := AIdParam;
       IdEndPoint := q.FieldByName('idendpoint').AsInteger;
       Nome       := q.FieldByName('nome').AsString;
       tipo       := q.FieldByName('tipo').AsString;    //string, integer, boolear, float
       Descricao  := q.FieldByName('descricao').AsString;
       Prioridade := q.FieldByName('prioridade').AsInteger;
       Result     := True;
     end else
       FErroMsg := 'Parâmetro não encontrado!';

     q.Close;
  except on E: Exception do
     FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceApiParametros.Excluir(AIdParam: Integer): Boolean;
// exclui o parâmrtro do endpoint
var
 q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;
  q        := ServidorDB.NewQuery();
  q.SQL.Add('delete from api_parametros where idparam = ' + IntToStr(AIdParam));

  try
    q.ExecSQL;
    Result := True;
  except on E: Exception do
    FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceApiParametros.QueryLista(APesquisa: String): TZQuery;
// Retorna uma lista de respostas do endpoint
begin
  FErroMsg := '';
  Result   := ServidorDB.NewQuery();

  Result.SQL.Add('select ');
  Result.SQL.Add('idparam, idendpoint, nome, tipo, descricao, prioridade ');
  Result.SQL.Add('from api_parametros ');
  Result.SQL.Add('where idendpoint = ' + IntToStr(FIdEndPoint) + ' ');

  if Trim(APesquisa) <> '' then
    Result.SQL.Add('and nome like :pesquisa ');

  Result.SQL.Add('order by prioridade asc ');

  if Trim(APesquisa) <> '' then
    Result.ParamByName('pesquisa').AsString := '%' + APesquisa + '%';

  try
    Result.Open;
  except on E: Exception do
    FErroMsg := E.Message;
  end;
end;

function TServiceApiParametros.DataSetLista(APesquisa: String): TDataSource;
// retorna um dataset para uso em dbgrid, com as parâmetros do endpoint
var
 q : TZQuery;
begin
  FErroMsg := '';
  Result   := TDataSource.Create(nil);
  q        := ServidorDB.NewQuery();

  q.SQL.Add('select ');
  q.SQL.Add('idparam, idendpoint, nome, tipo, descricao, prioridade ');
  q.SQL.Add('from api_parametros ');
  q.SQL.Add('where idendpoint = ' + IntToStr(FIdEndPoint) + ' ');

  if Trim(APesquisa) <> '' then
    q.SQL.Add('and nome like :pesquisa ');

  q.SQL.Add('order by prioridade asc ');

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

function TServiceApiParametros.GetParametros(): String;
//retorna uma lista de parametros
begin
  Result := '';

  with ServidorDB.NewQuery() do begin
    SQL.Add('select nome, tipo');
    SQL.Add('from api_parametros ');
    SQL.Add('where idendpoint = ' + IntToStr(FIdEndPoint) + ' ');
    SQL.Add('order by prioridade asc ');

    try
     Open;

     while not EOF do begin
       Result := Result + FieldByName('nome').AsString + '  [ ' + FieldByName('tipo').AsString + ' ] ' + sLineBreak;
       Next;
     end;

     Close;
    except
    end;
  end;
end;

end.

