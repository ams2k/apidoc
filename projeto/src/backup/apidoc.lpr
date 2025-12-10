program apidoc;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  {$IFDEF HASAMIGA}
  athreads,
  {$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms, lazcontrols, zcomponent, dm.bancodados, View.Main, View.ApiInfo,
  view.apilista, Util.Config, ComboBoxItemData, View.ApiEndPoints, 
  View.ApiRotas, View.Memo, View.ResponseCodeHelp, Service.ApiResponses, 
  View.ApiResponses, View.ApiParametros, Service.ApiParametros, View.Splash
  { you can add units after this };

{$R *.res}

begin
  RequireDerivedFormResource := True;
  Application.Title := 'Criador de documentação de API';
  Application.Scaled := True;
  Application.Initialize;
  Application.CreateForm(TDMBancoDados, ServidorDB);
  Application.CreateForm(TfrmMain, frmMain);
  Application.CreateForm(TfrmSplash, frmSplash);
  Application.Run;
end.

