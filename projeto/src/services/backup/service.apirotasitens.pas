unit Service.ApiRotasEndPoints;

// Endpoints da rota
// Ex: /produtos/listagem

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, ZDataset, DB;

type

  { TServiceApiRotasEndPoints }

  TServiceApiRotasEndPoints = class
    private
      FBody: String;
      FData_Criacao: TDate;
      FData_Modificacao: TDate;
      FDescricao: String;
      FDescricaoLonga: String;
      FEndPoint: String;
      FErroMsg: String;
      FHeader_Authorization: String;
      FHeader_Key1: String;
      FHeader_Key2: String;
      FHeader_Val1: String;
      FHeader_Val2: String;
      FIdItem: Integer;
      FIdRota: Integer;
      FIsProducao: Boolean;
      FMetodo: String;
      FMotivo_Alteracao: String;
      FParametros: String;
      FPrioridade: Integer;
      FResponse_Error_Code: String;
      FResponse_Error_Msg: String;
      FResponse_OK_Code: String;
      FResponse_OK_Msg: String;
    public
      constructor Create(AIdRota: Integer);
      function Salvar(AIdItem: Integer): Boolean;
      function Ler(AIdItem: Integer): Boolean;
      function Excluir(AIdItem: Integer): Boolean;
      function QueryLista(APesquisa: String): TZQuery;
      function DataSetLista(APesquisa: String): TDataSource;
      property IdItem: Integer read FIdItem write FIdItem;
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
      property Parametros: String read FParametros write FParametros;
      property Body: String read FBody write FBody;
      property Response_OK_Code: String read FResponse_OK_Code write FResponse_OK_Code;
      property Response_OK_Msg: String read FResponse_OK_Msg write FResponse_OK_Msg;
      property Response_Error_Code: String read FResponse_Error_Code write FResponse_Error_Code;
      property Response_Error_Msg: String read FResponse_Error_Msg write FResponse_Error_Msg;
      property Data_Criacao: TDate read FData_Criacao write FData_Criacao;
      property Data_Modificacao: TDate read FData_Modificacao write FData_Modificacao;
      property Motivo_Alteracao: String read FMotivo_Alteracao write FMotivo_Alteracao;
      property GetErroMsg: String read FErroMsg;
      property IsProducao: Boolean read FIsProducao write FIsProducao;
  end;

implementation

uses
  dm.bancodados;

{ TServiceApiRotasEndPoints }

constructor TServiceApiRotasEndPoints.Create(AIdRota: Integer);
begin
  FIdRota := AIdRota; //id da rota a qual este item está vinculado
end;

function TServiceApiRotasEndPoints.Salvar(AIdItem: Integer): Boolean;
// salva o item da rota
var
  q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;

  if FIdRota <1 then begin
    FErroMsg := 'ID da rota é inválido!';
    Exit;
  end;

  q := ServidorDB.NewQuery();

  if AIdItem < 1 then begin
    q.SQL.Add('insert into api_rotas_itens ');
    q.SQL.Add('(idrota, metodo, endpoint, descricao, descricao_longa, prioridade, header_authorization, ');
    q.SQL.Add('header_key1, header_val1, header_key2, header_val2, parametros, body, ');
    q.SQL.Add('response_ok_code, response_ok_msg, response_error_code, response_error_msg, dt_criado) ');
    q.SQL.Add('values(:idrota, :metodo, :endpoint, :descricao, :descricao_longa, :prioridade, :header_authorization, ');
    q.SQL.Add(':header_key1, :header_val1, :header_key2, :header_val2, :parametros, :body, ');
    q.SQL.Add(':response_ok_code, :response_ok_msg, :response_error_code, :response_error_msg, datetime() ) ');
  end else begin
    q.SQL.Add('update api_rotas_itens set ');
    q.SQL.Add('idrota = :idrota, metodo = :metodo, endpoint = :endpoint, descricao = :descricao, ');
    q.SQL.Add('descricao_longa = :descricao_longa, prioridade = :prioridade, header_authorization = :header_authorization, ');
    q.SQL.Add('header_key1 = :header_key1, header_val1 = :header_val1, header_key2 = :header_key2, ');
    q.SQL.Add('header_val2 = :header_val2, parametros = :parametros, body = :body, ');
    q.SQL.Add('response_ok_code = :response_ok_code, response_ok_msg = :response_ok_msg, ');
    q.SQL.Add('response_error_code = :response_error_code, response_error_msg = :response_error_msg ');

    if IsProducao then
      q.SQL.Add(', dt_modificado = :dt_modificado, motivo_alteracao = :motivo_alteracao ');

    q.SQL.Add('where iditem = ' + IntToStr(AIdItem));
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
  q.ParamByName('parametros').AsString           := Parametros;
  q.ParamByName('body').AsString                 := Body;
  q.ParamByName('response_ok_code').AsString     := Response_OK_Code;
  q.ParamByName('response_ok_msg').AsString      := Response_OK_Msg;
  q.ParamByName('response_error_code').AsString  := Response_Error_Code;
  q.ParamByName('response_error_msg').AsString   := Response_Error_Msg;

  if (AIdItem > 0) and IsProducao then begin
    // este endpont foi alterado. Só altera se for indicado como produção.
    q.ParamByName('dt_modificado').AsDateTime  := Now;
    q.ParamByName('motivo_alteracao').AsString := Motivo_Alteracao;
  end;

  try
     q.ExecSQL;
     if AIdItem < 1 then IdItem := ServidorDB.LastInsertedID else IdItem := AIdItem;
     Result := True;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceApiRotasEndPoints.Ler(AIdItem: Integer): Boolean;
// ler dados do endpoint indicado
var
  q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;
  q        := ServidorDB.NewQuery();

  q.SQL.Add('select  ');
  q.SQL.Add('idrota, metodo, endpoint, descricao, descricao_longa, prioridade, header_authorization, ');
  q.SQL.Add('header_key1, header_val1, header_key2, header_val2, parametros, body, ');
  q.SQL.Add('response_ok_code, response_ok_msg, response_error_code, response_error_msg, ');
  q.SQL.Add('dt_criado, dt_modificado, motivo_alteracao ');
  q.SQL.Add('from api_rotas_itens ');
  q.SQL.Add('where iditem = ' + IntToStr(AIdItem));

  try
     q.Open;

     if q.RecordCount = 1 then begin
       IdItem               := AIdItem;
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
       Parametros           := q.FieldByName('parametros').AsString;
       Body                 := q.FieldByName('body').AsString;
       Response_OK_Code     := q.FieldByName('response_ok_code').AsString;
       Response_OK_Msg      := q.FieldByName('response_ok_msg').AsString;
       Response_Error_Code  := q.FieldByName('response_error_code').AsString;
       Response_Error_Msg   := q.FieldByName('response_error_msg').AsString;
       Data_Criacao         := q.FieldByName('dt_criado').AsDateTime;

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

function TServiceApiRotasEndPoints.Excluir(AIdItem: Integer): Boolean;
// exclui o endpoint indicado
var
 q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;
  q        := ServidorDB.NewQuery();
  q.SQL.Add('delete from api_rotas_itens where iditem = ' + IntToStr(AIdItem));

  try
    q.ExecSQL;
    Result := True;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceApiRotasEndPoints.QueryLista(APesquisa: String): TZQuery;
// Retorna uma lista de endpoints da rota indicada
begin
  FErroMsg := '';
  Result   := ServidorDB.NewQuery();

  Result.SQL.Add('select ');
  Result.SQL.Add('iditem, idrota, metodo, endpoint, descricao, descricao_longa, prioridade, header_authorization, ');
  Result.SQL.Add('header_key1, header_val1, header_key2, header_val2, parametros, body, ');
  Result.SQL.Add('response_ok_code, response_ok_msg, response_error_code, response_error_msg, ');
  Result.SQL.Add('dt_criado, dt_modificado, motivo_alteracao ');
  Result.SQL.Add('from api_rotas_itens ');
  Result.SQL.Add('where idrota = ' + IntToStr(FIdRota) + ' ');

  if Trim(APesquisa) <> '' then
    Result.SQL.Add('and endpoint like :pesquisa ');

  Result.SQL.Add('order by prioridade, endpoint asc ');

  if Trim(APesquisa) <> '' then
    Result.ParamByName('pesquisa').AsString := '%' + APesquisa + '%';

  try
    Result.Open;
  except
    on E: Exception do
      FErroMsg := E.Message;
  end;
end;

function TServiceApiRotasEndPoints.DataSetLista(APesquisa: String): TDataSource;
// retorna um dataset para uso em dbgrid, com os endpoint da rota indicada
var
 q : TZQuery;
begin
  FErroMsg := '';
  Result   := TDataSource.Create(nil);
  q        := ServidorDB.NewQuery();

  q.SQL.Add('select ');
  q.SQL.Add('iditem, idrota, metodo, endpoint, descricao, prioridade ');
  q.SQL.Add('from api_rotas_itens ');
  q.SQL.Add('where idrota = ' + IntToStr(FIdRota) + ' ');

  if Trim(APesquisa) <> '' then
    q.SQL.Add('and endpoint like :pesquisa ');

  q.SQL.Add('order by prioridade, endpoint asc ');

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

