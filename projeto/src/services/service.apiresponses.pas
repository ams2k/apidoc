unit Service.ApiResponses;

// Response dos endpoints

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, DB, ZDataset;

type

  { TServiceAPIResponse }

  TServiceAPIResponse = class
  private
    FCodigo: Integer;
    FCodigoTexto: String;
    FErroMsg: String;
    FIdEndPoint: Integer;
    FIdResp: Integer;
    FResposta: String;
    FTipo: String;
  public
    constructor Create(AIdEndPoint: Integer);
    function Salvar(AIdResp: Integer): Boolean;
    function Ler(AIdResp: Integer): Boolean;
    function Excluir(AIdResp: Integer): Boolean;
    function QueryLista(APesquisa: String): TZQuery;
    function DataSetLista(APesquisa: String): TDataSource;
    property IdResp: Integer read FIdResp write FIdResp;
    property IdEndPoint: Integer read FIdEndPoint write FIdEndPoint;
    property Codigo: Integer read FCodigo write FCodigo;
    property CodigoTexto: String read FCodigoTexto write FCodigoTexto;
    property Tipo: String read FTipo write FTipo;
    property Resposta: String read FResposta write FResposta;
    property GetErroMsg: String read FErroMsg;
    class function DescricaoCodigo(ACodigo: Integer): String;
  end;

implementation

uses
  dm.bancodados;

{ TServiceAPIResponse }

constructor TServiceAPIResponse.Create(AIdEndPoint: Integer);
begin
  FIdEndPoint := AIdEndPoint;
end;

function TServiceAPIResponse.Salvar(AIdResp: Integer): Boolean;
// salva response do endpoint
var
  q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;

  if FIdEndPoint <1 then begin
    FErroMsg := 'ID do EndPoint é inválido!';
    Exit;
  end;

  q := ServidorDB.NewQuery();

  if AIdResp < 1 then begin
    q.SQL.Add('insert into api_responses ');
    q.SQL.Add('(idendpoint, codigo, codigo_txt, tipo, resposta) ');
    q.SQL.Add('values(:idendpoint, :codigo, :codigo_txt, :tipo, :resposta) ');
  end else begin
    q.SQL.Add('update api_responses set ');
    q.SQL.Add('idendpoint = :idendpoint, codigo = :codigo, codigo_txt = :codigo_txt, ');
    q.SQL.Add('tipo = :tipo, resposta = :resposta ');
    q.SQL.Add('where idresp = ' + IntToStr(AIdResp));
  end;

  CodigoTexto := TServiceAPIResponse.DescricaoCodigo(Codigo);

  q.ParamByName('idendpoint').AsInteger := IdEndPoint;
  q.ParamByName('codigo').AsInteger     := Codigo;
  q.ParamByName('codigo_txt').AsString  := CodigoTexto;
  q.ParamByName('tipo').AsString        := Tipo;
  q.ParamByName('resposta').AsString    := Resposta;

  try
     q.ExecSQL;
     if AIdResp < 1 then IdResp := ServidorDB.LastInsertedID else IdResp := AIdResp;
     Result := True;
  except on E: Exception do
     FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceAPIResponse.Ler(AIdResp: Integer): Boolean;
// ler dados da resposta do endpoint
var
  q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;
  q        := ServidorDB.NewQuery();

  q.SQL.Add('select ');
  q.SQL.Add('idresp, idendpoint, codigo, tipo, codigo_txt, resposta ');
  q.SQL.Add('from api_responses ');
  q.SQL.Add('where idresp = ' + IntToStr(AIdResp));

  try
     q.Open;

     if q.RecordCount = 1 then begin
       IdResp      := AIdResp;
       IdEndPoint  := q.FieldByName('idendpoint').AsInteger;
       Codigo      := q.FieldByName('codigo').AsInteger; //200, 400, 500
       CodigoTexto := q.FieldByName('codigo_txt').AsString;
       tipo        := q.FieldByName('tipo').AsString;    //text/html, application/json
       Resposta    := q.FieldByName('resposta').AsString;
       Result      := True;
     end else
       FErroMsg := 'Response não encontrado!';

     q.Close;
  except on E: Exception do
     FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceAPIResponse.Excluir(AIdResp: Integer): Boolean;
// exclui a resposta do endpoint
var
 q: TZQuery;
begin
  FErroMsg := '';
  Result   := False;
  q        := ServidorDB.NewQuery();
  q.SQL.Add('delete from api_responses where idresp = ' + IntToStr(AIdResp));

  try
    q.ExecSQL;
    Result := True;
  except on E: Exception do
    FErroMsg := E.Message;
  end;

  FreeAndNil(q);
end;

function TServiceAPIResponse.QueryLista(APesquisa: String): TZQuery;
// Retorna uma lista de respostas do endpoint
begin
  FErroMsg := '';
  Result   := ServidorDB.NewQuery();

  Result.SQL.Add('select ');
  Result.SQL.Add('idresp, idendpoint, codigo, tipo, codigo_txt, resposta ');
  Result.SQL.Add('from api_responses ');
  Result.SQL.Add('where idendpoint = ' + IntToStr(FIdEndPoint) + ' ');

  if Trim(APesquisa) <> '' then
    Result.SQL.Add('and resposta like :pesquisa ');

  Result.SQL.Add('order by resposta asc ');

  if Trim(APesquisa) <> '' then
    Result.ParamByName('pesquisa').AsString := '%' + APesquisa + '%';

  try
    Result.Open;
  except on E: Exception do
    FErroMsg := E.Message;
  end;
end;

function TServiceAPIResponse.DataSetLista(APesquisa: String): TDataSource;
// retorna um dataset para uso em dbgrid, com as respostas do endpoint
var
 q : TZQuery;
begin
  FErroMsg := '';
  Result   := TDataSource.Create(nil);
  q        := ServidorDB.NewQuery();

  q.SQL.Add('select ');
  q.SQL.Add('idresp, idendpoint, codigo, tipo, codigo_txt, resposta ');
  q.SQL.Add('from api_responses ');
  q.SQL.Add('where idendpoint = ' + IntToStr(FIdEndPoint) + ' ');

  if Trim(APesquisa) <> '' then
    q.SQL.Add('and codigo_txt like :pesquisa ');

  q.SQL.Add('order by codigo asc ');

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

class function TServiceAPIResponse.DescricaoCodigo(ACodigo: Integer): String;
// descrição dos códigos de resposta
begin
  Result := 'None';

  case ACodigo of
    100: Result := 'Continue';
    101: Result := 'Switching Protocols';
    102: Result := 'Processing';
    200: Result := 'Ok';
    201: Result := 'Created';
    202: Result := 'Accepted';
    203: Result := 'Non-authoritative Information';
    204: Result := 'No Content';
    205: Result := 'Reset Content';
    206: Result := 'Partial Content';
    207: Result := 'Multi-Status';
    208: Result := 'Already Reported';
    226: Result := 'Im Used';
    300: Result := 'Multiple Choices';
    301: Result := 'Moved Permanently';
    302: Result := 'Found';
    303: Result := 'See Other';
    304: Result := 'Not Modified';
    305: Result := 'Use Proxy';
    307: Result := 'Temporary Redirect';
    308: Result := 'Permanent Redirect';
    400: Result := 'Bad Request';
    401: Result := 'Unauthorized';
    402: Result := 'Payment Required';
    403: Result := 'Forbidden';
    404: Result := 'Not Found';
    405: Result := 'Method Not Allowed';
    406: Result := 'Not Acceptable';
    407: Result := 'Proxy Authentication Required';
    408: Result := 'Request Timeout';
    409: Result := 'Conflict';
    410: Result := 'Gone';
    411: Result := 'Length Required';
    412: Result := 'Precondition Failed';
    413: Result := 'Payload Too Large';
    414: Result := 'Request-URI Too Long';
    415: Result := 'Unsupported Media Type';
    416: Result := 'Requested Range Not Satisfiable';
    417: Result := 'Expectation Failed';
    418: Result := 'I am a teapot';
    421: Result := 'Misdirected Request';
    422: Result := 'Unprocessable Entity';
    423: Result := 'Locked';
    424: Result := 'Failed Dependency';
    426: Result := 'Upgrade Required';
    428: Result := 'Precondition Required';
    429: Result := 'Too Many Requests';
    431: Result := 'Request Header Fields Too Large';
    444: Result := 'Connection Closed Without Response';
    451: Result := 'Unavailable For Legal Reasons';
    499: Result := 'Client Closed Request';
    500: Result := 'Internal Server Error';
    501: Result := 'Not Implemented';
    502: Result := 'Bad Gateway';
    503: Result := 'Service Unavailable';
    504: Result := 'Gateway Timeout';
    505: Result := 'HTTP Version Not Supported';
    506: Result := 'Variant Also Negotiates';
    507: Result := 'Insufficient Storage';
    508: Result := 'Loop Detected';
    510: Result := 'Not Extended';
    511: Result := 'Network Authentication Required';
    599: Result := 'Network Connect Timeout Error';
  end;
end;

end.

