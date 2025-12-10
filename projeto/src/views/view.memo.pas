unit View.Memo;

// Edição ampliada de campos Memo

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons,
  ExtCtrls;

type

  { TfrmMemo }

  TfrmMemo = class(TForm)
    FMemoExtermo: TMemo;
    edtMemo: TMemo;
    panTop: TPanel;
    spbCancelar: TSpeedButton;
    spbConfirmar: TSpeedButton;
    procedure edtMemoClick(Sender: TObject);
    procedure edtMemoEnter(Sender: TObject);
    procedure edtMemoExit(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure spbCancelarClick(Sender: TObject);
    procedure spbConfirmarClick(Sender: TObject);
  private

  public
    property SetMemoField: TMemo read FMemoExtermo write FMemoExtermo;
  end;

var
  frmMemo: TfrmMemo;

implementation

uses
  Util.Config;

{$R *.lfm}

{ TfrmMemo }

procedure TfrmMemo.spbConfirmarClick(Sender: TObject);
begin
  FMemoExtermo.Text := edtMemo.Text;
  Close;
end;

procedure TfrmMemo.spbCancelarClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmMemo.FormShow(Sender: TObject);
begin
  edtMemo.Text := FMemoExtermo.Text;
  edtMemo.MaxLength := FMemoExtermo.MaxLength;
  edtMemo.SetFocus;
end;

procedure TfrmMemo.edtMemoClick(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmMemo.edtMemoEnter(Sender: TObject);
begin
  Configuracao.TextBox(Sender, True);
end;

procedure TfrmMemo.edtMemoExit(Sender: TObject);
begin
  Configuracao.TextBox(Sender, False);
end;

end.

