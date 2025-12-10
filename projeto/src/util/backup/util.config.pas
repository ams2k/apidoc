unit Util.Config;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, LCLIntf, Controls, StdCtrls, Graphics, FileUtil, Math, Grids, DBGrids ;

type

  TRowColor = (rcAzul, rcVerde, rcLaranja, rcDefault);

  { Configuracao }

  Configuracao = class
    private
      class function ReplaceStr(const S, Srch, Replace: string): string;
      class function IsCharWord(ch: char): boolean;
      class function IsCharHex(ch: char): boolean;
      class function LightenColor(AColor: TColor; Percent: Integer): TColor;
    public
      class procedure TextBox(var obj: TObject; b: Boolean);
      class procedure ComboBox_Select(var cbox: TComboBox; AValue: Integer);
      class function ComboBox_GetValue(var cbox: TComboBox): Integer;
      class function ComboBox_GetIndexByValue(cbox: TComboBox; AValue: Integer): Integer;
      class function CorSelecaoGrid: TColor;
      class function CorAlternadaGrid: TColor;
      class function GifAnimadoProcessando: String;
      class function FormataReal(numero: real): string;
      class function RealParaNumero(s: string; const dec: Integer = 2): real;
      class function NumeroParaReal(valor: real; const dec: Integer = 2; const bFormatoREAL: Boolean = True): String;
      class function RemoveFormatacao(s: string): string;
      class function HTMLColorToRGB(AHtmlColor: String): TColor;
      class procedure OnDBGridDrawColumnCell(var Sender: TObject;
            const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState;
            ASelectionGradient: Boolean; ARowColor: TRowColor);
      class procedure OnDBGridDrawColumnTitle(var Sender: TObject;
            const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState;
            ASelectionGradient: Boolean);
  end;


implementation

uses
  ComboBoxItemData;

{ TConfig }

class function Configuracao.CorSelecaoGrid: TColor;
// cor de seleção da linha na grid
begin
  Result := TColor($00D5FFFF); //amarelo
  Result := RGBToColor(255, 170, 0); //laranja
  Result := TColor($00EEE2D7); // azul claro
  Result := RGBToColor(57, 237, 213); // verde piscina
end;

class function Configuracao.CorAlternadaGrid: TColor;
// cor de alternação entre as linhas da grid (zebrado)
begin
  Result := TColor($00EEE2D7); // azul claro
end;

class function Configuracao.GifAnimadoProcessando: String;
// path do gif animado processando usado na tela view.lotomania_rateio
begin
  Result := ExtractFileDir(ParamStr(0)) + PathDelim + 'loading.gif';
end;

class function Configuracao.FormataReal(numero: real): string;
var sNum: string;
begin
   str(numero:0:2, sNum);
   sNum[length(sNum) - 2] := ',';

   if numero >= 1000 then
     Insert('.', sNum, length(sNum) - 5);
   if numero >= 1000000 then
     Insert('.', sNum, length(sNum) - 9);
   if numero >= 1000000000 then
     Insert('.', sNum, length(sNum) - 13);

   result := sNum;
end;

class function Configuracao.NumeroParaReal(valor: real; const dec: Integer = 2; const bFormatoREAL: Boolean = True): String;
// converte o número para o formato Real(String).
// Exemplo: 2406.93 --> 2.406,93
var
  vlr: string;
begin
  vlr := FloatToStrF(valor, ffCurrency, 999, dec );
  vlr := RemoveFormatacao(vlr);

  If (not bFormatoREAL) or (dec < 1) Then //'Não coloca "." separando as milhares
     vlr := ReplaceStr(vlr, '.', '');

  Result := vlr;
end;

class function Configuracao.RealParaNumero(s: string; const dec: Integer): real;
//Converte uma string em formato R$ em valor de ponto flutuante
var
  num  : String;
  valor: Real;
  erro : Integer;
  idiv : Float;
begin
  num   := s.Trim;
  valor := 0;
  erro  := 0;
  idiv  := Power(10, dec);  // 10^x

  If num = '' Then num := '0';

  // Exemplo: 1.235,99 --> 1235.99
  num := RemoveFormatacao(num);
  num := ReplaceStr(num, ',', 'p');
  num := ReplaceStr(num, '.', '');
  num := ReplaceStr(num, 'p', '.');

  // transforma em ponto número de flutuante
  Val(num, valor, erro);

  //valor := Round(valor * idiv) / idiv;
  valor := RoundTo(valor, -1 * dec);

  Result := valor;
end;

class function Configuracao.ReplaceStr(const S, Srch, Replace: string): string;
//Substitui um valor por outro dentro da string
var
  i: Integer;
  Source: string;
begin
  Source := S;
  Result := '';
  repeat
    i := Pos(UpperCase(Srch), UpperCase(Source));
    if i > 0 then begin
      Result := Result + Copy(Source, 1, i - 1) + Replace;
      Source := Copy(Source, i + Length(Srch), MaxInt);
    end
    else
      Result := Result + Source;
  until i <= 0;
end;

class function Configuracao.IsCharWord(ch: char): boolean;
// caracteres válidos
begin
  Result := ch in ['a'..'z', 'A'..'Z', '_', '0'..'9'];
end;

class function Configuracao.IsCharHex(ch: char): boolean;
// caracteres válidos
begin
  Result := ch in ['0'..'9', 'a'..'f', 'A'..'F'];
end;

class function Configuracao.LightenColor(AColor: TColor; Percent: Integer): TColor;
// retorna uma cor com um percentual da cor indicada em AColor
var
  R, G, B: Integer;
begin
  R := GetRValue(AColor);
  G := GetGValue(AColor);
  B := GetBValue(AColor);

  R := Round(R + (255 - R) * (Percent / 100));
  G := Round(G + (255 - G) * (Percent / 100));
  B := Round(B + (255 - B) * (Percent / 100));

  Result := RGB(R, G, B);
end;

class procedure Configuracao.TextBox(var obj: TObject; b: Boolean);
// muda a corde fundo do editbox/memoedit no Focus e Lost Focus
begin
  if b then begin
      if obj Is TEdit then (obj As Tedit).Color := TColor($00D5FFFF);
      if obj Is TMemo then (obj As TMemo).Color := TColor($00D5FFFF);
      if obj Is TEdit then (obj As Tedit).SelLength := 0;
      if obj Is TMemo then (obj As TMemo).SelLength := 0;
  end else begin
    if obj Is TEdit then (obj As TEdit).Color := clWhite;
    if obj Is TMemo then (obj As TMemo).Color := clWhite;
  end;
end;

class procedure Configuracao.ComboBox_Select(var cbox: TComboBox; AValue: Integer);
// Seleciona o item na combobox conforme o AValue/ID indicado
var
  i: Integer;
begin
  for i := 0 to cbox.Items.Count -1 do begin
    if TComboBoxItemData( cbox.Items.Objects[i] ).Value = AValue then begin
      cbox.ItemIndex := i;
      Break;
    end;
  end;
end;

class function Configuracao.ComboBox_GetValue(var cbox: TComboBox): Integer;
// Retorna o Value/ID do item selecionado na combobox
begin
  Result := 0;

  if cbox.Items.Count > 0 then begin
     try
       Result := TComboBoxItemData( cbox.Items.Objects[ cbox.ItemIndex ] ).Value;
     except
     end;
  end;
end;

class function Configuracao.ComboBox_GetIndexByValue(cbox: TComboBox; AValue: Integer): Integer;
// Retorna o indice do item conforme o AValue/ID a ser pesquisado
var
  i: Integer;
begin
  Result := -1;

  try
    for i := 0 to cbox.Items.Count -1 do
      if TComboBoxItemData( cbox.Items.Objects[ i ] ).Value = AValue then begin
         Result := i;
         Break;
      end;
  except
  end;

end;

class function Configuracao.RemoveFormatacao(s: string): string;
// remove a formatação ficando penas [-.,0123456789]
var
  c: Char;
begin
  Result := '';

  for c in s do begin
     if c in ['0'..'9', '-',',', '.'] then begin // 'A'..'Z'
       AppendStr(Result, c);
     end;
  end;
end;

class function Configuracao.HTMLColorToRGB(AHtmlColor: String): TColor;
// converte a cor no formato #00aaff para
//
// https://wiki.freepascal.org/Colors
//
var
  N1, N2, N3: integer;
  i, iLen: integer;
begin
  Result := clWhite;

  if (AHtmlColor <> '') and (AHtmlColor[1] = '#') then Delete(AHtmlColor, 1, 1);
  if (AHtmlColor = '') then exit;

  //delete after first nonword char
  i := 1;
  while (i <= Length(AHtmlColor)) and IsCharWord(AHtmlColor[i]) do Inc(i);
  Delete(AHtmlColor, i, Maxint);

  //permitido apenas #rgb (#ccc), #rrggbb (#efefef)
  iLen := Length(AHtmlColor);
  if (iLen <> 3) and (iLen <> 6) then exit;

  for i := 1 to iLen do
    if not IsCharHex(AHtmlColor[i]) then exit;

  if iLen = 6 then begin
    // #AABBCC
    N1 := StrToInt('$' + Copy(AHtmlColor, 1, 2));
    N2 := StrToInt('$' + Copy(AHtmlColor, 3, 2));
    N3 := StrToInt('$' + Copy(AHtmlColor, 5, 2));
  end else begin
    // #ABC
    N1 := StrToInt('$' + AHtmlColor[1] + AHtmlColor[1]);
    N2 := StrToInt('$' + AHtmlColor[2] + AHtmlColor[2]);
    N3 := StrToInt('$' + AHtmlColor[3] + AHtmlColor[3]);
  end;

  Result := RGBToColor(N1, N2, N3);
end;

class procedure Configuracao.OnDBGridDrawColumnCell(var Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState;
  ASelectionGradient: Boolean; ARowColor: TRowColor);
// Cria gradiente de fundo das célula de dados da linha selecionada na grid
var
  Grid: TDBGrid;
  Color1, Color2: TColor;
  isSelected, hasFocus: Boolean;
begin
  Grid := Sender as TDBGrid;
  isSelected := gdSelected in State;
  hasFocus   := Grid.Focused;

  if isSelected and Column.Visible then begin

    if ARowColor = rcAzul then begin
      // azul
      Color1 := RGBToColor(30, 60,180);
      Color2 := RGBToColor(180, 200,255);
    end else if ARowColor = rcVerde then begin
      // verde
      Color1 := RGBToColor(111, 255, 135);
      Color2 := RGBToColor(199, 252, 212);
    end else if ARowColor = rcLaranja then begin
      // laranja
      Color1 := RGBToColor(255, 199, 110);
      Color2 := RGBToColor(243, 255, 189);
    end else begin
      // (Defaul) - laranja
      Color1 := RGBToColor(255, 199, 110);
      Color2 := RGBToColor(243, 255, 189);
    end;

    // Linha selecionada sem foco → cinza degradê
    if not hasFocus then begin
      // Cinza escuro → cinza claro
      Color1 := RGBToColor(180, 180, 180);
      Color2 := RGBToColor(230, 230, 230);
    end;

    //Color1 := clBtnFace;
    //Color2 := LightenColor(Color1, 80);

    // Desenha o gradiente
    if not ASelectionGradient then Color2 := Color1;
    Grid.Canvas.GradientFill(Rect, Color1, Color2, gdVertical);

    // Texto branco em negrito para contraste
    if hasFocus then begin
      Grid.Canvas.Font.Color := clBlue;
      Grid.Canvas.Font.Style := []; //  [fsBold]
    end;

    // Desenha o texto da célula de dados
    Grid.Canvas.TextRect(Rect, Rect.Left + 4, Rect.Top + 2, Column.Field.AsString);
  end;
end;

class procedure Configuracao.OnDBGridDrawColumnTitle(var Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState;
  ASelectionGradient: Boolean);
// Cria gradiente de fundo das célula do cabeçalho
var
  Grid: TDBGrid;
  Color1, Color2: TColor;
begin
  if ASelectionGradient and Column.Visible then begin
    Grid   := Sender as TDBGrid;
    Color1 := Column.Title.Color; // clBtnFace; // Cor inicial do gradiente - use 10% em Color2
    Color2 := LightenColor(Color1, 60); // Cor final do gradiente (xx% mais clara)

    // Desenha o gradiente
    Grid.Canvas.GradientFill(Rect, Color1, Color2, gdVertical);

    // Desenha o texto do cabeçalho
    //Grid.Canvas.Font.Color := clWhite;
    //Grid.Canvas.Font.Style := [fsBold];
    Grid.Canvas.TextRect(Rect, Rect.Left + 4, Rect.Top + 2, Column.Title.Caption);
  end;
end;

end.

