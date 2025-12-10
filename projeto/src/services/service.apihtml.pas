unit Service.ApiHtml;

// gera a documentação da API indicada
//
// https://www.w3schools.com/css/css_table_style.asp
// Access-Control-Allow-Origin: *
// https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CORS#the_http_response_headers

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, ZDataset, DB, DateUtils,
  Service.ApiInfo, Service.ApiRotas, Service.ApiEndPoints,
  Service.ApiResponses, Service.ApiParametros;

type

  { TServiceApiDocumento }

  TServiceApiDocumento = class
    private
      FDocumentoPath: String;
      FErroMsg: String;
      FParamtersCount: Integer;
      { header e footer do documento da api}
      function GetDocHeader(api: TServiceAPIInfo): String;
      function GetDocFooter(api: TServiceAPIInfo): String;
      { rotas }
      function GetDocRotaHeader(qry: TZQuery): String;
      function GetDocRotaEndPoint(qry: TZQuery; AHost, APrefixo, ARota: String): String;
      function GetDocRotaFooter(qry: TZQuery): String;
      function GetResposta(AOcultar: Boolean; qry: TZQuery): String;
      function GetDetalhes(AOcultar: Boolean; ATitulo, AValor: String): String;
      function GetParametros(qry:TZQuery): String;
    public
      function GeraDocumento(AIdApi: Integer): Boolean;
      property GetErroMsg: String read FErroMsg;
      property GetDocumentoPath: String read FDocumentoPath;
  end;

implementation

{ TServiceApiDocumento }

function TServiceApiDocumento.GeraDocumento(AIdApi: Integer): Boolean;
// gera a documentação da api indicada
var
  api: TServiceAPIInfo;
  rota: TServiceApiRotas;
  qryRotas: TZQuery;
  endpoint: TServiceApiEndPoints;
  qryEndPoint: TZQuery;
  docFile: TextFile;
  docPathNome: String;
begin
  FErroMsg := '';
  FDocumentoPath := '';
  Result := False;

  api := TServiceAPIInfo.Create;

  if api.Ler(AIdApi) then begin
    // informações da api indicada
    docPathNome := ExtractFileDir( ParamStr(0) ) + PathDelim + 'doc.html';

    // deleta o arquivo, se existir
    if FileExists(docPathNome) then
       DeleteFile(docPathNome);

    // Define o arquivo a ser criado
    AssignFile(docFile, docPathNome);
    // Use exceptions to catch errors (this is the default so not absolutely requried)
    {$I+}

    try
      // Cria/Sobrescreve o arquivo
      Rewrite(docFile);

      // cria o cabeçalho do documento
      WriteLn(docFile, GetDocHeader(api));

      // obtém as rotas
      rota := TServiceApiRotas.Create(AIdApi);
      qryRotas := rota.QueryLista('');

      while not qryRotas.EOF do begin
        // pega a lista de endpoints de cada rota
        endpoint := TServiceApiEndPoints.Create( qryRotas.FieldByName('idrota').AsInteger );
        qryEndPoint := endpoint.QueryLista('');

        if qryEndPoint.RecordCount >0 then begin
          // header da rota raiz
          WriteLn(docFile, GetDocRotaHeader(qryRotas));

          while not qryEndPoint.EOF do begin
            // endpoint
            WriteLn(docFile, GetDocRotaEndPoint( qryEndPoint, api.Host, api.Prefixo, qryRotas.FieldByName('rota').AsString ));

            // próximo endpoint
            qryEndPoint.Next;
          end;

          // footer da rota raiz
          WriteLn(docFile, GetDocRotaFooter(qryRotas));
        end;

        qryEndPoint.Close;
        FreeAndNil(qryEndPoint);
        FreeAndNil(endpoint);

        // próxima rota raiz
        qryRotas.Next;
      end;

      qryRotas.Close;
      FreeAndNil(qryRotas);
      FreeAndNil(rota);

      // cria o footer do documento
      WriteLn(docFile, GetDocFooter(api));

      // fecha o arquivo
      CloseFile(docFile);

      // informações finais
      FDocumentoPath := docPathNome;
      Result := True;
    except
      on E: EInOutError do
       FErroMsg := 'Erro no manuseio do arquivo.' + sLineBreak + E.ClassName + sLineBreak + E.Message;
    end;
  end else
    FErroMsg := api.GetErroMsg;

  FreeAndNil(api);
end;

function TServiceApiDocumento.GetDocHeader(api: TServiceAPIInfo): String;
// retorna o cabeçalho do documento da api
begin
  Result := '';
  Result := Result + '<!DOCTYPE html> ' + sLineBreak;
  Result := Result + '<html lang="pt-br"> ' + sLineBreak;
  Result := Result + '<head> ' + sLineBreak;
  Result := Result + '    <meta charset="UTF-8"> ' + sLineBreak;
  Result := Result + '    <meta name="viewport" content="width=device-width, initial-scale=1.0"> ' + sLineBreak;
  Result := Result + '    <title>' + api.Nome + '</title> ' + sLineBreak;
  Result := Result + '    <style> ' + sLineBreak;
  Result := Result + '        body {  ' + sLineBreak;
  Result := Result + '            font-family: ''Arial'', sans-serif;  ' + sLineBreak;
  Result := Result + '            background-color: #f8f9fa;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '        tr:hover {background-color: #fffff0;}' + sLineBreak;
  Result := Result + '        .param1 { ' + sLineBreak;
  Result := Result + '            width: 100px; ' + sLineBreak;
  Result := Result + '        		margin-left: 5px; ' + sLineBreak;
  Result := Result + '            background-color: #fff;  ' + sLineBreak;
  Result := Result + '            padding: 5px; ' + sLineBreak;
  Result := Result + '            border-radius: 5px; ' + sLineBreak;
  Result := Result + '        } ' + sLineBreak;
  Result := Result + '        .param2 { ' + sLineBreak;
  Result := Result + '            width: 100px; ' + sLineBreak;
  Result := Result + '            margin-left: 5px; ' + sLineBreak;
  Result := Result + '            background-color: #fff;  ' + sLineBreak;
  Result := Result + '            padding: 5px; ' + sLineBreak;
  Result := Result + '            border-radius: 5px;   ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '        .param3 { ' + sLineBreak;
  Result := Result + '            margin-left: 5px; ' + sLineBreak;
  Result := Result + '            background-color: #fff;  ' + sLineBreak;
  Result := Result + '            padding: 5px; ' + sLineBreak;
  Result := Result + '            border-radius: 5px; ' + sLineBreak;
  Result := Result + '        }     ' + sLineBreak;
  Result := Result + '        .container {  ' + sLineBreak;
  Result := Result + '            margin-top: 8px;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '  ' + sLineBreak;
  Result := Result + '        h1, h2 {  ' + sLineBreak;
  Result := Result + '            color: #343a40;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '          ' + sLineBreak;
  Result := Result + '        i { color: #444; }  ' + sLineBreak;
  Result := Result + '          ' + sLineBreak;
  Result := Result + '        .toggle-symbol { font-weight: bold; }  ' + sLineBreak;
  Result := Result + '          ' + sLineBreak;
  Result := Result + '        .container-one {  ' + sLineBreak;
  Result := Result + '            width: 70px;  ' + sLineBreak;
  Result := Result + '            height: 90%;  ' + sLineBreak;
  Result := Result + '            float: left;  ' + sLineBreak;
  Result := Result + '            align-content: center;  ' + sLineBreak;
  Result := Result + '            border-radius: 5px;  ' + sLineBreak;
  Result := Result + '            font-size: 14px;  ' + sLineBreak;
  Result := Result + '            text-align: center;  ' + sLineBreak;
  Result := Result + '            color: #fff;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '  ' + sLineBreak;
  Result := Result + '        .container-two {  ' + sLineBreak;
  Result := Result + '            margin-left: 90px;              ' + sLineBreak;
  Result := Result + '            height: 90%;  ' + sLineBreak;
  Result := Result + '            align-content: center;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '  ' + sLineBreak;
  Result := Result + '        .container-one-post {  ' + sLineBreak;
  Result := Result + '            background-color: #49cc90;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '        .container-one-get {  ' + sLineBreak;
  Result := Result + '            background-color: #61affe;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '        .container-one-put {  ' + sLineBreak;
  Result := Result + '            background-color: #fca130;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '        .container-one-delete {  ' + sLineBreak;
  Result := Result + '            background-color: #f93e3e;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '        .verb-post {  ' + sLineBreak;
  Result := Result + '            background-color: #e8f6f0;  ' + sLineBreak;
  Result := Result + '            color: black;  ' + sLineBreak;
  Result := Result + '            border-radius: 5px;  ' + sLineBreak;
  Result := Result + '            border: 1px solid #49cc90;  ' + sLineBreak;
  Result := Result + '            padding: 15px;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '        .verb-get {  ' + sLineBreak;
  Result := Result + '            background-color: #ebf3fb;  ' + sLineBreak;
  Result := Result + '            color: black;  ' + sLineBreak;
  Result := Result + '            border-radius: 5px;  ' + sLineBreak;
  Result := Result + '            border: 1px solid #61affe;  ' + sLineBreak;
  Result := Result + '            padding: 15px;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '        .verb-put {  ' + sLineBreak;
  Result := Result + '            background-color: #fbf1e6;  ' + sLineBreak;
  Result := Result + '            color: black;  ' + sLineBreak;
  Result := Result + '            border-radius: 5px;  ' + sLineBreak;
  Result := Result + '            border: 1px solid #fca130;  ' + sLineBreak;
  Result := Result + '            padding: 15px;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '        .verb-delete {  ' + sLineBreak;
  Result := Result + '            background-color: #fae7e7;  ' + sLineBreak;
  Result := Result + '            color: black;  ' + sLineBreak;
  Result := Result + '            border-radius: 5px;  ' + sLineBreak;
  Result := Result + '            border: 1px solid #f93e3e;  ' + sLineBreak;
  Result := Result + '            padding: 15px;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '  ' + sLineBreak;
  Result := Result + '        .card-container {  ' + sLineBreak;
  Result := Result + '            width: 100%;  ' + sLineBreak;
  Result := Result + '            border: none;  ' + sLineBreak;
  Result := Result + '            background-color: #ddd;   ' + sLineBreak;
  Result := Result + '            cursor: pointer;  ' + sLineBreak;
  Result := Result + '            margin-bottom: 8px;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '          ' + sLineBreak;
  Result := Result + '        .card-container-title {  ' + sLineBreak;
  Result := Result + '        	  padding: 5px 5px 5px 5px;  ' + sLineBreak;
  Result := Result + '            color: #041444e;  ' + sLineBreak;
  Result := Result + '            font-size: 14px;  ' + sLineBreak;
  Result := Result + '            vertical-align: middle;  ' + sLineBreak;
  Result := Result + '            border-bottom: 1px solid #888;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '                ' + sLineBreak;
  Result := Result + '        .card-container-body {  ' + sLineBreak;
  Result := Result + '        	  padding: 8px 5px 2px 5px;  ' + sLineBreak;
  Result := Result + '            background-color: #eee;  ' + sLineBreak;
  Result := Result + '            display: all;  ' + sLineBreak;
  Result := Result + '            transition: all 0.3s ease-in-out;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '  ' + sLineBreak;
  Result := Result + '	    .card {  ' + sLineBreak;
  Result := Result + '            margin: 4px 0px 4px 0px; //Top Right Bothon Left  ' + sLineBreak;
  Result := Result + '            border: none;  ' + sLineBreak;
  Result := Result + '            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);  ' + sLineBreak;
  Result := Result + '            border-radius: 10px;  ' + sLineBreak;
  Result := Result + '            padding-bottom: 2px;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '          ' + sLineBreak;
  Result := Result + '        .card-header {  ' + sLineBreak;
  Result := Result + '            border-radius: 7px 7px 7px 7px;  ' + sLineBreak;
  Result := Result + '            padding: 4px 4px 2px 4px;  ' + sLineBreak;
  Result := Result + '            font-size: 18px;  ' + sLineBreak;
  Result := Result + '            cursor: pointer;  ' + sLineBreak;
  Result := Result + '            height: 30px;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '        .card-header-open {  ' + sLineBreak;
  Result := Result + '            border-radius: 7px 7px 0 0;  ' + sLineBreak;
  Result := Result + '            padding: 4px 4px 2px 4px;  ' + sLineBreak;
  Result := Result + '            font-size: 18px;  ' + sLineBreak;
  Result := Result + '            cursor: pointer;  ' + sLineBreak;
  Result := Result + '            height: 30px;  ' + sLineBreak;
  Result := Result + '            border-bottom: 0px; ' + sLineBreak;
  Result := Result + '        } ' + sLineBreak;
  Result := Result + '  ' + sLineBreak;
  Result := Result + '        .card-body {  ' + sLineBreak;
  Result := Result + '            padding: 5px 10px 10px 10px;  ' + sLineBreak;
  Result := Result + '            background-color: #ffffff;  ' + sLineBreak;
  Result := Result + '            border-radius: 0 0 10px 10px;  ' + sLineBreak;
  Result := Result + '            font-size: 14px;  ' + sLineBreak;
  Result := Result + '            display: none;  ' + sLineBreak;
  Result := Result + '            transition: all 0.3s ease-in-out;  ' + sLineBreak;
  Result := Result + '            cursor: default;  ' + sLineBreak;
  Result := Result + '        } ' + sLineBreak;
  Result := Result + '          ' + sLineBreak;
  Result := Result + '        .card-body-post {  ' + sLineBreak;
  Result := Result + '            border: 1px solid #49cc90;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '        .card-body-get {  ' + sLineBreak;
  Result := Result + '            border: 1px solid #61affe;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '        .card-body-put {  ' + sLineBreak;
  Result := Result + '            border: 1px solid #fca130;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '        .card-body-delete {  ' + sLineBreak;
  Result := Result + '            border: 1px solid #f93e3e;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '          ' + sLineBreak;
  Result := Result + '     .card-container-title:hover {  ' + sLineBreak;
  Result := Result + '            background-color: rgba(0, 170, 255, 0.5);  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '          ' + sLineBreak;
  Result := Result + '        .verb-post:hover { background-color: rgba(73, 204, 144, 0.15); }  ' + sLineBreak;
  Result := Result + '        .verb-get:hover { background-color: rgba(97, 175, 254, 0.15); }  ' + sLineBreak;
  Result := Result + '        .verb-put:hover { background-color: rgba(252, 161, 48, 0.15); }  ' + sLineBreak;
  Result := Result + '        .verb-delete:hover { background-color: rgba(249, 62, 62, 0.15); }  ' + sLineBreak;
  Result := Result + '          ' + sLineBreak;
  Result := Result + '  ' + sLineBreak;
  Result := Result + '        pre {  ' + sLineBreak;
  Result := Result + '            background-color: #f1f3f5;  ' + sLineBreak;
  Result := Result + '            padding: 6px;  ' + sLineBreak;
  Result := Result + '            border-radius: 5px;  ' + sLineBreak;
  Result := Result + '            font-size: 12px;  ' + sLineBreak;
  Result := Result + '            overflow-x: auto;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '  ' + sLineBreak;
  Result := Result + '        .table th {  ' + sLineBreak;
  Result := Result + '            background-color: #f8f9fa;  ' + sLineBreak;
  Result := Result + '            color: #495057;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '  ' + sLineBreak;
  Result := Result + '        button {  ' + sLineBreak;
  Result := Result + '            background-color: #ffffff;  ' + sLineBreak;
  Result := Result + '            border: 1px solid #ccc;  ' + sLineBreak;
  Result := Result + '            border-radius: 5px;  ' + sLineBreak;
  Result := Result + '            padding: 5px 10px;  ' + sLineBreak;
  Result := Result + '            cursor: pointer;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '  ' + sLineBreak;
  Result := Result + '        button:hover {  ' + sLineBreak;
  Result := Result + '            background-color: #f1f3f5;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '          ' + sLineBreak;
  Result := Result + '        header {  ' + sLineBreak;
  Result := Result + '        	  height: 140px; ' + sLineBreak;
  Result := Result + '           margin-top: 5px;  ' + sLineBreak;
  Result := Result + '           padding: 10px;  ' + sLineBreak;
  Result := Result + '           background-color: #343a40;  ' + sLineBreak;
  Result := Result + '           color: white;  ' + sLineBreak;
  Result := Result + '           text-align: center;  ' + sLineBreak;
  Result := Result + '           border-radius: 5px;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '          ' + sLineBreak;
  Result := Result + '        header h1 {  ' + sLineBreak;
  Result := Result + '            text-decoration: none;  ' + sLineBreak;
  Result := Result + '            color: white;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '  ' + sLineBreak;
  Result := Result + '        footer {  ' + sLineBreak;
  Result := Result + '            margin-top: 50px;  ' + sLineBreak;
  Result := Result + '            padding: 10px;  ' + sLineBreak;
  Result := Result + '            background-color: #343a40;  ' + sLineBreak;
  Result := Result + '            color: white;  ' + sLineBreak;
  Result := Result + '            text-align: center;  ' + sLineBreak;
  Result := Result + '            border-radius: 5px;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '  ' + sLineBreak;
  Result := Result + '        footer a {  ' + sLineBreak;
  Result := Result + '            color: #fff;  ' + sLineBreak;
  Result := Result + '            text-decoration: none;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '  ' + sLineBreak;
  Result := Result + '        footer a:hover {  ' + sLineBreak;
  Result := Result + '            text-decoration: underline;  ' + sLineBreak;
  Result := Result + '        }  ' + sLineBreak;
  Result := Result + '          ' + sLineBreak;
  Result := Result + '        .mb-4 {margin-bottom:1.1rem!important}  ' + sLineBreak;
  Result := Result + '        .linha {  ' + sLineBreak;
  Result := Result + '           display: flex;  ' + sLineBreak;
  Result := Result + '           justify-content: space-between;  ' + sLineBreak;
  Result := Result + '           align-items: center;  ' + sLineBreak;
  Result := Result + '        } ' + sLineBreak;
  Result := Result + '        .linha a {  ' + sLineBreak;
  Result := Result + '    	  text-decoration: none;  ' + sLineBreak;
  Result := Result + '    	  margin-left: auto;  ' + sLineBreak;
  Result := Result + '	      }  ' + sLineBreak;
  Result := Result + '	   div { ' + sLineBreak;
  Result := Result + '    		display: block; ' + sLineBreak;
  Result := Result + '    		unicode-bidi: isolate; ' + sLineBreak;
  Result := Result + '		} ' + sLineBreak;
  Result := Result + '		code { ' + sLineBreak;
  Result := Result + '         color: #444; ' + sLineBreak;
  Result := Result + '    		background-color: #f5f5f5; ' + sLineBreak;
  Result := Result + '         font: monospace, Consolas,"courier new"; ' + sLineBreak;
  Result := Result + '         font-size: 12px; ' + sLineBreak;
  Result := Result + '    		padding: 1px 4px; ' + sLineBreak;
  Result := Result + '    		border: 1px solid #cfcfcf; ' + sLineBreak;
  Result := Result + '         border-radius: 3px; ' + sLineBreak;
  Result := Result + '		} ' + sLineBreak;
  Result := Result + '		.definition { ' + sLineBreak;
  Result := Result + '    		margin-top: 12px; ' + sLineBreak;
  Result := Result + '    		margin-bottom: 12px; ' + sLineBreak;
  Result := Result + '		} ' + sLineBreak;
  Result := Result + '		.definition .uri { ' + sLineBreak;
  Result := Result + '    		word-break: break-all; ' + sLineBreak;
  Result := Result + '    		word-wrap: break-word; ' + sLineBreak;
  Result := Result + '		} ' + sLineBreak;
  Result := Result + '		.definition .hostname { ' + sLineBreak;
  Result := Result + '    		opacity: .6; ' + sLineBreak;
  Result := Result + '		} ' + sLineBreak;
  Result := Result + '		.definition .method.get { ' + sLineBreak;
  Result := Result + '    		color: #61affe; ' + sLineBreak;
  Result := Result + '		} ' + sLineBreak;
  Result := Result + '		.definition .method.post { ' + sLineBreak;
  Result := Result + '    		color: #49cc90; ' + sLineBreak;
  Result := Result + '		} ' + sLineBreak;
  Result := Result + '		.definition .method.put { ' + sLineBreak;
  Result := Result + '    		color: #fca130; ' + sLineBreak;
  Result := Result + '		} ' + sLineBreak;
  Result := Result + '		.definition .method.delete { ' + sLineBreak;
  Result := Result + '    		color: #f93e3e; ' + sLineBreak;
  Result := Result + '		} ' + sLineBreak;
  Result := Result + '		.definition .method { ' + sLineBreak;
  Result := Result + '    		font-weight: bold; ' + sLineBreak;
  Result := Result + '		} ' + sLineBreak;
  Result := Result + '		.name { ' + sLineBreak;
  Result := Result + '    		float: right; ' + sLineBreak;
  Result := Result + '    		font-weight: normal; ' + sLineBreak;
  Result := Result + '    		padding: 6px 0; ' + sLineBreak;
  Result := Result + '		} ' + sLineBreak;
  Result := Result + '		.collapse-button { ' + sLineBreak;
  Result := Result + '    		float: right; ' + sLineBreak;
  Result := Result + '		} ' + sLineBreak;
  Result := Result + '		.collapse-button .close { ' + sLineBreak;
  Result := Result + '    		display: none; ' + sLineBreak;
  Result := Result + '    		color: #428bca; ' + sLineBreak;
  Result := Result + '    		cursor: pointer; ' + sLineBreak;
  Result := Result + '		} ' + sLineBreak;
  Result := Result + '		.collapse-button .open { ' + sLineBreak;
  Result := Result + '    		color: #428bca; ' + sLineBreak;
  Result := Result + '    		cursor: pointer; ' + sLineBreak;
  Result := Result + '		} ' + sLineBreak;
  Result := Result + '    </style> ' + sLineBreak;
  Result := Result + '</head> ' + sLineBreak;
  Result := Result + '<body> ' + sLineBreak;
  Result := Result + '    <div class="container"> ' + sLineBreak;
  Result := Result + '        <header class="mb-4"> ' + sLineBreak;
  Result := Result + '           <div class="container-one" style="height:140px; vertical-align:middle;"> ' + sLineBreak;

  if Trim(api.Url_Logo) <> '' then
     Result := Result + '             <img src="'+ api.Url_Logo + '" width="128" height="128" border="0" alt="Logo">' + sLineBreak;

  Result := Result + '           </div>' + sLineBreak;
  Result := Result + '           <div class="container-two">' + sLineBreak;
  Result := Result + '             <h1>' + api.Header_Texto1 + '</h1> ' + sLineBreak;
  Result := Result + '             <p>' + api.Header_Texto2 + '</p> ' + sLineBreak;
  Result := Result + '             <p>' + api.Header_Texto3 + '</p> ' + sLineBreak;
  Result := Result + '           </div>' + sLineBreak;
  Result := Result + '        </header> ' + sLineBreak;
  Result := Result + ' ' + sLineBreak;
  Result := Result + '        <section id="overview"> ' + sLineBreak;

  if Trim(api.Visao_Geral) <> '' then begin
    Result := Result + '            <h2>Visão Geral</h2> ' + sLineBreak;
    Result := Result + '            <p><font style="font-size:14px;">' + api.Visao_Geral + '</font></p> ' + sLineBreak;
  end;

  Result := Result + '        </section> ' + sLineBreak;
  Result := Result + ' ' + sLineBreak;
  Result := Result + '        <section id="endpoints"> ' + sLineBreak;
  Result := Result + '            <div class="linha">' + sLineBreak;
  Result := Result + '    	    <h2>Endpoints da API</h2> ' + sLineBreak;
  Result := Result + '    	    <a href="#" onclick="minimizarRotas()" style="font-size: 12px;">Retrair tudo</a>&nbsp;&nbsp; ' + sLineBreak;
  Result := Result + '		  </div> ' + sLineBreak;
  Result := Result + '            <hr style="border: 1px solid #a0a0a0;"> ' + sLineBreak;
  Result := Result + ' ' + sLineBreak;
end;

function TServiceApiDocumento.GetDocFooter(api: TServiceAPIInfo): String;
// retorna o rodape do documento da api
begin
  Result := '';
  Result := Result + ' ' + sLineBreak;
  Result := Result + '          <hr style="border: 1px solid #a0a0a0;"> ' + sLineBreak;
  Result := Result + '        </section> ' + sLineBreak;
  Result := Result + ' ' + sLineBreak;
  Result := Result + '        <section id="errors"> ' + sLineBreak;
  Result := Result + '            <h3>Códigos de Erro</h3> ' + sLineBreak;
  Result := Result + '            <table class="table"> ' + sLineBreak;
  Result := Result + '                <thead> ' + sLineBreak;
  Result := Result + '                    <tr> ' + sLineBreak;
  Result := Result + '                        <th>Código</th> ' + sLineBreak;
  Result := Result + '                        <th>Mensagem</th> ' + sLineBreak;
  Result := Result + '                    </tr> ' + sLineBreak;
  Result := Result + '                </thead> ' + sLineBreak;
  Result := Result + '                <tbody> ' + sLineBreak;
  Result := Result + '                    <tr> ' + sLineBreak;
  Result := Result + '                        <td align="center">400</td> ' + sLineBreak;
  Result := Result + '                        <td>Requisição inválida</td> ' + sLineBreak;
  Result := Result + '                    </tr> ' + sLineBreak;
  Result := Result + '                    <tr> ' + sLineBreak;
  Result := Result + '                        <td align="center">404</td> ' + sLineBreak;
  Result := Result + '                        <td>Recurso não encontrado</td> ' + sLineBreak;
  Result := Result + '                    </tr> ' + sLineBreak;
  Result := Result + '                    <tr> ' + sLineBreak;
  Result := Result + '                        <td align="center">500</td> ' + sLineBreak;
  Result := Result + '                        <td>Erro interno do servidor</td> ' + sLineBreak;
  Result := Result + '                    </tr> ' + sLineBreak;
  Result := Result + '                </tbody> ' + sLineBreak;
  Result := Result + '            </table> ' + sLineBreak;
  Result := Result + '        </section> ' + sLineBreak;
  Result := Result + ' ' + sLineBreak;
  Result := Result + '        <footer> ' + sLineBreak;
  Result := Result + '            <p>' + api.Footer_Texto1 + '</p> ' + sLineBreak;

  if Trim(api.Footer_Texto2) <> '' then
     Result := Result + '            <p>' + api.Footer_Texto2 + '</p> ' + sLineBreak;

  Result := Result + '        </footer> ' + sLineBreak;
  Result := Result + '    </div> ' + sLineBreak;
  Result := Result + ' ' + sLineBreak;
  Result := Result + '     ' + sLineBreak;
  Result := Result + '    <script> ' + sLineBreak;
  Result := Result + '        function toggleVisibility(id) { ' + sLineBreak;
  Result := Result + '            var element = document.getElementById(id); ' + sLineBreak;
  Result := Result + '            var estiloAtual = window.getComputedStyle(element).display; ' + sLineBreak;
  Result := Result + '            var icon = document.getElementById("icon_" + id); ' + sLineBreak;
  Result := Result + '            var pai = document.getElementById("ch_" + id); ' + sLineBreak;
  Result := Result + ' ' + sLineBreak;
  Result := Result + '	 	  if (pai !== null){            ' + sLineBreak;
  Result := Result + '               var classe = pai.className; ' + sLineBreak;
  Result := Result + ' ' + sLineBreak;
  Result := Result + '               if (classe.indexOf("card-header-open") == 0) { ' + sLineBreak;
  Result := Result + '               	classe = classe.replace("card-header-open", "card-header"); ' + sLineBreak;
  Result := Result + '               } else if (classe.indexOf("card-header") == 0) { ' + sLineBreak;
  Result := Result + '            	classe = classe.replace("card-header", "card-header-open");            	 ' + sLineBreak;
  Result := Result + '               } ' + sLineBreak;
  Result := Result + '               document.getElementById("ch_" + id).className = classe; ' + sLineBreak;
  Result := Result + '            }             ' + sLineBreak;
  Result := Result + ' ' + sLineBreak;
  Result := Result + '            if (estiloAtual === "none") { ' + sLineBreak;
  Result := Result + '                element.style.display = "block"; ' + sLineBreak;
  Result := Result + '                icon.textContent = ''▼''; ' + sLineBreak;
  Result := Result + '            } else { ' + sLineBreak;
  Result := Result + '                element.style.display = "none"; ' + sLineBreak;
  Result := Result + '                icon.textContent = ''▶''; ' + sLineBreak;
  Result := Result + '            } ' + sLineBreak;
  Result := Result + '        } ' + sLineBreak;
  Result := Result + '         ' + sLineBreak;
  Result := Result + '        function minimizarRotas() { ' + sLineBreak;
  Result := Result + '          document.querySelectorAll(''[id^="ep"]'').forEach(elemento => { ' + sLineBreak;
  Result := Result + '            elemento.style.display = ''none''; ' + sLineBreak;
  Result := Result + '            var icon = document.getElementById("icon_" + elemento.id); ' + sLineBreak;
  Result := Result + '            icon.textContent = ''▶''; ' + sLineBreak;
  Result := Result + '          }); ' + sLineBreak;
  Result := Result + '        } ' + sLineBreak;
  Result := Result + '    </script> ' + sLineBreak;
  Result := Result + '</body> ' + sLineBreak;
  Result := Result + '</html> ' + sLineBreak;
end;

function TServiceApiDocumento.GetDocRotaEndPoint(qry: TZQuery; AHost, APrefixo, ARota: String): String;
// retorna o endpoint da rota do documento da api
var
  respostas: TServiceAPIResponse;
  qryRespostas: TZQuery;
  sEndPoint, sToggle, sMetodo, sCssVerbo: String;
  sDescricao, sDescricao_longa, sAlteracoes: String;
  sHeader, sBody: String;
  sExemploHost, sExemploEndpoint: String;
  j: Integer;
begin
  // Lista de Responses deste endpoint
  respostas    := TServiceAPIResponse.Create(qry.FieldByName('idendpoint').AsInteger);
  qryRespostas := respostas.QueryLista('');

  // ajustes na rota
  ARota := Trim(ARota);
  if LeftStr(ARota, 1) = '/' then ARota := ARota.Substring(1);
  if RightStr(ARota, 1) = '/' then ARota := ARota.Substring(0, ARota.Length-1);

  // Prefixo da api ( ex: /api/v2/ ) se foi informado (não obrigatório)
  APrefixo := Trim(APrefixo);

  while RightStr(APrefixo, 1) = '/' do
    APrefixo := LeftStr(APrefixo, Length(APrefixo)-1);

  if (APrefixo <> '') and (LeftStr(APrefixo, 1) <> '/') then APrefixo := '/' + APrefixo;

  // caminho completo do endpoint
  sEndPoint := StringReplace('/' + Trim(ARota) + '/' + qry.FieldByName('endpoint').AsString, '//', '/', [rfReplaceAll]);
  while RightStr(sEndPoint, 1) = '/' do
    sEndPoint := LeftStr(sEndPoint, Length(sEndPoint)-1);

  // ID do objeto para a função toggleVisibility()
  sToggle := Trim(ARota) + IntToStr(qry.FieldByName('idendpoint').AsInteger);

  //Verbo: POST, GET, PUT, DELETE
  sMetodo := Trim(qry.FieldByName('metodo').AsString);

  // para identificar a classe CSS
  sCssVerbo := LowerCase(sMetodo);

  // Exemplo de endpoint
  sExemploHost     := '';
  sExemploEndpoint := Trim(qry.FieldByName('exemplo').AsString);
  j := sExemploEndpoint.IndexOf(Trim(ARota));
  if j > 2 then begin
    try
      sExemploHost := sExemploEndpoint.Substring(0, j); // antes de '/'

      while RightStr(sExemploHost, 1) = '/' do
        sExemploHost := LeftStr(sExemploHost, Length(sExemploHost)-1);

      sExemploEndpoint := StringReplace('/' + sExemploEndpoint.Substring(j), '//', '/', [rfReplaceAll]);
      sExemploEndpoint := '<b>' + sExemploEndpoint + '</b>';
    except
      on E: Exception do begin
        sExemploHost     := '';
        sExemploEndpoint := Trim(qry.FieldByName('exemplo').AsString);
      end;
    end;
  end;

  // Descrição breve e longa do endpoint
  sDescricao := Trim(qry.FieldByName('descricao').AsString);
  sDescricao_longa := Trim(qry.FieldByName('descricao_longa').AsString);
  if sDescricao_longa = '' then sDescricao_longa := sDescricao;

  // Alterações do endpoint
  sAlteracoes := '';
  if Trim(qry.FieldByName('motivo_alteracao').AsString) <> '' then
    sAlteracoes := '<p><b>Última alteração</b> - ' + FormatDateTime('dd/mm/yyyy hh:nn:ss', qry.FieldByName('dt_modificado').AsDateTime) + '<br><font style="font-size:12px">' + qry.FieldByName('motivo_alteracao').AsString + '</font></p>';

  // Request - Header
  sHeader := '';
  if Trim(qry.FieldByName('header_authorization').AsString) <> '' then begin
     if sHeader <> '' then sHeader := sHeader + sLineBreak;
     sHeader := sHeader + '<b>Authorization</b> ' + Trim(qry.FieldByName('header_authorization').AsString);
  end;

  if Trim(qry.FieldByName('header_key1').AsString) <> '' then begin
    if sHeader <> '' then sHeader := sHeader + sLineBreak;
    sHeader := sHeader + '<b>' + Trim(qry.FieldByName('header_key1').AsString) + '</b> ' + qry.FieldByName('header_val1').AsString;
  end;

  if Trim(qry.FieldByName('header_key2').AsString) <> '' then begin
    if sHeader <> '' then sHeader := sHeader + sLineBreak;
    sHeader := sHeader + '<b>' + Trim(qry.FieldByName('header_key2').AsString) + '</b> ' + qry.FieldByName('header_val2').AsString;
  end;

  if sHeader = '' then sHeader := 'None';

  // Request - Body
  sBody := 'None';
  if Trim(qry.FieldByName('body').AsString) <> '' then
     sBody := qry.FieldByName('body').AsString;

  Result := '' + sLineBreak;
  Result := Result + '<!-- ' + UpperCase(sMetodo) + ' ' + ARota + ' --> ' + sLineBreak;
  Result := Result + '            <div class="card"> ' + sLineBreak;
  Result := Result + '                <div class="card-header verb-'+ sCssVerbo + '" id="ch_' + sToggle + '" onclick="toggleVisibility(''' + sToggle + ''')"> ' + sLineBreak;
  Result := Result + '                    <div class="container-one container-one-' +sCssVerbo + '">' + UpperCase(sMetodo) + '</div> ' + sLineBreak;
  Result := Result + '                    <div class="container-two"><code class="uri">' + sEndPoint + '</code>&nbsp;&nbsp;&nbsp;<i class="name" style="font-size:12px;">' + sDescricao + '</i></div> ' + sLineBreak;
  Result := Result + '                </div> ' + sLineBreak;
  Result := Result + '                <div class="card-body card-body-' + sCssVerbo + '" id="'+ sToggle + '"> ' + sLineBreak;

  // exemplo de chamada do endpoint
  if sExemploEndpoint <> '' then begin
    Result := Result + '                  <div class="definition"> ' + sLineBreak;
    Result := Result + '                     <b style="padding-bottom:8px;">Exemplo:</b>&nbsp;<br> ' + sLineBreak;
    Result := Result + '			   <span class="method ' +sCssVerbo + '">' + UpperCase(sMetodo) + '</span>&nbsp;  ' + sLineBreak;
    Result := Result + ' 			     <span class="uri"> ' + sLineBreak;
    Result := Result + '  		             <span class="hostname">' + sExemploHost + '</span>' + sExemploEndpoint + sLineBreak;
    Result := Result + ' 			   </span> ' + sLineBreak;
    Result := Result + '			</div> ' + sLineBreak;
  end;

  Result := Result + '                  <p><strong style="padding-bottom:8px;">Descrição: </strong><br>' + sDescricao_longa + '</p> ' + sLineBreak;
  Result := Result + sAlteracoes + sLineBreak;

  //----------------------------------------------
  // Requests
  Result := Result + '<br><div class="line" style="border-bottom: 1px solid #ddd; height:18px; margin: 10px 0px 5px 0px;"><p><b style="color: red; border: 1px solid #ddd; background-color:#efefef; border-radius: 5px;padding: 4px 4px 2px 4px;">Requests </b></p></div>' + sLineBreak;

  // tabela de requests
  Result := Result + '<table style="border: 1px solid #c0c0c0; width:100%" cellpadding=0 cellspacing=0>' + sLineBreak;
  Result := Result + '<tr><td style="text-align: center; background-color:#c0c0c0; width: 150px;">Nome</td><td style="background-color:#c0c0c0;">Descrição</td><td style="width:10px; background-color:#c0c0c0;">&nbsp;&nbsp;</td></tr>' + sLineBreak;

  // campos de parâmetros
  FParamtersCount := 0;
  Result := Result + GetDetalhes((qry.FieldByName('ocultar_campos').AsInteger = 1), 'Header', sHeader);
  Result := Result + GetParametros(qry);
  Result := Result + GetDetalhes((qry.FieldByName('ocultar_campos').AsInteger = 1), 'Body', sBody);

  // fechamento da tabela
  if FParamtersCount = 0 then
    Result := Result + '<tr><td style="text-align: center;">None</td><td><pre>None</pre></td><td style="width:10px;">&nbsp;&nbsp;</td></tr>' + sLineBreak;

  Result := Result + '</table>' + sLineBreak;

  //----------------------------------------------
  // Responses
  Result := Result + '<br><div class="line" style="border-bottom: 1px solid #ddd; height:18px; margin: 5px 0px 5px 0px;"><p><b style="color: red; border: 1px solid #ddd; background-color:#efefef; border-radius: 5px;padding: 4px 4px 2px 4px;">Responses </b></p></div>' + sLineBreak;

  // tabela de respostas
  Result := Result + '<table style="border: 1px solid #c0c0c0; width:100%" cellpadding=0 cellspacing=0>' + sLineBreak;
  Result := Result + '<tr><td style="text-align: center; background-color:#c0c0c0; width: 150px;">Código</td><td style="background-color:#c0c0c0;">Descrição</td><td style="width:10px; background-color:#c0c0c0;">&nbsp;&nbsp;</td></tr>' + sLineBreak;

  if qryRespostas.RecordCount > 0 then begin
    qryRespostas.First;

    while not qryRespostas.EOF do begin
      Result := Result + GetResposta((qry.FieldByName('ocultar_campos').AsInteger = 1), qryRespostas);
      qryRespostas.Next;
    end;
  end else
    Result := Result + '<tr><td style="text-align: center;">&nbsp;</td><td><pre>None</pre></td><td style="width:10px;">&nbsp;&nbsp;</td></tr>' + sLineBreak;

  Result := Result + '</table>' + sLineBreak;
  Result := Result + '                </div> ' + sLineBreak;
  Result := Result + '            </div> ' + sLineBreak;

  qryRespostas.Close;
  FreeAndNil(qryRespostas);
  FreeAndNil(respostas);
end;

function TServiceApiDocumento.GetDocRotaHeader(qry: TZQuery): String;
// retorna o header da rota
var
  sRota, sDescricao, sToggle: String;
begin
  sRota := qry.FieldByName('rota').AsString;
  sDescricao := qry.FieldByName('descricao').AsString;
  sToggle := sRota + IntToStr(qry.FieldByName('idrota').AsInteger);

  if Length(sDescricao) > 0 then
     sDescricao := '&nbsp;&nbsp;&nbsp;<i class="name" style="font-size:12px;">' + sDescricao + '</i>';

  Result := '' + sLineBreak;
  Result := Result + '            <!-- início da rota: ' + sRota + ' --> ' + sLineBreak;
  Result := Result + '            <div class="card-container"> ' + sLineBreak;
  Result := Result + '             <div class="card-container-title" onclick="toggleVisibility(''ep'+ sToggle +''')"><span id="icon_ep' + sToggle + '" class="toggle-symbol">▼</span>&nbsp;&nbsp;<strong>' + sRota + '</strong>' + sDescricao + '</div> ' + sLineBreak;
  Result := Result + '             <div class="card-container-body" id="ep' + sToggle +'"> ' + sLineBreak;
  Result := Result + '             ' + sLineBreak;
  Result := Result + ' ' + sLineBreak;
end;

function TServiceApiDocumento.GetDocRotaFooter(qry: TZQuery): String;
// retorna o footer da rota
var
  sRota: String;
begin
  sRota  := qry.FieldByName('rota').AsString;
  Result := '' + sLineBreak;
  Result := Result + '           </div> <!-- card-container-body --> ' + sLineBreak;
  Result := Result + '           </div> <!-- card-container --> ' + sLineBreak;
  Result := Result + '           <!-- fim da rota: ' + sRota + ' --> ' + sLineBreak;
  Result := Result + '            ' + sLineBreak;
end;

function TServiceApiDocumento.GetResposta(AOcultar: Boolean; qry: TZQuery): String;
// retorna uma tr com a response
var
  codigo, resposta, tipo, codigotxt: String;
begin
  codigo    := IntToStr(qry.FieldByName('codigo').AsInteger);
  resposta  := Trim(qry.FieldByName('resposta').AsString);
  tipo      := Trim(qry.FieldByName('tipo').AsString);
  codigotxt := Trim(qry.FieldByName('codigo_txt').AsString);
  Result    := '';

  // https://www.w3schools.com/css/css_table_style.asp

  if not resposta.IsEmpty then begin
    Result := '<tr>' +
              '<td style="text-align: center; border-bottom: 1px solid #ddd;">' + codigo + '</td>' +
              '<td style="border-bottom: 1px solid #ddd;">' +
              ' <div class="linha" style="height:12px; margin: 6px 5px 0px 3px;">' +
              '  <p style="font-color:#ccc; font-size:11px;">' + codigotxt + '</p>' +
              '  <p style="font-color:#ccc; font-size:11px;">' + tipo + '&nbsp;&nbsp;</p>' +
              ' </div>' +
              ' <pre>' + resposta  +'</pre>' +
              '</td>' +
              '<td style="width:10px;">&nbsp;&nbsp;</td>' +
              '</tr>' + sLineBreak;
  end;
end;

function TServiceApiDocumento.GetDetalhes(AOcultar: Boolean; ATitulo, AValor: String): String;
// retorna dados do header e  body
begin
  Result := '<tr>' +
            '<td style="text-align: center; border-bottom: 1px solid #ddd;"><p>' + ATitulo + '</p></td> ' +
            '<td style="border-bottom: 1px solid #ddd;">' +
            //' <div class="linha" style="height:12px; margin: 6px 5px 0px 3px;">' +
            //'  <p style="font-color:#ccc; font-size:11px;">' + '' + '</p>' +
            //'  <p style="font-color:#ccc; font-size:11px;">' + '' + '&nbsp;&nbsp;</p>' +
            //' </div>' +
            ' <pre>' + AValor + '</pre>' +
            '</td>' +
            '<td style="width:10px;">&nbsp;&nbsp;</td>' +
            '</tr>' + sLineBreak;

  if AOcultar and (AValor = 'None') then
    Result := ''
  else
    FParamtersCount := FParamtersCount + 1;
end;

function TServiceApiDocumento.GetParametros(qry: TZQuery): String;
// retorna os parâmetros do entpoint
var
  param: TServiceApiParametros;
  qryParam: TZQuery;
  s: String;
begin
  s := '';
  param := TServiceApiParametros.Create(qry.FieldByName('idendpoint').AsInteger);
  qryParam := param.QueryLista('');

  if qryParam.RecordCount > 0 then begin
    // tabela de respostas
    s := '<table border="0" style="width:100%;">';

    qryParam.First;
    while not qryParam.EOF do begin
      s := s + '<tr style="background-color: #f1f3f5;">' +
               '<td style="width: 100px;"><div class="param1">' + qryParam.FieldByName('nome').AsString +'</div></td>' +
               '<td style="width: 100px;"><div class="param2">' + qryParam.FieldByName('tipo').AsString +'</div></td>' +
               '<td style="width: 100%;"><div class="param3">' + qryParam.FieldByName('descricao').AsString +'</div></td>' +
               '</tr>';
      qryParam.Next;
    end;

    s := s + '</table>';
  end else
    s := 'None';

  Result := '<tr>' +
            '<td style="text-align: center; border-bottom: 1px solid #ddd;"><p>Parâmetros</p></td> ' +
            '<td style="border-bottom: 1px solid #ddd;">' +
            ' <pre>' + s + '</pre></td>' +
            '<td style="width:10px;">&nbsp;&nbsp;</td>' +
            '</tr>' + sLineBreak;


  if (qry.FieldByName('ocultar_campos').AsInteger = 1) and (Result = 'None') then
    Result := ''
  else
    FParamtersCount := FParamtersCount + 1;

  qryParam.Close;
  FreeAndNil(qryParam);
  FreeAndNil(param);
end;

end.

