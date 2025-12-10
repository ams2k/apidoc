unit Service.ApiEndPoints;

// Endpoints da rota
// Ex: /produtos/listagem

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, ZDataset, DB;

type

  { TServiceApiEndPoints }

  TServiceApiEndPoints = class
    private
      FBody: String;
      FData_Criacao: TDate;
      FData_Modificacao: TDate;
      FDescricao: String;
      FDescricaoLonga: String;
      FEndPoint: String;
      FErroMsg: String;
      FExemplo: String;
      FHeader_Authorization: String;
      FHeader_Key1: String;
      FHeader_Key2: String;
      FHeader_Val1: String;
      FHeader_Val2: String;
      FIdEndPoint: Integer;
      FIdRota: Integer;
      FIsProducao: Boolean;
      FMetodo: String;
      FMotivo_Alteracao: String;
      FOcultarCampos: Boolean;
      FPrioridade: Integer;
    public
      constructor Create(AIdRota: Integer);
      function Salvar(AIdEndPoint: Integer): Boolean;
      function Ler(AIdEndPoint: Integer): Boolean;
      function Excluir(AIdEndPoint: Integer): Boolean;
      function QueryLista(APesquisa: String): TZQuery;
      function DataSetLista(APesquisa: String): TDataSource;
      property IdEndPoint: Integer read FIdEndPoint write FIdEndPoint;
      property IdRota: Integer read FIdRota write FIdRota;
      property Metodo: String read FMetodo write FMetodo;
      property EndPoint: String read FEndPoint write FEndPoint;
      property Descricao: String read FDescricao write FDescricao;
      property DescricaoLonga: String read FDescricaoLonga write FDescricaoLonga;
      property Prioridade: Integer read FPrioridade write FPrioridade;
      property Header_Authorization: String read FHeader_Authorization write FHeader_Authorization;
      property Header_Key1: String read FHeader_Key1 write FHeader_Key1;
      property Header_Val1: String read FHeader_Val1 write FHeader_Val1;
      property Header_Key2: String read FHeader_Key2 write FHeader_Key2;
      property Header_Val2: String read FHeader_Val2 write FHeader_Val2;
      property Body: String read FBody write FBody;
      property Data_Criacao: TDate read FData_Criacao write FData_Criacao;
      property Data_Modificacao: TDate read FData_Modificacao write FData_Modificacao;
      property Motivo_Alteracao: String read FMotivo_Alteracao write FMotivo_Alteracao;
      property OcultarCampos: Boolean read FOcultarCampos write FOcultarCampos;
      property Exemplo: String read FExemplo write FExemplo;
      property GetErroMsg: String read FErroMsg;
      property IsProducao: Boolean read FIsProducao write FIsProducao;
  end;

implementation

uses
  dm.bancodados;

{ TServiceApiEndPoints }

constructor TServiceApiEndPoints.Create(AIdRota: Integer);
begin
  FIdRota := AIdRota; //id da rota a qual este item está vinculado
end;

function TServiceApiEndPoints.Salvar(AIdEndPoint: Integer): Boolean;
// salva o item da rota
var
  q: TZQuery;
  lOcultar: Integer;
begin
  FErroMsg := '';
  Result   := False;
  if OcultarCampos then lOcultar := 1 else lOcultar := 0;

  if FIdRota < 1 then begin
    FErroMsg := 'ID da rota é inválido!';
    Exit;
  end;

  q := ServidorDB.NewQuery();

  if AIdEndPoint < 1 then begin
    q.SQL.Add('insert into api_endpoints ');
    q.SQL.Add('(idrota, metodo, endpoint, descricao, descricao_longa, prioridade, header_authorization, ');
    q.SQL.Add('header_key1, header_val1, header_key2, header_val2, body, dt_criado, ocultar_campos, exemplo) ');
    q.SQL.Add('values(:idrota, :metodo, :endpoint, :descricao, :descricao_longa, :prioridade, :header_authorization, ');
    q.SQL.Add(':header_key1, :header_val1, :header_key2, :header_val2, :body, datetime(), :ocultar_campos, :exemplo ) ');
  end else begin
    q.SQL.Add('update api_api_endpoints set ');
    q.SQL.Add('idrota = :idrota, metodo = :metodo, endpoint = :endpoint, descricao = :descricao, ');
    q.SQL.Add('descricao_longa = :descricao_longa, prioridade = :prioridade, header_authorization = :header_authorization, ');
    q.SQL.Add('header_key1 = :header_key1, header_val1 = :header_val1, header_key2 = :header_key2, ');
    q.SQL.Add('header_val2 = :header_val2, body = :body, ocultar_campos = :ocultar_campos, exemplo = :exemplo ');

    if IsProducao then
      q.SQL.Add(', dt_modificado = :dt_modificado, motivo_alteracao = :motivo_alteracao ');

    q.SQL.Add('where idendpoint = ' + IntToStr(AIdEndPoint));
  end;

  q.ParamByName('idrota').AsInteger              := FIdRota;
  q.ParamByName('metodo').AsString               := Metodo;
  q.ParamByName('endpoint').AsString             := EndPoint;
  q.ParamByName('descricao').AsString            := Descricao;
  q.ParamByName('descricao_longa').AsString      := DescricaoLonga;
  q.ParamByName('prioridade').AsInteger          := Prioridade;
  q.ParamByName('header_authorization').AsString := Header_Authorization;
  q.ParamByName('header_key1').AsString          := Header_Key1;
  q.ParamByName('header_val1').AsString          := Header_Val1;
  q.ParamByName('header_key2').AsString          := Header_Key2;
  q.ParamByName('header_val2').AsString          := Header_Val2;
  q.ParamByName('body').AsString                 := Body;
  q.ParamByName('ocultar_campos').AsInteger      := lOcultar;
  q.ParamByName('exemplo').AsString              := Exemplo;

  if (AIdEndPoint > 0) and IsProducao then begin
    // este endpont foi alterado. Só altera se for indicado como produção.
    q.ParamByName('dt_modificado').AsDateTime  := Now;
    q.ParamByName('motivo_alteracao').AsString := Motivo_Alteracao;
  end;

  try
     q.ExecSQL;
     if AIdEndPoint < 1 then IdEndPoint := ServidorDB.LastInsertedID else IdEndPoint := AIdEndPoint;
     Result := True;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceApiEndPoints.Ler(AIdEndPoint: Integer): Boolean;
// ler dados do endpoint indicado
var
  q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;
  q        := ServidorDB.NewQuery();

  q.SQL.Add('select  ');
  q.SQL.Add('idrota, metodo, endpoint, descricao, descricao_longa, prioridade, header_authorization, ');
  q.SQL.Add('header_key1, header_val1, header_key2, header_val2, body, ocultar_campos, ');
  q.SQL.Add('dt_criado, dt_modificado, motivo_alteracao, exemplo ');
  q.SQL.Add('from api_rotas_itens ');
  q.SQL.Add('where idendpoint = ' + IntToStr(AIdEndPoint));

  try
     q.Open;

     if q.RecordCount = 1 then begin
       IdEndPoint           := AIdEndPoint;
       IdRota               := q.FieldByName('idrota').AsInteger;
       Metodo               := q.FieldByName('metodo').AsString;
       EndPoint             := q.FieldByName('endpoint').AsString;
       Descricao            := q.FieldByName('descricao').AsString;
       DescricaoLonga       := q.FieldByName('descricao_longa').AsString;
       Prioridade           := q.FieldByName('prioridade').AsInteger;
       Header_Authorization := q.FieldByName('header_authorization').AsString;
       Header_Key1          := q.FieldByName('header_key1').AsString;
       Header_Val1          := q.FieldByName('header_val1').AsString;
       Header_Key2          := q.FieldByName('header_key2').AsString;
       Header_Val2          := q.FieldByName('header_val2').AsString;
       Body                 := q.FieldByName('body').AsString;
       Data_Criacao         := q.FieldByName('dt_criado').AsDateTime;
       OcultarCampos        := (q.FieldByName('ocultar_campos').AsInteger > 0);
       Exemplo              := q.FieldByName('exemplo').AsString;

       if q.FieldByName('dt_modificado').AsDateTime > 0 then begin
         Data_Modificacao := q.FieldByName('dt_modificado').AsDateTime;
         Motivo_Alteracao := q.FieldByName('motivo_alteracao').AsString;
       end;

       Result := True;
     end else
       FErroMsg := 'EndPoint não encontrado!';

     q.Close;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceApiEndPoints.Excluir(AIdEndPoint: Integer): Boolean;
// exclui o endpoint indicado
var
 q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;
  q        := ServidorDB.NewQuery();
  q.SQL.Add('delete from api_endpoints where idendpoint = ' + IntToStr(AIdEndPoint));

  try
    q.ExecSQL;
    Result := True;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceApiEndPoints.QueryLista(APesquisa: String): TZQuery;
// Retorna uma lista de endpoints da rota indicada
begin
  FErroMsg := '';
  Result   := ServidorDB.NewQuery();

  Result.SQL.Add('select ');
  Result.SQL.Add('i.idendpoint, i.idrota, i.metodo, i.endpoint, i.descricao, i.descricao_longa, i.prioridade, ');
  Result.SQL.Add('i.header_authorization, i.header_key1, i.header_val1, i.header_key2, i.header_val2, ');
  Result.SQL.Add('i.body, i.dt_criado, i.dt_modificado, i.motivo_alteracao, i.ocultar_campos, ');
  Result.SQL.Add('i.exemplo, ');
  Result.SQL.Add('(select count(*) from api_parametros where idendpoint = i.idendpoint) as qdeparam ');
  Result.SQL.Add('from api_endpoints i ');
  Result.SQL.Add('where i.idrota = ' + IntToStr(FIdRota) + ' ');

  if Trim(APesquisa) <> '' then
    Result.SQL.Add('and i.endpoint like :pesquisa ');

  Result.SQL.Add('order by i.prioridade, i.endpoint asc ');

  if Trim(APesquisa) <> '' then
    Result.ParamByName('pesquisa').AsString := '%' + APesquisa + '%';

  try
    Result.Open;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;
end;

function TServiceApiEndPoints.DataSetLista(APesquisa: String): TDataSource;
// retorna um dataset para uso em dbgrid, com os endpoint da rota indicada
var
 q : TZQuery;
begin
  FErroMsg := '';
  Result   := TDataSource.Create(nil);
  q        := ServidorDB.NewQuery();

  q.SQL.Add('select ');
  q.SQL.Add('i.idendpoint, r.rota, i.metodo, i.endpoint, i.descricao, i.prioridade ');
  q.SQL.Add('from api_endpoints i');
  q.SQL.Add('inner join api_rotas r on r.idrota = i.idrota ');
  q.SQL.Add('where i.idrota = ' + IntToStr(FIdRota) + ' ');

  if Trim(APesquisa) <> '' then
    q.SQL.Add('and i.endpoint like :pesquisa '); //where concat(nome,descricao) like '%api%'

  q.SQL.Add('order by i.prioridade, i.endpoint asc ');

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

