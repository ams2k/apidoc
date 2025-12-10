unit View.ResponseCodeHelp;

// Tela de informações dos codigos de retorno da Api Rest

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, StdCtrls;

type

  { TfrmResponseCode }

  TfrmResponseCode = class(TForm)
    Memo1: TMemo;
    Memo2: TMemo;
    Memo3: TMemo;
    Memo4: TMemo;
    Memo5: TMemo;
    PageControl1: TPageControl;
    TabSheetServerError: TTabSheet;
    TabSheetInformal: TTabSheet;
    TabSheetSuccess: TTabSheet;
    TabSheetRedirection: TTabSheet;
    TabSheetClientError: TTabSheet;
  private

  public

  end;

var
  frmResponseCode: TfrmResponseCode;

implementation

{$R *.lfm}

end.

