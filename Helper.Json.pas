unit Helper.Json;

{
  uJsonHelper - Biblioteca auxiliar para manipulação de JSON em Delphi
  Utiliza System.JSON com gerenciamento seguro de memória.

  Principais classes:
    TJsonBuilder      - Criação fluente de objetos JSON
    TJsonArrayBuilder - Criação fluente de arrays JSON
    TJsonReader       - Leitura facilitada de estruturas JSON complexas

  Autor: WLL Sistemas
  Versão: 2.0.0

  Exemplo básico:
    var Json := TJsonBuilder.Create;
    try
      Json
        .Add('nome', 'Produto')
        .Add('preco', 29.90)
        .AddNull('obs')
        .BeginObject('fornecedor')
          .Add('razao', 'Empresa X')
          .Add('cnpj', '12345678000199')
        .EndObject
        .BeginArray('tags')
          .Add('eletrônico')
          .Add('importado')
        .EndArray
        .BeginArray('itens')
          .BeginObject
            .Add('ncm', '84713012')
            .Add('cfop', 5102)
          .EndObject
          .BeginObject
            .Add('ncm', '94036000')
            .Add('cfop', 5405)
          .EndObject
        .EndArray;

      ShowMessage(Json.ToJsonString);
      ShowMessage(Json.ToPrettyString);
    finally
      Json.Free;
    end;
}

interface

uses
  System.SysUtils, System.JSON, system.Classes;

type
  // Tipo para conversão de string em valor tipado
  TJsonValueType = (jtString, jtInteger, jtInt64, jtFloat, jtBoolean);

  TJsonBuilder = class;
  TJsonArrayBuilder = class;

  // Callbacks para construção via procedure
  TJsonObjectProc = reference to procedure(Obj: TJsonBuilder);
  TJsonArrayProc  = reference to procedure(Arr: TJsonArrayBuilder);

  { TJsonBuilder - Criação e edição de objetos JSON }
  TJsonBuilder = class
  private
    FJsonObject: TJSONObject;
    FOwnsObject: Boolean;
    FParentObject: TJsonBuilder;
    FParentArray: TJsonArrayBuilder;
    function GetJsonObject: TJSONObject;
  public
    constructor Create; overload;
    constructor Create(AJsonObject: TJSONObject; AOwnsObject: Boolean = False); overload;
    destructor Destroy; override;

    // --- Adição de chaves simples (retorna Self para encadeamento) ---
    function Add(const AKey: string; const AValue: string): TJsonBuilder; overload;
    function Add(const AKey: string; const AValue: string; AType: TJsonValueType): TJsonBuilder; overload;
    function Add(const AKey: string; AValue: Integer): TJsonBuilder; overload;
    function Add(const AKey: string; AValue: Int64): TJsonBuilder; overload;
    function Add(const AKey: string; AValue: Double): TJsonBuilder; overload;
    function Add(const AKey: string; AValue: Boolean): TJsonBuilder; overload;
    function AddNull(const AKey: string): TJsonBuilder;

    // --- Sub-objeto: retorna sub-builder, EndObject volta ao pai ---
    function BeginObject(const AKey: string): TJsonBuilder;
    function EndObject: TJsonBuilder;
    function EndObjectToArray: TJsonArrayBuilder;

    // --- Sub-objeto via callback (autogerencia memória do sub-builder) ---
    function AddObject(const AKey: string; AProc: TJsonObjectProc): TJsonBuilder;

    // --- Sub-array: retorna array builder, EndArray volta ao pai ---
    function BeginArray(const AKey: string): TJsonArrayBuilder;

    // --- Sub-array via callback ---
    function AddArray(const AKey: string; AProc: TJsonArrayProc): TJsonBuilder;

    // --- Adição direta de objetos/arrays prontos (clona internamente) ---
    function AddRawObject(const AKey: string; AJsonObject: TJSONObject): TJsonBuilder;
    function AddRawArray(const AKey: string; AJsonArray: TJSONArray): TJsonBuilder;

    // --- Edição de chaves existentes ---
    function SetValue(const AKey: string; const AValue: string): TJsonBuilder; overload;
    function SetValue(const AKey: string; AValue: Integer): TJsonBuilder; overload;
    function SetValue(const AKey: string; AValue: Int64): TJsonBuilder; overload;
    function SetValue(const AKey: string; AValue: Double): TJsonBuilder; overload;
    function SetValue(const AKey: string; AValue: Boolean): TJsonBuilder; overload;
    function SetNull(const AKey: string): TJsonBuilder;

    // --- Remoção ---
    function Remove(const AKey: string): TJsonBuilder;

    // --- Verificação ---
    function Contains(const AKey: string): Boolean;
    function Count: Integer;
    function IsNull(const AKey: string): Boolean;
    function Keys: TArray<string>;

    // --- Exportação ---
    function ToJsonString: string;
    function ToPrettyString(AIndent: Integer = 2): string;
    function AsJson: string;
    function AsPretty(AIndent: Integer = 2): string;
    function Clone: TJSONObject;

    property JsonObject: TJSONObject read GetJsonObject;
  end;

  { TJsonArrayBuilder - Criação de arrays JSON }
  TJsonArrayBuilder = class
  private
    FJsonArray: TJSONArray;
    FOwnsArray: Boolean;
    FParentObject: TJsonBuilder;
    FParentArray: TJsonArrayBuilder;
    function GetJsonArray: TJSONArray;
  public
    constructor Create; overload;
    constructor Create(AJsonArray: TJSONArray; AOwnsArray: Boolean = False); overload;
    destructor Destroy; override;

    // --- Adição de elementos simples ---
    function Add(const AValue: string): TJsonArrayBuilder; overload;
    function Add(const AValue: string; AType: TJsonValueType): TJsonArrayBuilder; overload;
    function Add(AValue: Integer): TJsonArrayBuilder; overload;
    function Add(AValue: Int64): TJsonArrayBuilder; overload;
    function Add(AValue: Double): TJsonArrayBuilder; overload;
    function Add(AValue: Boolean): TJsonArrayBuilder; overload;
    function AddNull: TJsonArrayBuilder;

    // --- Sub-objeto dentro do array ---
    function BeginObject: TJsonBuilder;

    // --- Sub-objeto dentro do array via callback ---
    function AddObject(AProc: TJsonObjectProc): TJsonArrayBuilder;

    // --- Sub-array dentro do array ---
    function BeginArray: TJsonArrayBuilder;

    // --- Sub-array dentro do array via callback ---
    function AddArray(AProc: TJsonArrayProc): TJsonArrayBuilder;

    // --- Volta ao pai ---
    function EndArray: TJsonBuilder;
    function EndArrayToArray: TJsonArrayBuilder;

    // --- Adição direta ---
    function AddRawObject(AJsonObject: TJSONObject): TJsonArrayBuilder;

    // --- Acesso ---
    function Count: Integer;

    // --- Exportação ---
    function ToJsonString: string;
    function ToPrettyString(AIndent: Integer = 2): string;
    function AsJson: string;
    function AsPretty(AIndent: Integer = 2): string;

    property JsonArray: TJSONArray read GetJsonArray;
  end;

  { TJsonReader - Leitura e navegação em JSON complexo }
  TJsonReader = class
  private
    FRoot: TJSONValue;
    FOwnsRoot: Boolean;
  public
    constructor Create(const AJsonString: string); overload;
    constructor Create(AJsonValue: TJSONValue; AOwnsValue: Boolean = False); overload;
    destructor Destroy; override;

    class function TryParse(const AJsonString: string; out AReader: TJsonReader): Boolean;

    // --- Leitura por path (dot-notation: "cliente.endereco.cidade", arrays: "itens[0].ncm") ---
    function ValueAt(const APath: string): TJSONValue;
    function StringAt(const APath: string; const ADefault: string = ''): string;
    function IntAt(const APath: string; ADefault: Integer = 0): Integer;
    function Int64At(const APath: string; ADefault: Int64 = 0): Int64;
    function FloatAt(const APath: string; ADefault: Double = 0): Double;
    function BoolAt(const APath: string; ADefault: Boolean = False): Boolean;
    function IsNullAt(const APath: string): Boolean;
    function ExistsAt(const APath: string): Boolean;

    // --- Navegação em sub-objetos (caller deve dar Free no Reader retornado) ---
    function ObjectAt(const APath: string): TJsonReader;
    function ArrayAt(const APath: string): TJSONArray;

    // --- Iteração em arrays ---
    function ArrayCount(const APath: string): Integer;
    function ArrayItemAt(const APath: string; AIndex: Integer): TJSONValue;
    function ArrayStringAt(const APath: string; AIndex: Integer; const ADefault: string = ''): string;
    function ArrayObjectAt(const APath: string; AIndex: Integer): TJsonReader;

    // --- Iteração com callback ---
    procedure ForEachInArray(const APath: string; ACallback: TProc<Integer, TJSONValue>);
    procedure ForEachObjectInArray(const APath: string; ACallback: TProc<Integer, TJsonReader>);

    // --- Chaves ---
    function KeysAt(const APath: string = ''): TArray<string>;

    // --- Exportação ---
    function ToJsonString: string;
    function ToPrettyString(AIndent: Integer = 2): string;
    function AsJson: string;
    function AsPretty(AIndent: Integer = 2): string;

    property Root: TJSONValue read FRoot;
  end;

  { Funções utilitárias }
  function JsonPrettyPrint(AValue: TJSONValue; AIndent: Integer = 2): string;
  function JsonFromString(const AJsonString: string): TJSONValue;

implementation

{ ============================================================================ }
{ Funções utilitárias                                                          }
{ ============================================================================ }

function JsonPrettyPrint(AValue: TJSONValue; AIndent: Integer): string;

  function IndentStr(ALevel: Integer): string;
  begin
    Result := StringOfChar(' ', ALevel * AIndent);
  end;

  function FormatValue(AVal: TJSONValue; ALevel: Integer): string;
  var
    Pair: TJSONPair;
    I: Integer;
    Obj: TJSONObject;
    Arr: TJSONArray;
  begin
    if AVal = nil then
      Exit('null');

    if AVal is TJSONObject then
    begin
      Obj := TJSONObject(AVal);
      if Obj.Count = 0 then
        Exit('{}');
      Result := '{' + sLineBreak;
      for I := 0 to Obj.Count - 1 do
      begin
        Pair := Obj.Pairs[I];
        Result := Result + IndentStr(ALevel + 1) + '"' + Pair.JsonString.Value + '": '
                  + FormatValue(Pair.JsonValue, ALevel + 1);
        if I < Obj.Count - 1 then
          Result := Result + ',';
        Result := Result + sLineBreak;
      end;
      Result := Result + IndentStr(ALevel) + '}';
    end
    else if AVal is TJSONArray then
    begin
      Arr := TJSONArray(AVal);
      if Arr.Count = 0 then
        Exit('[]');
      Result := '[' + sLineBreak;
      for I := 0 to Arr.Count - 1 do
      begin
        Result := Result + IndentStr(ALevel + 1) + FormatValue(Arr.Items[I], ALevel + 1);
        if I < Arr.Count - 1 then
          Result := Result + ',';
        Result := Result + sLineBreak;
      end;
      Result := Result + IndentStr(ALevel) + ']';
    end
    else
      Result := AVal.ToJSON;
  end;

begin
  if AValue = nil then
    Exit('null');
  Result := FormatValue(AValue, 0);
end;

function JsonFromString(const AJsonString: string): TJSONValue;
begin
  Result := TJSONObject.ParseJSONValue(AJsonString);
  if Result = nil then
    raise EArgumentException.Create('JSON inválido: não foi possível fazer o parse.');
end;

{ ============================================================================ }
{ TJsonBuilder                                                                 }
{ ============================================================================ }

constructor TJsonBuilder.Create;
begin
  inherited Create;
  FJsonObject := TJSONObject.Create;
  FOwnsObject := True;
  FParentObject := nil;
  FParentArray := nil;
end;

constructor TJsonBuilder.Create(AJsonObject: TJSONObject; AOwnsObject: Boolean);
begin
  inherited Create;
  if AJsonObject = nil then
    raise EArgumentNilException.Create('AJsonObject não pode ser nil.');
  FJsonObject := AJsonObject;
  FOwnsObject := AOwnsObject;
  FParentObject := nil;
  FParentArray := nil;
end;

destructor TJsonBuilder.Destroy;
begin
  if FOwnsObject then
    FJsonObject.Free;
  inherited;
end;

function TJsonBuilder.GetJsonObject: TJSONObject;
begin
  Result := FJsonObject;
end;

{ --- Adição simples --- }

function TJsonBuilder.Add(const AKey: string; const AValue: string): TJsonBuilder;
begin
  FJsonObject.AddPair(AKey, AValue);
  Result := Self;
end;

function TJsonBuilder.Add(const AKey: string; const AValue: string; AType: TJsonValueType): TJsonBuilder;
begin
  case AType of
    jtString:  FJsonObject.AddPair(AKey, AValue);
    jtInteger: FJsonObject.AddPair(AKey, TJSONNumber.Create(StrToInt(AValue)));
    jtInt64:   FJsonObject.AddPair(AKey, TJSONNumber.Create(StrToInt64(AValue)));
    jtFloat:   FJsonObject.AddPair(AKey, TJSONNumber.Create(StrToFloat(AValue)));
    jtBoolean: FJsonObject.AddPair(AKey, TJSONBool.Create(StrToBool(AValue)));
  end;
  Result := Self;
end;

function TJsonBuilder.Add(const AKey: string; AValue: Integer): TJsonBuilder;
begin
  FJsonObject.AddPair(AKey, TJSONNumber.Create(AValue));
  Result := Self;
end;

function TJsonBuilder.Add(const AKey: string; AValue: Int64): TJsonBuilder;
begin
  FJsonObject.AddPair(AKey, TJSONNumber.Create(AValue));
  Result := Self;
end;

function TJsonBuilder.Add(const AKey: string; AValue: Double): TJsonBuilder;
begin
  FJsonObject.AddPair(AKey, TJSONNumber.Create(AValue));
  Result := Self;
end;

function TJsonBuilder.Add(const AKey: string; AValue: Boolean): TJsonBuilder;
begin
  FJsonObject.AddPair(AKey, TJSONBool.Create(AValue));
  Result := Self;
end;

function TJsonBuilder.AddNull(const AKey: string): TJsonBuilder;
begin
  FJsonObject.AddPair(AKey, TJSONNull.Create);
  Result := Self;
end;

{ --- Sub-objeto --- }

function TJsonBuilder.BeginObject(const AKey: string): TJsonBuilder;
var
  SubObj: TJSONObject;
begin
  SubObj := TJSONObject.Create;
  FJsonObject.AddPair(AKey, SubObj);

  Result := TJsonBuilder.Create(SubObj, False);
  Result.FParentObject := Self;
end;

function TJsonBuilder.EndObject: TJsonBuilder;
begin
  if FParentObject <> nil then
  begin
    Result := FParentObject;
    FParentObject := nil;
    Self.Free;
  end
  else if FParentArray <> nil then
    raise EInvalidOperation.Create(
      'Objeto criado dentro de array: use EndObjectToArray em vez de EndObject.')
  else
    raise EInvalidOperation.Create('EndObject chamado sem BeginObject correspondente.');
end;

function TJsonBuilder.EndObjectToArray: TJsonArrayBuilder;
begin
  if FParentArray <> nil then
  begin
    Result := FParentArray;
    FParentArray := nil;
    Self.Free;
  end
  else if FParentObject <> nil then
    raise EInvalidOperation.Create(
      'Objeto criado dentro de objeto: use EndObject em vez de EndObjectToArray.')
  else
    raise EInvalidOperation.Create('EndObjectToArray chamado sem BeginObject correspondente.');
end;

{ --- Sub-objeto via callback --- }

function TJsonBuilder.AddObject(const AKey: string; AProc: TJsonObjectProc): TJsonBuilder;
var
  SubObj: TJSONObject;
  SubBuilder: TJsonBuilder;
begin
  SubObj := TJSONObject.Create;
  SubBuilder := TJsonBuilder.Create(SubObj, False);
  try
    AProc(SubBuilder);
  finally
    SubBuilder.Free;
  end;
  FJsonObject.AddPair(AKey, SubObj);
  Result := Self;
end;

{ --- Sub-array --- }

function TJsonBuilder.BeginArray(const AKey: string): TJsonArrayBuilder;
var
  SubArr: TJSONArray;
begin
  SubArr := TJSONArray.Create;
  FJsonObject.AddPair(AKey, SubArr);

  Result := TJsonArrayBuilder.Create(SubArr, False);
  Result.FParentObject := Self;
end;

{ --- Sub-array via callback --- }

function TJsonBuilder.AddArray(const AKey: string; AProc: TJsonArrayProc): TJsonBuilder;
var
  SubArr: TJSONArray;
  ArrBuilder: TJsonArrayBuilder;
begin
  SubArr := TJSONArray.Create;
  ArrBuilder := TJsonArrayBuilder.Create(SubArr, False);
  try
    AProc(ArrBuilder);
  finally
    ArrBuilder.Free;
  end;
  FJsonObject.AddPair(AKey, SubArr);
  Result := Self;
end;

{ --- Adição direta --- }

function TJsonBuilder.AddRawObject(const AKey: string; AJsonObject: TJSONObject): TJsonBuilder;
var
  Cloned: TJSONObject;
begin
  Cloned := TJSONObject(TJSONObject.ParseJSONValue(AJsonObject.ToJSON));
  FJsonObject.AddPair(AKey, Cloned);
  Result := Self;
end;

function TJsonBuilder.AddRawArray(const AKey: string; AJsonArray: TJSONArray): TJsonBuilder;
var
  Cloned: TJSONArray;
begin
  Cloned := TJSONArray(TJSONObject.ParseJSONValue(AJsonArray.ToJSON));
  FJsonObject.AddPair(AKey, Cloned);
  Result := Self;
end;

{ --- Edição --- }

function TJsonBuilder.SetValue(const AKey: string; const AValue: string): TJsonBuilder;
begin
  Remove(AKey);
  Result := Add(AKey, AValue);
end;

function TJsonBuilder.SetValue(const AKey: string; AValue: Integer): TJsonBuilder;
begin
  Remove(AKey);
  Result := Add(AKey, AValue);
end;

function TJsonBuilder.SetValue(const AKey: string; AValue: Int64): TJsonBuilder;
begin
  Remove(AKey);
  Result := Add(AKey, AValue);
end;

function TJsonBuilder.SetValue(const AKey: string; AValue: Double): TJsonBuilder;
begin
  Remove(AKey);
  Result := Add(AKey, AValue);
end;

function TJsonBuilder.SetValue(const AKey: string; AValue: Boolean): TJsonBuilder;
begin
  Remove(AKey);
  Result := Add(AKey, AValue);
end;

function TJsonBuilder.SetNull(const AKey: string): TJsonBuilder;
begin
  Remove(AKey);
  Result := AddNull(AKey);
end;

{ --- Remoção --- }

function TJsonBuilder.Remove(const AKey: string): TJsonBuilder;
var
  Pair: TJSONPair;
begin
  Pair := FJsonObject.RemovePair(AKey);
  Pair.Free;
  Result := Self;
end;

{ --- Verificação --- }

function TJsonBuilder.Contains(const AKey: string): Boolean;
begin
  Result := FJsonObject.GetValue(AKey) <> nil;
end;

function TJsonBuilder.Count: Integer;
begin
  Result := FJsonObject.Count;
end;

function TJsonBuilder.IsNull(const AKey: string): Boolean;
var
  Val: TJSONValue;
begin
  Val := FJsonObject.GetValue(AKey);
  Result := (Val = nil) or (Val is TJSONNull);
end;

function TJsonBuilder.Keys: TArray<string>;
var
  I: Integer;
begin
  SetLength(Result, FJsonObject.Count);
  for I := 0 to FJsonObject.Count - 1 do
    Result[I] := FJsonObject.Pairs[I].JsonString.Value;
end;

{ --- Exportação --- }

function TJsonBuilder.ToJsonString: string;
begin
  Result := FJsonObject.ToJSON;
end;

function TJsonBuilder.ToPrettyString(AIndent: Integer): string;
begin
  Result := JsonPrettyPrint(FJsonObject, AIndent);
end;

function TJsonBuilder.AsJson: string;
begin
  try
    Result := FJsonObject.ToJSON;
  finally
    Self.Free;
  end;
end;

function TJsonBuilder.AsPretty(AIndent: Integer): string;
begin
  try
    Result := JsonPrettyPrint(FJsonObject, AIndent);
  finally
    Self.Free;
  end;
end;

function TJsonBuilder.Clone: TJSONObject;
begin
  Result := TJSONObject(TJSONObject.ParseJSONValue(FJsonObject.ToJSON));
end;

{ ============================================================================ }
{ TJsonArrayBuilder                                                            }
{ ============================================================================ }

constructor TJsonArrayBuilder.Create;
begin
  inherited Create;
  FJsonArray := TJSONArray.Create;
  FOwnsArray := True;
  FParentObject := nil;
  FParentArray := nil;
end;

constructor TJsonArrayBuilder.Create(AJsonArray: TJSONArray; AOwnsArray: Boolean);
begin
  inherited Create;
  if AJsonArray = nil then
    raise EArgumentNilException.Create('AJsonArray não pode ser nil.');
  FJsonArray := AJsonArray;
  FOwnsArray := AOwnsArray;
  FParentObject := nil;
  FParentArray := nil;
end;

destructor TJsonArrayBuilder.Destroy;
begin
  if FOwnsArray then
    FJsonArray.Free;
  inherited;
end;

function TJsonArrayBuilder.GetJsonArray: TJSONArray;
begin
  Result := FJsonArray;
end;

{ --- Adição simples --- }

function TJsonArrayBuilder.Add(const AValue: string): TJsonArrayBuilder;
begin
  FJsonArray.Add(AValue);
  Result := Self;
end;

function TJsonArrayBuilder.Add(const AValue: string; AType: TJsonValueType): TJsonArrayBuilder;
begin
  case AType of
    jtString:  FJsonArray.Add(AValue);
    jtInteger: FJsonArray.Add(StrToInt(AValue));
    jtInt64:   FJsonArray.Add(StrToInt64(AValue));
    jtFloat:   FJsonArray.AddElement(TJSONNumber.Create(StrToFloat(AValue)));
    jtBoolean: FJsonArray.AddElement(TJSONBool.Create(StrToBool(AValue)));
  end;
  Result := Self;
end;

function TJsonArrayBuilder.Add(AValue: Integer): TJsonArrayBuilder;
begin
  FJsonArray.Add(AValue);
  Result := Self;
end;

function TJsonArrayBuilder.Add(AValue: Int64): TJsonArrayBuilder;
begin
  FJsonArray.Add(AValue);
  Result := Self;
end;

function TJsonArrayBuilder.Add(AValue: Double): TJsonArrayBuilder;
begin
  FJsonArray.Add(AValue);
  Result := Self;
end;

function TJsonArrayBuilder.Add(AValue: Boolean): TJsonArrayBuilder;
begin
  FJsonArray.AddElement(TJSONBool.Create(AValue));
  Result := Self;
end;

function TJsonArrayBuilder.AddNull: TJsonArrayBuilder;
begin
  FJsonArray.AddElement(TJSONNull.Create);
  Result := Self;
end;

{ --- Sub-objeto dentro do array --- }

function TJsonArrayBuilder.BeginObject: TJsonBuilder;
var
  SubObj: TJSONObject;
begin
  SubObj := TJSONObject.Create;
  FJsonArray.AddElement(SubObj);

  Result := TJsonBuilder.Create(SubObj, False);
  Result.FParentArray := Self;
end;

{ --- Sub-objeto dentro do array via callback --- }

function TJsonArrayBuilder.AddObject(AProc: TJsonObjectProc): TJsonArrayBuilder;
var
  SubObj: TJSONObject;
  SubBuilder: TJsonBuilder;
begin
  SubObj := TJSONObject.Create;
  SubBuilder := TJsonBuilder.Create(SubObj, False);
  try
    AProc(SubBuilder);
  finally
    SubBuilder.Free;
  end;
  FJsonArray.AddElement(SubObj);
  Result := Self;
end;

{ --- Sub-array dentro do array --- }

function TJsonArrayBuilder.BeginArray: TJsonArrayBuilder;
var
  SubArr: TJSONArray;
begin
  SubArr := TJSONArray.Create;
  FJsonArray.AddElement(SubArr);

  Result := TJsonArrayBuilder.Create(SubArr, False);
  Result.FParentArray := Self;
end;

{ --- Sub-array dentro do array via callback --- }

function TJsonArrayBuilder.AddArray(AProc: TJsonArrayProc): TJsonArrayBuilder;
var
  SubArr: TJSONArray;
  ArrBuilder: TJsonArrayBuilder;
begin
  SubArr := TJSONArray.Create;
  ArrBuilder := TJsonArrayBuilder.Create(SubArr, False);
  try
    AProc(ArrBuilder);
  finally
    ArrBuilder.Free;
  end;
  FJsonArray.AddElement(SubArr);
  Result := Self;
end;

{ --- Volta ao pai --- }

function TJsonArrayBuilder.EndArray: TJsonBuilder;
begin
  if FParentObject <> nil then
  begin
    Result := FParentObject;
    FParentObject := nil;
    Self.Free;
  end
  else
    raise EInvalidOperation.Create(
      'EndArray: pai não é um objeto. Use EndArrayToArray para arrays aninhados.');
end;

function TJsonArrayBuilder.EndArrayToArray: TJsonArrayBuilder;
begin
  if FParentArray <> nil then
  begin
    Result := FParentArray;
    FParentArray := nil;
    Self.Free;
  end
  else
    raise EInvalidOperation.Create('EndArrayToArray chamado sem array pai.');
end;

{ --- Adição direta --- }

function TJsonArrayBuilder.AddRawObject(AJsonObject: TJSONObject): TJsonArrayBuilder;
var
  Cloned: TJSONObject;
begin
  Cloned := TJSONObject(TJSONObject.ParseJSONValue(AJsonObject.ToJSON));
  FJsonArray.AddElement(Cloned);
  Result := Self;
end;

function TJsonArrayBuilder.Count: Integer;
begin
  Result := FJsonArray.Count;
end;

function TJsonArrayBuilder.ToJsonString: string;
begin
  Result := FJsonArray.ToJSON;
end;

function TJsonArrayBuilder.ToPrettyString(AIndent: Integer): string;
begin
  Result := JsonPrettyPrint(FJsonArray, AIndent);
end;

function TJsonArrayBuilder.AsJson: string;
begin
  try
    Result := FJsonArray.ToJSON;
  finally
    Self.Free;
  end;
end;

function TJsonArrayBuilder.AsPretty(AIndent: Integer): string;
begin
  try
    Result := JsonPrettyPrint(FJsonArray, AIndent);
  finally
    Self.Free;
  end;
end;

{ ============================================================================ }
{ TJsonReader                                                                  }
{ ============================================================================ }

constructor TJsonReader.Create(const AJsonString: string);
begin
  inherited Create;
  FRoot := TJSONObject.ParseJSONValue(AJsonString);
  if FRoot = nil then
    raise EArgumentException.Create('JSON inválido: não foi possível fazer o parse.');
  FOwnsRoot := True;
end;

constructor TJsonReader.Create(AJsonValue: TJSONValue; AOwnsValue: Boolean);
begin
  inherited Create;
  if AJsonValue = nil then
    raise EArgumentNilException.Create('AJsonValue não pode ser nil.');
  FRoot := AJsonValue;
  FOwnsRoot := AOwnsValue;
end;

destructor TJsonReader.Destroy;
begin
  if FOwnsRoot then
    FRoot.Free;
  inherited;
end;

class function TJsonReader.TryParse(const AJsonString: string; out AReader: TJsonReader): Boolean;
var
  Val: TJSONValue;
begin
  AReader := nil;
  Val := TJSONObject.ParseJSONValue(AJsonString);
  Result := Val <> nil;
  if Result then
    AReader := TJsonReader.Create(Val, True);
end;

{ --- Navegação por path --- }

function TJsonReader.ValueAt(const APath: string): TJSONValue;
var
  Parts: TArray<string>;
  Current: TJSONValue;
  I, Idx: Integer;
  Part, Key, IdxStr: string;
  BracketPos: Integer;
  Obj: TJSONObject;
  Arr: TJSONArray;
begin
  if APath = '' then
    Exit(FRoot);

  Parts := APath.Split(['.']);
  Current := FRoot;

  for I := 0 to High(Parts) do
  begin
    if Current = nil then
      Exit(nil);

    Part := Parts[I];

    if Part.Contains('[') then
    begin
      BracketPos := Pos('[', Part);
      Key := Copy(Part, 1, BracketPos - 1);
      IdxStr := Copy(Part, BracketPos + 1, Length(Part) - BracketPos - 1);

      if (Key <> '') and (Current is TJSONObject) then
      begin
        Obj := TJSONObject(Current);
        Current := Obj.GetValue(Key);
        if Current = nil then
          Exit(nil);
      end;

      if (Current is TJSONArray) and TryStrToInt(IdxStr, Idx) then
      begin
        Arr := TJSONArray(Current);
        if (Idx >= 0) and (Idx < Arr.Count) then
          Current := Arr.Items[Idx]
        else
          Exit(nil);
      end
      else
        Exit(nil);
    end
    else if Current is TJSONObject then
    begin
      Obj := TJSONObject(Current);
      Current := Obj.GetValue(Part);
    end
    else
      Exit(nil);
  end;

  Result := Current;
end;

function TJsonReader.StringAt(const APath: string; const ADefault: string): string;
var
  Val: TJSONValue;
begin
  Val := ValueAt(APath);
  if (Val = nil) or (Val is TJSONNull) then
    Result := ADefault
  else
    Result := Val.Value;
end;

function TJsonReader.IntAt(const APath: string; ADefault: Integer): Integer;
var
  Val: TJSONValue;
begin
  Val := ValueAt(APath);
  if (Val <> nil) and (Val is TJSONNumber) then
    Result := TJSONNumber(Val).AsInt
  else
    Result := ADefault;
end;

function TJsonReader.Int64At(const APath: string; ADefault: Int64): Int64;
var
  Val: TJSONValue;
begin
  Val := ValueAt(APath);
  if (Val <> nil) and (Val is TJSONNumber) then
    Result := TJSONNumber(Val).AsInt64
  else
    Result := ADefault;
end;

function TJsonReader.FloatAt(const APath: string; ADefault: Double): Double;
var
  Val: TJSONValue;
begin
  Val := ValueAt(APath);
  if (Val <> nil) and (Val is TJSONNumber) then
    Result := TJSONNumber(Val).AsDouble
  else
    Result := ADefault;
end;

function TJsonReader.BoolAt(const APath: string; ADefault: Boolean): Boolean;
var
  Val: TJSONValue;
begin
  Val := ValueAt(APath);
  if (Val <> nil) and (Val is TJSONBool) then
    Result := TJSONBool(Val).AsBoolean
  else
    Result := ADefault;
end;

function TJsonReader.IsNullAt(const APath: string): Boolean;
var
  Val: TJSONValue;
begin
  Val := ValueAt(APath);
  Result := (Val = nil) or (Val is TJSONNull);
end;

function TJsonReader.ExistsAt(const APath: string): Boolean;
begin
  Result := ValueAt(APath) <> nil;
end;

function TJsonReader.ObjectAt(const APath: string): TJsonReader;
var
  Val: TJSONValue;
begin
  Val := ValueAt(APath);
  if (Val = nil) or not (Val is TJSONObject) then
    raise EArgumentException.CreateFmt('Path "%s" não aponta para um objeto JSON.', [APath]);
  Result := TJsonReader.Create(Val, False);
end;

function TJsonReader.ArrayAt(const APath: string): TJSONArray;
var
  Val: TJSONValue;
begin
  Val := ValueAt(APath);
  if (Val = nil) or not (Val is TJSONArray) then
    raise EArgumentException.CreateFmt('Path "%s" não aponta para um array JSON.', [APath]);
  Result := TJSONArray(Val);
end;

function TJsonReader.ArrayCount(const APath: string): Integer;
var
  Val: TJSONValue;
begin
  Val := ValueAt(APath);
  if (Val <> nil) and (Val is TJSONArray) then
    Result := TJSONArray(Val).Count
  else
    Result := 0;
end;

function TJsonReader.ArrayItemAt(const APath: string; AIndex: Integer): TJSONValue;
var
  Arr: TJSONArray;
begin
  Arr := ArrayAt(APath);
  if (AIndex < 0) or (AIndex >= Arr.Count) then
    raise ERangeError.CreateFmt('Índice %d fora do range do array "%s" (Count=%d).', [AIndex, APath, Arr.Count]);
  Result := Arr.Items[AIndex];
end;

function TJsonReader.ArrayStringAt(const APath: string; AIndex: Integer; const ADefault: string): string;
var
  Val: TJSONValue;
begin
  Val := ArrayItemAt(APath, AIndex);
  if (Val = nil) or (Val is TJSONNull) then
    Result := ADefault
  else
    Result := Val.Value;
end;

function TJsonReader.ArrayObjectAt(const APath: string; AIndex: Integer): TJsonReader;
var
  Val: TJSONValue;
begin
  Val := ArrayItemAt(APath, AIndex);
  if not (Val is TJSONObject) then
    raise EArgumentException.CreateFmt('Item %d em "%s" não é um objeto JSON.', [AIndex, APath]);
  Result := TJsonReader.Create(Val, False);
end;

procedure TJsonReader.ForEachInArray(const APath: string;
  ACallback: TProc<Integer, TJSONValue>);
var
  Arr: TJSONArray;
  Val: TJSONValue;
  I: Integer;
begin
  Val := ValueAt(APath);
  if (Val = nil) or not (Val is TJSONArray) then
    Exit;

  Arr := TJSONArray(Val);
  for I := 0 to Arr.Count - 1 do
    ACallback(I, Arr.Items[I]);
end;

procedure TJsonReader.ForEachObjectInArray(const APath: string;
  ACallback: TProc<Integer, TJsonReader>);
var
  Arr: TJSONArray;
  Val: TJSONValue;
  Reader: TJsonReader;
  I: Integer;
begin
  Val := ValueAt(APath);
  if (Val = nil) or not (Val is TJSONArray) then
    Exit;

  Arr := TJSONArray(Val);
  for I := 0 to Arr.Count - 1 do
  begin
    if Arr.Items[I] is TJSONObject then
    begin
      Reader := TJsonReader.Create(Arr.Items[I], False);
      try
        ACallback(I, Reader);
      finally
        Reader.Free;
      end;
    end;
  end;
end;

function TJsonReader.KeysAt(const APath: string): TArray<string>;
var
  Val: TJSONValue;
  Obj: TJSONObject;
  I: Integer;
begin
  if APath = '' then
    Val := FRoot
  else
    Val := ValueAt(APath);

  if (Val = nil) or not (Val is TJSONObject) then
  begin
    SetLength(Result, 0);
    Exit;
  end;

  Obj := TJSONObject(Val);
  SetLength(Result, Obj.Count);
  for I := 0 to Obj.Count - 1 do
    Result[I] := Obj.Pairs[I].JsonString.Value;
end;

function TJsonReader.ToJsonString: string;
begin
  Result := FRoot.ToJSON;
end;

function TJsonReader.ToPrettyString(AIndent: Integer): string;
begin
  Result := JsonPrettyPrint(FRoot, AIndent);
end;

function TJsonReader.AsJson: string;
begin
  try
    Result := FRoot.ToJSON;
  finally
    Self.Free;
  end;
end;

function TJsonReader.AsPretty(AIndent: Integer): string;
begin
  try
    Result := JsonPrettyPrint(FRoot, AIndent);
  finally
    Self.Free;
  end;
end;

end.
