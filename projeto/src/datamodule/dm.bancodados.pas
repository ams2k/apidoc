unit dm.bancodados;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, Dialogs, ZConnection, ZDataset, DB, SQLDB;

type

  { TDMBancoDados }

  TDMBancoDados = class(TDataModule)
    Conexao_DB: TZConnection;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    FMsgErro: string;
    FPathDLL, FPathBanco : String;
    FCriarTabelas: Boolean;
    procedure ChecaTabelas;
  public
    procedure Desconectar;
    procedure ChecaConexao;
    function NewQuery(): TZQuery;
    function LastIDCommand(): String;
    function LastInsertedID: Integer;
    property GetMsgErro: string read FMsgErro;
  end;

var
  ServidorDB: TDMBancoDados;

implementation

{$R *.lfm}

{  }

procedure TDMBancoDados.DataModuleCreate(Sender: TObject);
begin
  FMsgErro      := '';
  FPathBanco    := ExtractFileDir( ParamStr(0) ) + PathDelim + 'apidoc.db';
  FPathDLL      := ExtractFileDir( ParamStr(0) ) + PathDelim + 'sqlite3.dll';
  FCriarTabelas := not FileExists( FPathBanco );

  try
    with Conexao_DB do begin
     Protocol   := 'sqlite';
     AutoCommit := True;
     Database   := FPathBanco;

     {$IFDEF WINDOWS}
        LibraryLocation := FPathDLL;
     {$ENDIF}

     Connect;
    end;

    ChecaTabelas;
  except
    on E: Exception do
       FMsgErro := E.Message;
  end;
end;

procedure TDMBancoDados.DataModuleDestroy(Sender: TObject);
// desconecta do banco de daddos ao destruir este módulo
begin
  try
    if Conexao_DB.Connected then
       Conexao_DB.Disconnect;
  except
    on e: Exception do
      FMsgErro := e.Message;
  end;
end;

procedure TDMBancoDados.ChecaTabelas;
// Cria as tabelas se não existir
begin
  if not FCriarTabelas then Exit;

  ChecaConexao;

  try
    // cria as tabelas
    Conexao_DB.ExecuteDirect('CREATE TABLE IF NOT EXISTS api_info (' +
                             'idapi INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, ' +
                             'header_texto1 TEXT, ' +
                             'header_texto2 TEXT, ' +
                             'header_texto3 TEXT, ' +
                             'visao_geral TEXT, ' +
                             'prefixo varchar (100), ' +
                             'footer_texto1 TEXT, ' +
                             'footer_texto2 TEXT, ' +
                             'descricao varchar (500), ' +
                             'nome varchar (500), ' +
                             'url_logo varchar (300), ' +
                             'host varchar (100) ' +
                             '); ');

    Conexao_DB.ExecuteDirect('CREATE TABLE IF NOT EXISTS api_rotas (' +
                             'idrota INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, ' +
                             'idapi INTEGER REFERENCES api_info (idapi) ON DELETE CASCADE NOT NULL, ' +
                             'rota varchar (100) UNIQUE NOT NULL, ' +
                             'prioridade INTEGER NOT NULL, ' +
                             'descricao varchar (500)' +
                             '); ');

    Conexao_DB.ExecuteDirect('CREATE TABLE IF NOT EXISTS api_endpoints (' +
                             'idendpoint INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, ' +
                             'idrota INTEGER REFERENCES api_rotas (idrota) ON DELETE CASCADE NOT NULL, ' +
                             'metodo varchar (10) NOT NULL, ' +
                             'endpoint varchar (100) NOT NULL, ' +
                             'prioridade INTEGER NOT NULL, ' +
                             'header_authorization varchar (200), ' +
                             'header_key1 varchar (50), ' +
                             'header_val1 varchar (200), ' +
                             'header_key2 varchar (50), ' +
                             'header_val2 varchar (200), ' +
                             'body TEXT, ' +
                             'dt_criado datetime NOT NULL, ' +
                             'dt_modificado DATETIME, ' +
                             'motivo_alteracao TEXT, ' +
                             'descricao varchar (500), ' +
                             'descricao_longa TEXT, ' +
                             'ocultar_campos INTEGER NOT NULL DEFAULT (0), ' +
                             'exemplo varchar (250) ' +
                             '); ');

    Conexao_DB.ExecuteDirect('CREATE TABLE IF NOT EXISTS api_parametros (' +
                             'idparam INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, ' +
                             'idendpoint INTEGER REFERENCES api_endpoints (idendpoint) ON DELETE CASCADE NOT NULL, ' +
                             'nome varchar (50), ' +
                             'tipo varchar (50), ' +
                             'descricao TEXT, ' +
                             'prioridade INTEGER NOT NULL DEFAULT (0) ' +
                             '); ');

    Conexao_DB.ExecuteDirect('CREATE TABLE IF NOT EXISTS api_responses (' +
                             'idresp INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, ' +
                             'idendpoint INTEGER REFERENCES api_endpoints (idendpoint) ON DELETE CASCADE NOT NULL, ' +
                             'codigo INTEGER NOT NULL DEFAULT (0), ' +
                             'codigo_txt varchar (50), ' +
                             'tipo varchar (50), ' +
                             'resposta TEXT ' +
                             '); ');

    Conexao_DB.ExecuteDirect('CREATE INDEX IF NOT EXISTS idx_api_info ON api_info (idapi); ');
    Conexao_DB.ExecuteDirect('CREATE INDEX IF NOT EXISTS idx_api_rotas ON api_rotas (idrota, idapi, rota); ');
    Conexao_DB.ExecuteDirect('CREATE INDEX IF NOT EXISTS idx_api_endpoints ON api_endpoints (idendpoint, idrota, endpoint, prioridade); ');
    Conexao_DB.ExecuteDirect('CREATE INDEX IF NOT EXISTS idx_param ON api_parametros (idparam, idendpoint); ');
    Conexao_DB.ExecuteDirect('CREATE INDEX IF NOT EXISTS idx_api_response ON api_responses (idresp, idendpoint, codigo); ');
  except
  end;
end;

procedure TDMBancoDados.Desconectar;
// desconecta do banco de dados
begin
  try
    if Conexao_DB.Connected then
       Conexao_DB.Disconnect;
  except
    on e: Exception do
      FMsgErro := e.Message;
  end;
end;

procedure TDMBancoDados.ChecaConexao;
// se a conexão não estiver aberta, então tenta conectar no servidor/banco
begin
   FMsgErro := '';

   try
     if not Conexao_DB.Connected then Conexao_DB.Connect;
   except
    on e: Exception do
      FMsgErro := e.Message;
   end;
end;

function TDMBancoDados.NewQuery(): TZQuery;
// retorna a instância de uma nova query
begin
  ChecaConexao;

  Result := TZQuery.Create(nil);

  if FMsgErro.IsEmpty then begin
    try
      Result.Connection := Conexao_DB;
      Result.Close;
      Result.SQL.Clear;
    except
      on e: Exception do
        FMsgErro := e.Message;
    end;
  end;
end;

{ SQL para trazer o último id auto increment inserido }
function TDMBancoDados.LastIDCommand(): String;
begin
  Result := 'select last_insert_rowid() as id; ';
end;

function TDMBancoDados.LastInsertedID: Integer;
// retorna o último ID inserido, independente da tabela
begin
  Result := 0;

  try
    with NewQuery() do begin
      SQL.Add( LastIDCommand() );
      Open;

      if RecordCount > 0 then
         Result := FieldByName('id').AsInteger;

      Close;
    end;
  except
  end;
end;

end.

