# Helper JSON para Delphi

Biblioteca auxiliar para manipulação de JSON em Delphi utilizando `System.JSON`, com foco em **simplicidade**, **interface fluente** e **zero vazamento de memória**.

---

## Sumário

- [Instalação](#instalação)
- [Visão Geral](#visão-geral)
- [Tipos e Callbacks](#tipos-e-callbacks)
- [TJsonBuilder — Referência Completa](#tjsonbuilder--referência-completa)
  - [Construtores](#construtores)
  - [Adição de Chaves](#adição-de-chaves)
  - [Conversão Tipada de Strings](#conversão-tipada-de-strings)
  - [Sub-objetos com BeginObject / EndObject](#sub-objetos-com-beginobject--endobject)
  - [Sub-objetos com AddObject (callback)](#sub-objetos-com-addobject-callback)
  - [Sub-arrays com BeginArray / EndArray](#sub-arrays-com-beginarray--endarray)
  - [Sub-arrays com AddArray (callback)](#sub-arrays-com-addarray-callback)
  - [Adição de objetos/arrays externos](#adição-de-objetosarrays-externos)
  - [Edição de Chaves](#edição-de-chaves)
  - [Remoção de Chaves](#remoção-de-chaves)
  - [Verificação](#verificação)
  - [Exportação](#exportação)
  - [Propriedades](#propriedades)
- [TJsonArrayBuilder — Referência Completa](#tjsonarraybuilder--referência-completa)
  - [Construtores](#construtores-1)
  - [Adição de Elementos](#adição-de-elementos)
  - [Conversão Tipada de Strings](#conversão-tipada-de-strings-1)
  - [Sub-objetos no Array](#sub-objetos-no-array)
  - [Sub-arrays no Array](#sub-arrays-no-array)
  - [Navegação de Retorno](#navegação-de-retorno)
  - [Exportação](#exportação-1)
- [TJsonReader — Referência Completa](#tjsonreader--referência-completa)
  - [Construtores e Parse](#construtores-e-parse)
  - [Leitura por Path (dot-notation)](#leitura-por-path-dot-notation)
  - [Verificação de Existência](#verificação-de-existência)
  - [Navegação em Sub-objetos](#navegação-em-sub-objetos)
  - [Acesso a Arrays por Índice](#acesso-a-arrays-por-índice)
  - [Iteração com Callback](#iteração-com-callback)
  - [Enumeração de Chaves](#enumeração-de-chaves)
  - [Exportação](#exportação-2)
- [Funções Utilitárias Globais](#funções-utilitárias-globais)
- [Gerenciamento de Memória](#gerenciamento-de-memória)
- [Tabela de Navegação Begin/End](#tabela-de-navegação-beginend)
- [Cenários Completos](#cenários-completos)
  - [Montagem de NFC-e](#montagem-de-nfc-e)
  - [Leitura de Resposta de API REST](#leitura-de-resposta-de-api-rest)
  - [RESTRequest4D + uJsonHelper](#restrequest4d--ujsonhelper)
  - [Loop com DataSet](#loop-com-dataset)

---

## Instalação

Copie o arquivo `uJsonHelper.pas` para o seu projeto e adicione ao `uses`:

```pascal
uses
  uJsonHelper;
```

Dependência única: `System.SysUtils`, `System.JSON` (nativas do Delphi).

---

## Visão Geral

| Classe | Responsabilidade |
|---|---|
| `TJsonBuilder` | Criação e edição fluente de objetos JSON `{}` |
| `TJsonArrayBuilder` | Criação fluente de arrays JSON `[]` |
| `TJsonReader` | Leitura e navegação em JSON complexo com dot-notation |

---

## Tipos e Callbacks

### TJsonValueType

Enum usado para converter strings em valores tipados no JSON.

```pascal
TJsonValueType = (jtString, jtInteger, jtInt64, jtFloat, jtBoolean);
```

| Valor | Conversão interna | Resultado no JSON |
|---|---|---|
| `jtString` | Nenhuma | `"29.90"` (string) |
| `jtInteger` | `StrToInt` | `29` (número) |
| `jtInt64` | `StrToInt64` | `7891234567890` (número) |
| `jtFloat` | `StrToFloat` | `29.9` (número) |
| `jtBoolean` | `StrToBool` | `true` / `false` |

### Callbacks

```pascal
TJsonObjectProc = reference to procedure(Obj: TJsonBuilder);
TJsonArrayProc  = reference to procedure(Arr: TJsonArrayBuilder);
```

Usados nos métodos `AddObject` e `AddArray` para construção via callback. A lib cria e destrói o sub-builder automaticamente.

---

## TJsonBuilder — Referência Completa

### Construtores

#### `Create`

Cria um builder com um `TJSONObject` vazio. O builder é dono do objeto e o destrói no `Free`.

```pascal
var Json: TJsonBuilder;
begin
  Json := TJsonBuilder.Create;
  try
    Json.Add('chave', 'valor');
    Writeln(Json.ToJsonString);  // {"chave":"valor"}
  finally
    Json.Free;
  end;
end;
```

#### `Create(AJsonObject: TJSONObject; AOwnsObject: Boolean = False)`

Cria um builder encapsulando um `TJSONObject` existente.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `AJsonObject` | `TJSONObject` | Objeto JSON existente (não pode ser `nil`) |
| `AOwnsObject` | `Boolean` | Se `True`, o builder destrói o objeto no `Free`. Default: `False` |

```pascal
var
  Obj: TJSONObject;
  Json: TJsonBuilder;
begin
  Obj := TJSONObject.Create;
  Obj.AddPair('existente', 'sim');

  Json := TJsonBuilder.Create(Obj, False);  // False: Obj continua sendo gerenciado por quem criou
  try
    Json.Add('novo', 'campo');
    Writeln(Json.ToJsonString);  // {"existente":"sim","novo":"campo"}
  finally
    Json.Free;
  end;

  Obj.Free;  // Responsabilidade de quem criou, pois AOwnsObject = False
end;
```

---

### Adição de Chaves

Todos os métodos `Add` retornam `Self` (`TJsonBuilder`), permitindo encadeamento fluente.

#### `Add(AKey, AValue: string): TJsonBuilder`

Adiciona uma chave com valor string.

```pascal
Json.Add('nome', 'Monitor LED');
// {"nome": "Monitor LED"}
```

#### `Add(AKey: string; AValue: Integer): TJsonBuilder`

Adiciona uma chave com valor inteiro. Internamente cria `TJSONNumber.Create(AValue)`.

```pascal
Json.Add('quantidade', 10);
// {"quantidade": 10}
```

#### `Add(AKey: string; AValue: Int64): TJsonBuilder`

Adiciona uma chave com valor Int64. Use cast `Int64()` quando o literal couber em Integer para forçar o overload correto.

```pascal
Json.Add('codigo_ean', Int64(7891234567890));
// {"codigo_ean": 7891234567890}
```

#### `Add(AKey: string; AValue: Double): TJsonBuilder`

Adiciona uma chave com valor ponto flutuante. Internamente cria `TJSONNumber.Create(AValue)`.

```pascal
Json.Add('preco', 29.90);
// {"preco": 29.9}
```

#### `Add(AKey: string; AValue: Boolean): TJsonBuilder`

Adiciona uma chave com valor booleano. Internamente cria `TJSONBool.Create(AValue)`.

```pascal
Json.Add('ativo', True);
// {"ativo": true}
```

#### `AddNull(AKey: string): TJsonBuilder`

Adiciona uma chave com valor `null`. Internamente cria `TJSONNull.Create`.

```pascal
Json.AddNull('observacao');
// {"observacao": null}
```

#### Exemplo combinado

```pascal
Json
  .Add('descricao', 'Teclado Mecânico')
  .Add('quantidade', 5)
  .Add('preco', 259.90)
  .Add('ativo', True)
  .Add('codigo_ean', Int64(7891234567890))
  .AddNull('obs');
```

---

### Conversão Tipada de Strings

#### `Add(AKey: string; AValue: string; AType: TJsonValueType): TJsonBuilder`

Recebe o valor como string e converte internamente conforme o tipo informado. Útil quando os valores vêm de edits, datasets ou APIs externas como texto.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `AKey` | `string` | Nome da chave |
| `AValue` | `string` | Valor em formato texto |
| `AType` | `TJsonValueType` | Tipo para conversão: `jtString`, `jtInteger`, `jtInt64`, `jtFloat`, `jtBoolean` |

**Retorno:** `TJsonBuilder` (Self)

```pascal
Json
  .Add('preco',       '29.90',           jtFloat)     // número:  29.9
  .Add('quantidade',  '10',              jtInteger)   // número:  10
  .Add('codigo',      '7891234567890',   jtInt64)     // número:  7891234567890
  .Add('ativo',       'True',            jtBoolean)   // boolean: true
  .Add('cep',         '18130000',        jtString)    // string:  "18130000"
  .Add('descricao',   'Teclado');                      // string:  "Teclado" (sem tipo = string)
```

Resultado:
```json
{
  "preco": 29.9,
  "quantidade": 10,
  "codigo": 7891234567890,
  "ativo": true,
  "cep": "18130000",
  "descricao": "Teclado"
}
```

> **Atenção:** Se a string não for conversível para o tipo informado, uma exceção será lançada (`EConvertError`). Valide antes se necessário usando `TryStrToFloat`, `TryStrToInt`, etc.

---

### Sub-objetos com BeginObject / EndObject

#### `BeginObject(AKey: string): TJsonBuilder`

Cria um sub-objeto JSON e retorna um **novo builder** apontando para ele. Use `EndObject` para voltar ao builder pai.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `AKey` | `string` | Nome da chave que conterá o sub-objeto |

**Retorno:** `TJsonBuilder` — novo builder do sub-objeto (liberado automaticamente pelo `EndObject`)

#### `EndObject: TJsonBuilder`

Fecha o sub-objeto e retorna o builder **pai** (objeto). Libera automaticamente o sub-builder.

**Retorno:** `TJsonBuilder` — builder pai

> Use quando o sub-objeto foi criado dentro de outro **objeto** (`BeginObject('chave')`).

#### `EndObjectToArray: TJsonArrayBuilder`

Fecha o sub-objeto e retorna o **array pai**. Libera automaticamente o sub-builder.

**Retorno:** `TJsonArrayBuilder` — array pai

> Use quando o sub-objeto foi criado dentro de um **array** (`Arr.BeginObject`).

```pascal
Json
  .Add('pedido', 1001)
  .BeginObject('emitente')                   // ← entra no sub-objeto
    .Add('cnpj', '12345678000199')
    .Add('razao', 'Empresa X')
    .BeginObject('endereco')                 // ← aninhamento profundo
      .Add('cidade', 'São Roque')
      .Add('uf', 'SP')
    .EndObject                               // ← volta pro emitente
  .EndObject                                 // ← volta pro raiz
  .Add('valor', 500.00);
```

Resultado:
```json
{
  "pedido": 1001,
  "emitente": {
    "cnpj": "12345678000199",
    "razao": "Empresa X",
    "endereco": {
      "cidade": "São Roque",
      "uf": "SP"
    }
  },
  "valor": 500.0
}
```

---

### Sub-objetos com AddObject (callback)

#### `AddObject(AKey: string; AProc: TJsonObjectProc): TJsonBuilder`

Cria um sub-objeto via callback. O sub-builder é criado e destruído automaticamente pela lib.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `AKey` | `string` | Nome da chave que conterá o sub-objeto |
| `AProc` | `TJsonObjectProc` | `procedure(Obj: TJsonBuilder)` — callback que recebe o sub-builder |

**Retorno:** `TJsonBuilder` (Self)

Ideal para lógica condicional ou loops dentro do sub-objeto:

```pascal
Json.AddObject('emitente', procedure(E: TJsonBuilder)
  begin
    E.Add('cnpj', '12345678000199');
    E.Add('razao', 'Empresa X');

    if IncluirEndereco then
      E.AddObject('endereco', procedure(End_: TJsonBuilder)
        begin
          End_.Add('cidade', 'São Roque');
          End_.Add('uf', 'SP');
        end);
  end);
```

---

### Sub-arrays com BeginArray / EndArray

#### `BeginArray(AKey: string): TJsonArrayBuilder`

Cria um sub-array JSON e retorna um `TJsonArrayBuilder`.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `AKey` | `string` | Nome da chave que conterá o array |

**Retorno:** `TJsonArrayBuilder` — builder do array (liberado automaticamente pelo `EndArray`)

```pascal
Json
  .BeginArray('tags')
    .Add('eletrônico')
    .Add('importado')
  .EndArray
  .BeginArray('precos')
    .Add(100.00)
    .Add(89.90)
    .Add(79.90)
  .EndArray;
```

Resultado:
```json
{
  "tags": ["eletrônico", "importado"],
  "precos": [100.0, 89.9, 79.9]
}
```

---

### Sub-arrays com AddArray (callback)

#### `AddArray(AKey: string; AProc: TJsonArrayProc): TJsonBuilder`

Cria um sub-array via callback. Ideal para loops:

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `AKey` | `string` | Nome da chave que conterá o array |
| `AProc` | `TJsonArrayProc` | `procedure(Arr: TJsonArrayBuilder)` — callback que recebe o array builder |

**Retorno:** `TJsonBuilder` (Self)

```pascal
Json.AddArray('itens', procedure(Arr: TJsonArrayBuilder)
  var I: Integer;
  begin
    for I := 0 to Produtos.Count - 1 do
      Arr.AddObject(procedure(Item: TJsonBuilder)
        begin
          Item
            .Add('produto', Produtos[I].Nome)
            .Add('preco', Produtos[I].Preco);
        end);
  end);
```

---

### Adição de objetos/arrays externos

#### `AddRawObject(AKey: string; AJsonObject: TJSONObject): TJsonBuilder`

Adiciona um `TJSONObject` existente. **Clona internamente** para evitar double-free.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `AKey` | `string` | Nome da chave |
| `AJsonObject` | `TJSONObject` | Objeto a ser clonado e adicionado |

```pascal
ExternalObj := TJSONObject.Create;
try
  ExternalObj.AddPair('x', '1');
  Json.AddRawObject('externo', ExternalObj);  // clona, seguro
finally
  ExternalObj.Free;  // sem double-free
end;
```

#### `AddRawArray(AKey: string; AJsonArray: TJSONArray): TJsonBuilder`

Mesmo comportamento, mas para `TJSONArray`. **Clona internamente**.

---

### Edição de Chaves

Todos os métodos `SetValue` removem a chave existente e adicionam com o novo valor. Retornam `Self`.

#### `SetValue(AKey: string; AValue: string/Integer/Int64/Double/Boolean): TJsonBuilder`

```pascal
Json
  .Add('nome', 'Produto A')
  .Add('preco', 100.00)
  .Add('ativo', True);

Json
  .SetValue('nome', 'Produto B')     // sobrescreve string
  .SetValue('preco', 150.00)         // sobrescreve double
  .SetValue('ativo', False);         // sobrescreve boolean
```

#### `SetNull(AKey: string): TJsonBuilder`

Substitui o valor de uma chave existente por `null`.

```pascal
Json.SetNull('preco');
// {"preco": null}
```

---

### Remoção de Chaves

#### `Remove(AKey: string): TJsonBuilder`

Remove a chave e seu valor do objeto. Libera a memória do `TJSONPair` removido.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `AKey` | `string` | Nome da chave a remover |

**Retorno:** `TJsonBuilder` (Self)

```pascal
Json
  .Add('a', 1)
  .Add('b', 2)
  .Add('c', 3)
  .Remove('b');
// {"a": 1, "c": 3}
```

---

### Verificação

#### `Contains(AKey: string): Boolean`

Retorna `True` se a chave existe no objeto (mesmo que o valor seja `null`).

#### `Count: Integer`

Retorna o número de chaves no objeto.

#### `IsNull(AKey: string): Boolean`

Retorna `True` se a chave não existe **ou** se o valor é `null`.

#### `Keys: TArray<string>`

Retorna um array com todas as chaves do objeto.

```pascal
Json
  .Add('nome', 'Teste')
  .AddNull('obs')
  .Add('ativo', True);

Json.Contains('nome');   // True
Json.Contains('email');  // False
Json.IsNull('obs');      // True
Json.IsNull('nome');     // False
Json.Count;              // 3

for var Key in Json.Keys do
  Writeln(Key);  // nome, obs, ativo
```

---

### Exportação

#### `ToJsonString: string`

Retorna o JSON como string compacta. **Não libera** o builder.

```pascal
Writeln(Json.ToJsonString);
// {"nome":"Teste","preco":29.9}
```

#### `ToPrettyString(AIndent: Integer = 2): string`

Retorna o JSON formatado com indentação. **Não libera** o builder.

| Parâmetro | Tipo | Default | Descrição |
|---|---|---|---|
| `AIndent` | `Integer` | `2` | Número de espaços por nível de indentação |

```pascal
Writeln(Json.ToPrettyString);     // indentação 2 (default)
Writeln(Json.ToPrettyString(4));  // indentação 4
```

#### `AsJson: string`

Retorna o JSON como string compacta **e libera o builder automaticamente**. Uso descartável em uma linha.

```pascal
LJson := TJsonBuilder.Create
  .Add('cnpj', '12345678000199')
  .Add('nome', 'Empresa X')
  .AsJson;
// Builder já foi liberado, sem leak
```

#### `AsPretty(AIndent: Integer = 2): string`

Retorna o JSON formatado **e libera o builder automaticamente**.

```pascal
LJson := TJsonBuilder.Create
  .Add('cnpj', '12345678000199')
  .AsPretty;
// Builder já foi liberado
```

> **Importante:** Após chamar `AsJson` ou `AsPretty`, o builder é destruído. Não use a variável do builder depois disso.

#### `Clone: TJSONObject`

Retorna uma **cópia** do `TJSONObject` interno. O caller é responsável pelo `Free` do clone.

```pascal
var CloneObj: TJSONObject;
begin
  CloneObj := Json.Clone;
  try
    // Usa o clone independentemente
  finally
    CloneObj.Free;
  end;
end;
```

---

### Propriedades

#### `JsonObject: TJSONObject` (read-only)

Acesso direto ao `TJSONObject` interno. **Não transfere ownership** — não dê `Free` nele.

```pascal
var Obj: TJSONObject;
begin
  Obj := Json.JsonObject;
  // Usa Obj para leitura, mas não faz Obj.Free
end;
```

---

## TJsonArrayBuilder — Referência Completa

### Construtores

#### `Create`

Cria um builder com um `TJSONArray` vazio.

#### `Create(AJsonArray: TJSONArray; AOwnsArray: Boolean = False)`

Encapsula um `TJSONArray` existente. Se `AOwnsArray = True`, destrói o array no `Free`.

---

### Adição de Elementos

Todos retornam `Self` (`TJsonArrayBuilder`) para encadeamento.

#### `Add(AValue: string): TJsonArrayBuilder`

```pascal
Arr.Add('eletrônico').Add('importado');
// ["eletrônico", "importado"]
```

#### `Add(AValue: Integer/Int64/Double): TJsonArrayBuilder`

```pascal
Arr.Add(10).Add(20).Add(30);
// [10, 20, 30]
```

#### `Add(AValue: Boolean): TJsonArrayBuilder`

```pascal
Arr.Add(True).Add(False);
// [true, false]
```

#### `AddNull: TJsonArrayBuilder`

```pascal
Arr.Add('a').AddNull.Add('b');
// ["a", null, "b"]
```

---

### Conversão Tipada de Strings

#### `Add(AValue: string; AType: TJsonValueType): TJsonArrayBuilder`

Mesma lógica do `TJsonBuilder` — converte a string conforme o tipo.

```pascal
Arr
  .Add('29.90', jtFloat)     // 29.9
  .Add('10', jtInteger)      // 10
  .Add('True', jtBoolean);   // true
// [29.9, 10, true]
```

---

### Sub-objetos no Array

#### `BeginObject: TJsonBuilder`

Cria um objeto dentro do array. Use `EndObjectToArray` para voltar ao array.

**Retorno:** `TJsonBuilder` — builder do sub-objeto

```pascal
Arr
  .BeginObject
    .Add('nome', 'Mouse')
    .Add('preco', 49.90)
  .EndObjectToArray
  .BeginObject
    .Add('nome', 'Teclado')
    .Add('preco', 129.90)
  .EndObjectToArray;
// [{"nome":"Mouse","preco":49.9}, {"nome":"Teclado","preco":129.9}]
```

#### `AddObject(AProc: TJsonObjectProc): TJsonArrayBuilder`

Versão com callback. Retorna `Self` (o array), sem precisar de `EndObjectToArray`.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `AProc` | `TJsonObjectProc` | `procedure(Obj: TJsonBuilder)` |

**Retorno:** `TJsonArrayBuilder` (Self)

```pascal
Arr.AddObject(procedure(Obj: TJsonBuilder)
  begin
    Obj.Add('nome', 'Mouse').Add('preco', 49.90);
  end);
```

---

### Sub-arrays no Array

#### `BeginArray: TJsonArrayBuilder`

Cria um array dentro do array (aninhamento). Use `EndArrayToArray` para voltar.

**Retorno:** `TJsonArrayBuilder` — builder do sub-array

#### `AddArray(AProc: TJsonArrayProc): TJsonArrayBuilder`

Versão com callback para sub-array.

```pascal
// Com BeginArray
Arr
  .BeginArray
    .Add(1).Add(2).Add(3)
  .EndArrayToArray
  .BeginArray
    .Add(4).Add(5).Add(6)
  .EndArrayToArray;
// [[1,2,3], [4,5,6]]

// Com callback
Arr.AddArray(procedure(Sub: TJsonArrayBuilder)
  begin
    Sub.Add(1).Add(2).Add(3);
  end);
```

---

### Navegação de Retorno

#### `EndArray: TJsonBuilder`

Fecha o array e retorna o **objeto pai**. Use quando o array foi criado com `Builder.BeginArray('chave')`.

**Retorno:** `TJsonBuilder` — objeto pai

#### `EndArrayToArray: TJsonArrayBuilder`

Fecha o array e retorna o **array pai**. Use quando o array foi criado com `Arr.BeginArray` (array dentro de array).

**Retorno:** `TJsonArrayBuilder` — array pai

#### `AddRawObject(AJsonObject: TJSONObject): TJsonArrayBuilder`

Adiciona um `TJSONObject` existente ao array. **Clona internamente**.

---

### Exportação

Mesmos métodos do `TJsonBuilder`:

| Método | Free? | Descrição |
|---|---|---|
| `ToJsonString` | Não | Retorna JSON compacto |
| `ToPrettyString(AIndent)` | Não | Retorna JSON formatado |
| `AsJson` | **Sim** | Retorna JSON compacto e libera o builder |
| `AsPretty(AIndent)` | **Sim** | Retorna JSON formatado e libera o builder |

---

## TJsonReader — Referência Completa

### Construtores e Parse

#### `Create(AJsonString: string)`

Faz o parse da string JSON. Lança `EArgumentException` se o JSON for inválido.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `AJsonString` | `string` | String JSON válida |

```pascal
Reader := TJsonReader.Create('{"nome":"Teste","preco":29.9}');
try
  Writeln(Reader.StringAt('nome'));  // Teste
finally
  Reader.Free;
end;
```

#### `Create(AJsonValue: TJSONValue; AOwnsValue: Boolean = False)`

Encapsula um `TJSONValue` existente.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `AJsonValue` | `TJSONValue` | Valor JSON existente |
| `AOwnsValue` | `Boolean` | Se `True`, destrói o valor no `Free` |

#### `class function TryParse(AJsonString: string; out AReader: TJsonReader): Boolean`

Parse seguro sem exceção. Retorna `False` se o JSON for inválido.

```pascal
var Reader: TJsonReader;
begin
  if TJsonReader.TryParse(TextoRecebido, Reader) then
  try
    Writeln(Reader.StringAt('status'));
  finally
    Reader.Free;
  end
  else
    Writeln('JSON inválido');
end;
```

---

### Leitura por Path (dot-notation)

Todos os métodos de leitura aceitam path com dot-notation para navegar em objetos aninhados e arrays.

**Sintaxe do path:**
- `'chave'` — acesso direto
- `'objeto.chave'` — sub-objeto
- `'objeto.sub.chave'` — aninhamento profundo
- `'array[0]'` — item do array por índice
- `'array[0].chave'` — campo de objeto dentro de array
- `'obj.array[2].sub.campo'` — combinação livre

#### `ValueAt(APath: string): TJSONValue`

Retorna o `TJSONValue` bruto no path. Retorna `nil` se não existir.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `APath` | `string` | Caminho dot-notation. Vazio retorna o root |

**Retorno:** `TJSONValue` ou `nil`

#### `StringAt(APath: string; ADefault: string = ''): string`

Retorna o valor como string. Se a chave não existir ou for `null`, retorna `ADefault`.

| Parâmetro | Tipo | Default | Descrição |
|---|---|---|---|
| `APath` | `string` | — | Caminho dot-notation |
| `ADefault` | `string` | `''` | Valor de retorno se não encontrar |

```pascal
Reader.StringAt('cliente.nome');                         // 'João'
Reader.StringAt('cliente.email', 'nao@informado.com');   // default se não existir
```

#### `IntAt(APath: string; ADefault: Integer = 0): Integer`

Retorna o valor como Integer. Se não for um `TJSONNumber`, retorna `ADefault`.

```pascal
Reader.IntAt('pedido');          // 1001
Reader.IntAt('estoque', 0);     // 0 (default)
```

#### `Int64At(APath: string; ADefault: Int64 = 0): Int64`

Retorna o valor como Int64.

```pascal
Reader.Int64At('codigo_ean');   // 7891234567890
```

#### `FloatAt(APath: string; ADefault: Double = 0): Double`

Retorna o valor como Double. Se não for um `TJSONNumber`, retorna `ADefault`.

```pascal
Reader.FloatAt('preco');           // 29.9
Reader.FloatAt('desconto', 0.0);   // 0.0 (default)
```

#### `BoolAt(APath: string; ADefault: Boolean = False): Boolean`

Retorna o valor como Boolean. Se não for um `TJSONBool`, retorna `ADefault`.

```pascal
Reader.BoolAt('ativo');            // True
Reader.BoolAt('premium', False);   // False (default)
```

#### Exemplo completo de leitura

```json
{
  "pedido": 1001,
  "cliente": {
    "nome": "João",
    "endereco": { "cidade": "São Roque", "uf": "SP" }
  },
  "itens": [
    {"produto": "Mouse", "preco": 49.9},
    {"produto": "Teclado", "preco": 129.9}
  ]
}
```

```pascal
Reader.IntAt('pedido');                       // 1001
Reader.StringAt('cliente.nome');              // João
Reader.StringAt('cliente.endereco.cidade');   // São Roque
Reader.StringAt('cliente.endereco.uf');       // SP
Reader.StringAt('itens[0].produto');          // Mouse
Reader.FloatAt('itens[0].preco');             // 49.9
Reader.StringAt('itens[1].produto');          // Teclado
Reader.FloatAt('itens[1].preco');             // 129.9
```

---

### Verificação de Existência

#### `IsNullAt(APath: string): Boolean`

Retorna `True` se a chave **não existir** ou o valor for `null`.

#### `ExistsAt(APath: string): Boolean`

Retorna `True` se a chave existir (mesmo que seja `null`).

```pascal
// JSON: {"nome":"Teste","obs":null}
Reader.ExistsAt('nome');       // True
Reader.ExistsAt('email');      // False
Reader.IsNullAt('obs');        // True
Reader.IsNullAt('nome');       // False
Reader.IsNullAt('inexiste');   // True (inexistente = null)
```

---

### Navegação em Sub-objetos

#### `ObjectAt(APath: string): TJsonReader`

Retorna um novo `TJsonReader` apontando para o sub-objeto no path. **O caller deve dar `Free`** no reader retornado. Os dados **não são copiados** — pertencem ao reader pai.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `APath` | `string` | Caminho para o sub-objeto |

**Retorno:** `TJsonReader` (novo, com `FOwnsRoot = False`)

**Exceção:** `EArgumentException` se o path não apontar para um objeto.

```pascal
var SubReader: TJsonReader;
begin
  SubReader := Reader.ObjectAt('cliente.endereco');
  try
    Writeln(SubReader.StringAt('cidade'));   // São Roque
    Writeln(SubReader.StringAt('uf'));       // SP
  finally
    SubReader.Free;  // Obrigatório, mas NÃO destrói os dados do pai
  end;
end;
```

#### `ArrayAt(APath: string): TJSONArray`

Retorna o `TJSONArray` no path. **Não cria cópia** — é referência direta.

**Exceção:** `EArgumentException` se o path não apontar para um array.

```pascal
var Arr: TJSONArray;
begin
  Arr := Reader.ArrayAt('itens');
  Writeln(Arr.Count);  // 2
end;
```

---

### Acesso a Arrays por Índice

#### `ArrayCount(APath: string): Integer`

Retorna o número de itens no array. Retorna `0` se o path não existir ou não for array.

```pascal
Reader.ArrayCount('itens');   // 2
Reader.ArrayCount('naotem');  // 0 (seguro, sem exceção)
```

#### `ArrayItemAt(APath: string; AIndex: Integer): TJSONValue`

Retorna o `TJSONValue` no índice do array.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `APath` | `string` | Caminho para o array |
| `AIndex` | `Integer` | Índice (0-based) |

**Exceção:** `ERangeError` se o índice estiver fora do range.

#### `ArrayStringAt(APath: string; AIndex: Integer; ADefault: string = ''): string`

Retorna o valor do item como string.

```pascal
Reader.ArrayStringAt('tags', 0);   // 'eletrônico'
Reader.ArrayStringAt('tags', 1);   // 'importado'
```

#### `ArrayObjectAt(APath: string; AIndex: Integer): TJsonReader`

Retorna um `TJsonReader` para o objeto no índice. **O caller deve dar `Free`**.

**Exceção:** `EArgumentException` se o item não for um objeto.

```pascal
var ItemReader: TJsonReader;
begin
  ItemReader := Reader.ArrayObjectAt('itens', 0);
  try
    Writeln(ItemReader.StringAt('produto'));   // Mouse
    Writeln(ItemReader.FloatAt('preco'));      // 49.9
  finally
    ItemReader.Free;
  end;
end;
```

---

### Iteração com Callback

#### `ForEachInArray(APath: string; ACallback: TProc<Integer, TJSONValue>)`

Itera sobre todos os itens de um array, passando o índice e o `TJSONValue` de cada item.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `APath` | `string` | Caminho para o array |
| `ACallback` | `TProc<Integer, TJSONValue>` | Callback: `I` = índice, `Val` = valor |

Se o path não existir ou não for array, **não faz nada** (sem exceção).

```pascal
// JSON: {"tags": ["eletrônico", "importado", "promoção"]}
Reader.ForEachInArray('tags',
  procedure(I: Integer; Val: TJSONValue)
  begin
    Writeln(Format('Tag %d: %s', [I, Val.Value]));
  end);
// Tag 0: eletrônico
// Tag 1: importado
// Tag 2: promoção
```

#### `ForEachObjectInArray(APath: string; ACallback: TProc<Integer, TJsonReader>)`

Itera sobre os objetos de um array. Cria um `TJsonReader` temporário para cada item e **o libera automaticamente** após o callback.

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `APath` | `string` | Caminho para o array |
| `ACallback` | `TProc<Integer, TJsonReader>` | Callback: `I` = índice, `Item` = reader do objeto |

Se o path não existir ou não for array, **não faz nada**. Itens que não forem objetos são **ignorados** silenciosamente.

```pascal
Reader.ForEachObjectInArray('itens',
  procedure(I: Integer; Item: TJsonReader)
  begin
    Writeln(Format('  [%d] %s - R$ %.2f', [
      I,
      Item.StringAt('produto'),
      Item.FloatAt('preco')
    ]));
  end);
// [0] Mouse - R$ 49,90
// [1] Teclado - R$ 129,90
```

**Como funciona internamente:**

```
1. Localiza o array pelo path
2. Para cada item do array:
   a. Verifica se é TJSONObject
   b. Cria TJsonReader temporário (sem ownership dos dados)
   c. Chama o callback passando índice + reader
   d. Libera o reader temporário
3. Dados originais permanecem intactos no reader pai
```

---

### Enumeração de Chaves

#### `KeysAt(APath: string = ''): TArray<string>`

Retorna as chaves de um objeto no path. Path vazio retorna as chaves do root.

| Parâmetro | Tipo | Default | Descrição |
|---|---|---|---|
| `APath` | `string` | `''` | Caminho para o objeto. Vazio = root |

**Retorno:** `TArray<string>` — array vazio se não for objeto

```pascal
// JSON: {"config": {"tema": "dark", "idioma": "pt-BR", "fonte": 14}}

for var Key in Reader.KeysAt('config') do
  Writeln(Key);
// tema
// idioma
// fonte

for var Key in Reader.KeysAt('') do
  Writeln(Key);
// config
```

---

### Exportação

| Método | Free? | Descrição |
|---|---|---|
| `ToJsonString` | Não | Retorna JSON compacto |
| `ToPrettyString(AIndent)` | Não | Retorna JSON formatado |
| `AsJson` | **Sim** | Retorna JSON compacto e libera o reader |
| `AsPretty(AIndent)` | **Sim** | Retorna JSON formatado e libera o reader |

#### Propriedade `Root: TJSONValue` (read-only)

Acesso direto ao `TJSONValue` raiz. Pode ser `TJSONObject`, `TJSONArray` ou qualquer `TJSONValue`.

---

## Funções Utilitárias Globais

### `JsonPrettyPrint(AValue: TJSONValue; AIndent: Integer = 2): string`

Formata qualquer `TJSONValue` com indentação.

| Parâmetro | Tipo | Default | Descrição |
|---|---|---|---|
| `AValue` | `TJSONValue` | — | Qualquer valor JSON |
| `AIndent` | `Integer` | `2` | Espaços por nível |

**Retorno:** String JSON formatada. Retorna `'null'` se `AValue` for `nil`.

```pascal
var Obj: TJSONObject;
begin
  Obj := TJSONObject.Create;
  try
    Obj.AddPair('chave', 'valor');
    Writeln(JsonPrettyPrint(Obj));
    // {
    //   "chave": "valor"
    // }
  finally
    Obj.Free;
  end;
end;
```

### `JsonFromString(AJsonString: string): TJSONValue`

Parse rápido de string para `TJSONValue`. **O caller é responsável pelo `Free`.**

| Parâmetro | Tipo | Descrição |
|---|---|---|
| `AJsonString` | `string` | String JSON |

**Retorno:** `TJSONValue` (caller deve dar `Free`)

**Exceção:** `EArgumentException` se o JSON for inválido.

```pascal
var Val: TJSONValue;
begin
  Val := JsonFromString('{"teste": 123}');
  try
    Writeln(Val.ToString);
  finally
    Val.Free;
  end;
end;
```

---

## Gerenciamento de Memória

### Regras Gerais

| Situação | Quem libera |
|---|---|
| `TJsonBuilder.Create` + `ToJsonString` | Você, com `try/finally` + `Free` |
| `TJsonBuilder.Create` + `AsJson` | **Automático** — `AsJson` faz o `Free` |
| Sub-builders (BeginObject/BeginArray) | **Automático** — `EndObject`/`EndArray` libera |
| Callbacks (AddObject/AddArray) | **Automático** — a lib cria e destrói |
| `TJsonReader.ObjectAt` | Você, com `try/finally` + `Free` |
| `TJsonReader.ArrayObjectAt` | Você, com `try/finally` + `Free` |
| `ForEachObjectInArray` callback | **Automático** — o reader do callback é liberado |
| `AddRawObject` / `AddRawArray` | Seguro — **clona** internamente |
| `Clone` | Você, com `try/finally` + `Free` do clone |

### Exemplos

```pascal
// ✅ Descartável - AsJson libera automaticamente
LJson := TJsonBuilder.Create
  .Add('x', 1)
  .AsJson;

// ✅ Reutilizável - try/finally
Builder := TJsonBuilder.Create;
try
  Builder.Add('x', 1);
  Json1 := Builder.ToJsonString;
  Builder.Add('y', 2);
  Json2 := Builder.ToJsonString;
finally
  Builder.Free;
end;

// ✅ Sub-builders são liberados automaticamente
Json := TJsonBuilder.Create;
try
  Json
    .BeginObject('sub')           // cria sub-builder
      .Add('x', 1)
    .EndObject                    // libera sub-builder automaticamente
    .BeginArray('arr')            // cria array builder
      .Add('a')
    .EndArray;                    // libera array builder automaticamente
finally
  Json.Free;                     // libera apenas o raiz
end;

// ✅ ObjectAt precisa de Free, mas NÃO destrói dados do pai
SubReader := Reader.ObjectAt('config');
try
  Writeln(SubReader.StringAt('tema'));
finally
  SubReader.Free;
end;

// ❌ ERRADO - usar builder após AsJson
Builder := TJsonBuilder.Create;
LJson := Builder.AsJson;          // builder foi destruído aqui
Builder.Add('outro', 'valor');    // ACCESS VIOLATION!
```

---

## Tabela de Navegação Begin/End

| Onde foi criado | Método para voltar | Tipo de retorno |
|---|---|---|
| `Builder.BeginObject('chave')` | `.EndObject` | `TJsonBuilder` |
| `Arr.BeginObject` | `.EndObjectToArray` | `TJsonArrayBuilder` |
| `Builder.BeginArray('chave')` | `.EndArray` | `TJsonBuilder` |
| `Arr.BeginArray` | `.EndArrayToArray` | `TJsonArrayBuilder` |

Usar o método errado lança `EInvalidOperation` com mensagem descritiva.

---

## Cenários Completos

### Montagem de NFC-e

```pascal
LJson := TJsonBuilder.Create
  .Add('versao', '4.00')
  .Add('serie', 1)
  .Add('nNF', 1234)
  .Add('dhEmi', FormatDateTime('yyyy-mm-dd"T"hh:nn:ss"-03:00"', Now))
  .BeginObject('emit')
    .Add('CNPJ', '12345678000199')
    .Add('xNome', 'Minha Empresa Ltda')
    .Add('CRT', 1)
    .BeginObject('enderEmit')
      .Add('xLgr', 'Rua das Flores')
      .Add('nro', '100')
      .Add('xMun', 'São Roque')
      .Add('UF', 'SP')
      .Add('CEP', '18130000')
    .EndObject
  .EndObject
  .BeginObject('dest')
    .Add('CPF', '12345678900')
    .Add('xNome', 'João da Silva')
  .EndObject
  .BeginArray('det')
    .BeginObject
      .Add('nItem', 1)
      .BeginObject('prod')
        .Add('cProd', '001')
        .Add('xProd', 'Mouse Gamer RGB')
        .Add('NCM', '84716053')
        .Add('CFOP', 5102)
        .Add('qCom', '2.0000', jtFloat)
        .Add('vUnCom', '89.90', jtFloat)
        .Add('vProd', '179.80', jtFloat)
      .EndObject
      .BeginObject('imposto')
        .BeginObject('ICMS')
          .Add('CST', '00')
          .Add('vBC', '179.80', jtFloat)
          .Add('pICMS', '18.00', jtFloat)
          .Add('vICMS', '32.36', jtFloat)
        .EndObject
      .EndObject
    .EndObjectToArray
  .EndArray
  .BeginObject('pag')
    .BeginArray('detPag')
      .BeginObject
        .Add('tPag', '01')
        .Add('vPag', '439.70', jtFloat)
      .EndObjectToArray
    .EndArray
  .EndObject
  .AsJson;
```

### Leitura de Resposta de API REST

```pascal
var Reader: TJsonReader;
begin
  Reader := TJsonReader.Create(ResponseContent);
  try
    // Validação
    if Reader.StringAt('status') <> 'success' then
    begin
      Writeln('Erro: ', Reader.StringAt('msg'));
      Exit;
    end;

    // Dados via dot-notation
    Writeln('Razão: ',    Reader.StringAt('result.razao_social'));
    Writeln('CNPJ: ',     Reader.StringAt('result.cnpj'));
    Writeln('Cidade: ',   Reader.StringAt('result.cidade'));
    Writeln('UF: ',       Reader.StringAt('result.uf'));
    Writeln('IBGE: ',     Reader.IntAt('result.cidade_ibge'));
    Writeln('Situação: ', Reader.StringAt('result.situacao'));
    Writeln('Regime: ',   Reader.StringAt('result.regime'));
  finally
    Reader.Free;
  end;
end;
```

### RESTRequest4D + uJsonHelper

```pascal
uses
  RESTRequest4D, uJsonHelper;

procedure ConsultarCNPJ(const ACNPJ: string);
var
  Response: IResponse;
  Reader: TJsonReader;
begin
  Response := TRequest.New
    .BaseURL('https://api.exemplo.com/cnpj/' + ACNPJ)
    .Accept('application/json')
    .Get;

  Reader := TJsonReader.Create(Response.Content);
  try
    if Reader.StringAt('status') <> 'success' then
      raise Exception.Create(Reader.StringAt('msg'));

    Writeln(Reader.StringAt('result.razao_social'));
    Writeln(Reader.StringAt('result.cidade'));
  finally
    Reader.Free;
  end;
end;

procedure EnviarPedido;
var
  Response: IResponse;
begin
  Response := TRequest.New
    .BaseURL('https://api.exemplo.com/pedidos')
    .Accept('application/json')
    .AddBody(
      TJsonBuilder.Create
        .Add('cliente_id', 100)
        .BeginArray('itens')
          .BeginObject
            .Add('produto_id', 1)
            .Add('quantidade', 2)
            .Add('valor', 89.90)
          .EndObjectToArray
        .EndArray
        .AsJson,
      ctAPPLICATION_JSON)
    .Post;

  Writeln('Status: ', Response.StatusCode);
end;
```

### Loop com DataSet

```pascal
const
  MODELO_NFCE = 'NFC-E';
var
  Builder: TJsonBuilder;
begin
  Builder := TJsonBuilder.Create;
  try
    Builder
      .Add('cnpj', fCNPJ)
      .AddArray('documento', procedure(Arr: TJsonArrayBuilder)
        begin
          while not vDSNFE.Eof do
          begin
            Arr.AddObject(procedure(Item: TJsonBuilder)
              begin
                Item
                  .Add('id_registro',      vDSNFE.ValueStr('ID'), jtInteger)
                  .Add('modelo_documento', MODELO_NFCE)
                  .Add('ano',              vDSNFE.ValueStr('ANO'), jtInteger)
                  .Add('numero_inicial',   vDSNFE.ValueStr('NUM_INICIAL'))
                  .Add('numero_final',     vDSNFE.ValueStr('NUM_FINAL'))
                  .Add('serie',            vDSNFE.ValueStr('SERIE'), jtInteger)
                  .Add('protocolo',        vDSNFE.ValueStr('PROTOCOLO'))
                  .Add('data_emissao',     vDSNFE.ValueStr('DTH_RECBTO'))
                  .Add('justificativa',    THelperSystem.LimparQuebra(vDSNFE.ValueStr('JUSTIFICATIVA')))
                  .Add('xml',              THelperSystem.LimparQuebra(vDSNFE.ValueStr('XML')));
              end);
            vDSNFE.Next;
          end;
        end);

    LJson := Builder.ToJsonString;
  finally
    Builder.Free;
  end;
end;
```

---

## Licença

MIT License

## Autor

WLL Sistemas
