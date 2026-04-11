# Helper JSON para Delphi

Biblioteca auxiliar para manipulação de JSON em Delphi utilizando `System.JSON`, com foco em **simplicidade**, **interface fluente** e **zero vazamento de memória**.

## Instalação

Copie o arquivo `Helper.Json.pas` para o seu projeto e adicione ao `uses`:

```pascal
uses
  Helper.Json;
```

## Classes Disponíveis

| Classe | Responsabilidade |
|---|---|
| `TJsonBuilder` | Criação e edição de objetos JSON |
| `TJsonArrayBuilder` | Criação e edição de arrays JSON |
| `TJsonReader` | Leitura e navegação em JSON complexo |

## Enum de Tipos

```pascal
TJsonValueType = (jtString, jtInteger, jtInt64, jtFloat, jtBoolean);
```

Usado para converter strings em valores tipados no JSON.

---

## TJsonBuilder — Criação de JSON

### Objeto simples com tipos variados

```pascal
var
  Json: TJsonBuilder;
begin
  Json := TJsonBuilder.Create;
  try
    Json
      .Add('descricao', 'Monitor LED 24"')
      .Add('quantidade', 10)
      .Add('preco', 1299.90)
      .Add('ativo', True)
      .Add('codigo_ean', Int64(7891234567890))
      .AddNull('observacao');

    Writeln(Json.ToJsonString);
    // {"descricao":"Monitor LED 24\"","quantidade":10,"preco":1299.9,"ativo":true,"codigo_ean":7891234567890,"observacao":null}

    Writeln(Json.ToPrettyString);
    // Saída formatada com indentação
  finally
    Json.Free;
  end;
end;
```

### Conversão de string para tipo (jtFloat, jtInteger, etc.)

Útil quando os valores vêm de edits, datasets ou APIs como string:

```pascal
var
  Json: TJsonBuilder;
  sPreco, sQtd, sAtivo: string;
begin
  sPreco := '29.90';
  sQtd   := '10';
  sAtivo := 'True';

  Json := TJsonBuilder.Create;
  try
    Json
      .Add('preco',      sPreco,  jtFloat)     // grava como número: 29.9
      .Add('quantidade',  sQtd,   jtInteger)   // grava como número: 10
      .Add('ativo',       sAtivo, jtBoolean)    // grava como boolean: true
      .Add('descricao',  'Teclado')             // sem tipo: grava como string
      .Add('codigo',     '00123', jtString);    // explícito como string: "00123"

    Writeln(Json.ToPrettyString);
    // {
    //   "preco": 29.9,
    //   "quantidade": 10,
    //   "ativo": true,
    //   "descricao": "Teclado",
    //   "codigo": "00123"
    // }
  finally
    Json.Free;
  end;
end;
```

### Objetos aninhados com BeginObject / EndObject

```pascal
var
  Json: TJsonBuilder;
begin
  Json := TJsonBuilder.Create;
  try
    Json
      .Add('nfe', '000001234')
      .BeginObject('emitente')
        .Add('cnpj', '12345678000199')
        .Add('razao_social', 'Empresa X Ltda')
        .BeginObject('endereco')
          .Add('logradouro', 'Rua das Flores')
          .Add('numero', '100')
          .Add('cidade', 'São Roque')
          .Add('uf', 'SP')
          .Add('cep', '18130000')
        .EndObject
      .EndObject
      .BeginObject('destinatario')
        .Add('cpf', '12345678900')
        .Add('nome', 'João da Silva')
      .EndObject;

    Writeln(Json.ToPrettyString);
  finally
    Json.Free;
  end;
end;
```

### Objetos aninhados com AddObject (callback)

Ideal quando há lógica condicional na montagem:

```pascal
var
  Json: TJsonBuilder;
  IncluirEndereco: Boolean;
begin
  IncluirEndereco := True;

  Json := TJsonBuilder.Create;
  try
    Json
      .Add('nfe', '000001234')
      .AddObject('emitente', procedure(E: TJsonBuilder)
        begin
          E.Add('cnpj', '12345678000199');
          E.Add('razao_social', 'Empresa X Ltda');

          if IncluirEndereco then
            E.AddObject('endereco', procedure(End_: TJsonBuilder)
              begin
                End_.Add('cidade', 'São Roque');
                End_.Add('uf', 'SP');
              end);
        end);

    Writeln(Json.ToPrettyString);
  finally
    Json.Free;
  end;
end;
```

### EndObjectToArray — saindo de um objeto de volta ao array pai

Use `EndObjectToArray` (em vez de `EndObject`) quando o objeto foi criado dentro de um array e você quer continuar adicionando elementos ao array:

```pascal
var
  Json: TJsonBuilder;
begin
  Json := TJsonBuilder.Create;
  try
    Json
      .BeginArray('itens')
        .BeginObject          // abre objeto dentro do array
          .Add('a', 1)
        .EndObjectToArray     // fecha objeto e volta ao array (não ao pai JSON)
        .BeginObject
          .Add('a', 2)
        .EndObjectToArray
      .EndArray;

    Writeln(Json.ToPrettyString);
    // {
    //   "itens": [
    //     { "a": 1 },
    //     { "a": 2 }
    //   ]
    // }
  finally
    Json.Free;
  end;
end;
```

### Arrays simples com BeginArray / EndArray

```pascal
var
  Json: TJsonBuilder;
begin
  Json := TJsonBuilder.Create;
  try
    Json
      .Add('produto', 'Notebook')
      .BeginArray('tags')
        .Add('eletrônico')
        .Add('importado')
        .Add('promoção')
      .EndArray
      .BeginArray('precos_historico')
        .Add(3500.00)
        .Add(3200.00)
        .Add(2999.90)
      .EndArray;

    Writeln(Json.ToPrettyString);
  finally
    Json.Free;
  end;
end;
```

### Array de objetos

```pascal
var
  Json: TJsonBuilder;
begin
  Json := TJsonBuilder.Create;
  try
    Json
      .Add('pedido', 1001)
      .BeginArray('itens')
        .BeginObject
          .Add('produto', 'Mouse Gamer')
          .Add('ncm', '84716053')
          .Add('cfop', 5102)
          .Add('quantidade', 2)
          .Add('valor_unit', 89.90)
        .EndObject
        .BeginObject
          .Add('produto', 'Teclado Mecânico')
          .Add('ncm', '84716054')
          .Add('cfop', 5102)
          .Add('quantidade', 1)
          .Add('valor_unit', 259.90)
        .EndObject
      .EndArray;

    Writeln(Json.ToPrettyString);
  finally
    Json.Free;
  end;
end;
```

### Array de objetos com AddObject (callback)

Perfeito para loops:

```pascal
var
  Json: TJsonBuilder;
  I: Integer;
  Produtos: array[0..2] of string;
  Precos: array[0..2] of Double;
begin
  Produtos[0] := 'Mouse';     Precos[0] := 49.90;
  Produtos[1] := 'Teclado';   Precos[1] := 129.90;
  Produtos[2] := 'Monitor';   Precos[2] := 1299.90;

  Json := TJsonBuilder.Create;
  try
    Json.Add('pedido', 1001);

    Json.AddArray('itens', procedure(Arr: TJsonArrayBuilder)
      var
        J: Integer;
      begin
        for J := 0 to 2 do
          Arr.AddObject(procedure(Item: TJsonBuilder)
            begin
              Item
                .Add('produto', Produtos[J])
                .Add('preco', Precos[J])
                .Add('seq', J + 1);
            end);
      end);

    Writeln(Json.ToPrettyString);
  finally
    Json.Free;
  end;
end;
```

### Arrays aninhados (array dentro de array)

```pascal
var
  Json: TJsonBuilder;
begin
  Json := TJsonBuilder.Create;
  try
    Json
      .Add('tipo', 'matriz')
      .BeginArray('dados')
        .BeginArray
          .Add(1).Add(2).Add(3)
        .EndArrayToArray
        .BeginArray
          .Add(4).Add(5).Add(6)
        .EndArrayToArray
        .BeginArray
          .Add(7).Add(8).Add(9)
        .EndArrayToArray
      .EndArray;

    Writeln(Json.ToPrettyString);
    // {
    //   "tipo": "matriz",
    //   "dados": [
    //     [1, 2, 3],
    //     [4, 5, 6],
    //     [7, 8, 9]
    //   ]
    // }
  finally
    Json.Free;
  end;
end;
```

### Edição de chaves existentes

```pascal
var
  Json: TJsonBuilder;
begin
  Json := TJsonBuilder.Create;
  try
    Json
      .Add('nome', 'Produto A')
      .Add('preco', 100.00)
      .Add('ativo', True);

    // Altera valores existentes
    Json
      .SetValue('nome', 'Produto B')
      .SetValue('preco', 150.00)
      .SetValue('ativo', False)
      .SetNull('preco');  // torna null

    Writeln(Json.ToPrettyString);
    // {
    //   "nome": "Produto B",
    //   "preco": null,
    //   "ativo": false
    // }
  finally
    Json.Free;
  end;
end;
```

### Remoção de chaves

```pascal
var
  Json: TJsonBuilder;
begin
  Json := TJsonBuilder.Create;
  try
    Json
      .Add('a', 1)
      .Add('b', 2)
      .Add('c', 3)
      .Remove('b');

    Writeln(Json.ToPrettyString);
    // { "a": 1, "c": 3 }
  finally
    Json.Free;
  end;
end;
```

### Verificações

```pascal
var
  Json: TJsonBuilder;
begin
  Json := TJsonBuilder.Create;
  try
    Json
      .Add('nome', 'Teste')
      .AddNull('obs');

    Writeln(Json.Contains('nome'));   // True
    Writeln(Json.Contains('email'));  // False
    Writeln(Json.IsNull('obs'));      // True
    Writeln(Json.IsNull('nome'));     // False
    Writeln(Json.Count);             // 2

    for var Key in Json.Keys do
      Writeln(Key);  // nome, obs
  finally
    Json.Free;
  end;
end;
```

### Adição de objetos/arrays externos (clone)

```pascal
var
  Json: TJsonBuilder;
  ExternalObj: TJSONObject;
begin
  ExternalObj := TJSONObject.Create;
  try
    ExternalObj.AddPair('chave', 'valor');

    Json := TJsonBuilder.Create;
    try
      Json.AddRawObject('externo', ExternalObj);
      // Clona internamente, sem double-free
      Writeln(Json.ToPrettyString);
    finally
      Json.Free;
    end;
  finally
    ExternalObj.Free;
  end;
end;
```

---

## TJsonReader — Leitura de JSON

### Leitura simples com tipos

```pascal
var
  Reader: TJsonReader;
begin
  Reader := TJsonReader.Create('{"nome":"Mouse","preco":49.9,"qtd":10,"ativo":true}');
  try
    Writeln(Reader.StringAt('nome'));      // Mouse
    Writeln(Reader.FloatAt('preco'));      // 49.9
    Writeln(Reader.IntAt('qtd'));          // 10
    Writeln(Reader.BoolAt('ativo'));       // True
  finally
    Reader.Free;
  end;
end;
```

### Valores default para chaves inexistentes

```pascal
var
  Reader: TJsonReader;
begin
  Reader := TJsonReader.Create('{"nome":"Mouse"}');
  try
    Writeln(Reader.StringAt('email', 'nao informado'));  // nao informado
    Writeln(Reader.IntAt('estoque', 0));                 // 0
    Writeln(Reader.FloatAt('peso', 0.5));                // 0.5
    Writeln(Reader.BoolAt('ativo', True));               // True
  finally
    Reader.Free;
  end;
end;
```

### Navegação com dot-notation

```pascal
const
  JSON_STR =
    '{' +
    '  "pedido": 1001,' +
    '  "cliente": {' +
    '    "nome": "João",' +
    '    "endereco": {' +
    '      "cidade": "São Roque",' +
    '      "uf": "SP"' +
    '    }' +
    '  },' +
    '  "itens": [' +
    '    {"produto": "Mouse", "preco": 49.9},' +
    '    {"produto": "Teclado", "preco": 129.9}' +
    '  ]' +
    '}';
var
  Reader: TJsonReader;
begin
  Reader := TJsonReader.Create(JSON_STR);
  try
    // Acesso direto com dot-notation
    Writeln(Reader.IntAt('pedido'));                    // 1001
    Writeln(Reader.StringAt('cliente.nome'));           // João
    Writeln(Reader.StringAt('cliente.endereco.cidade'));// São Roque
    Writeln(Reader.StringAt('cliente.endereco.uf'));    // SP

    // Acesso a arrays por índice
    Writeln(Reader.StringAt('itens[0].produto'));       // Mouse
    Writeln(Reader.FloatAt('itens[0].preco'));          // 49.9
    Writeln(Reader.StringAt('itens[1].produto'));       // Teclado
  finally
    Reader.Free;
  end;
end;
```

### Verificações de existência e null

```pascal
var
  Reader: TJsonReader;
begin
  Reader := TJsonReader.Create('{"nome":"Teste","obs":null}');
  try
    Writeln(Reader.ExistsAt('nome'));      // True
    Writeln(Reader.ExistsAt('email'));     // False
    Writeln(Reader.IsNullAt('obs'));       // True
    Writeln(Reader.IsNullAt('nome'));      // False
    Writeln(Reader.IsNullAt('inexiste')); // True (inexistente = null)
  finally
    Reader.Free;
  end;
end;
```

### Iteração em array com ForEachObjectInArray

```pascal
var
  Reader: TJsonReader;
begin
  Reader := TJsonReader.Create(
    '{"itens":[' +
    '  {"produto":"Mouse","preco":49.9},' +
    '  {"produto":"Teclado","preco":129.9},' +
    '  {"produto":"Monitor","preco":1299.9}' +
    ']}'
  );
  try
    Writeln('Total de itens: ', Reader.ArrayCount('itens'));

    Reader.ForEachObjectInArray('itens',
      procedure(I: Integer; Item: TJsonReader)
      begin
        Writeln(Format('  [%d] %s - R$ %.2f', [
          I,
          Item.StringAt('produto'),
          Item.FloatAt('preco')
        ]));
      end);

    // Saída:
    // Total de itens: 3
    //   [0] Mouse - R$ 49,90
    //   [1] Teclado - R$ 129,90
    //   [2] Monitor - R$ 1299,90
  finally
    Reader.Free;
  end;
end;
```

### Iteração em array com ForEachInArray (valores simples)

```pascal
var
  Reader: TJsonReader;
begin
  Reader := TJsonReader.Create('{"tags":["eletrônico","importado","promoção"]}');
  try
    Reader.ForEachInArray('tags',
      procedure(I: Integer; Val: TJSONValue)
      begin
        Writeln(Format('  Tag %d: %s', [I, Val.Value]));
      end);
  finally
    Reader.Free;
  end;
end;
```

### Sub-objeto como reader independente

```pascal
var
  Reader, SubReader: TJsonReader;
begin
  Reader := TJsonReader.Create(
    '{"emitente":{"cnpj":"12345678000199","endereco":{"cidade":"São Roque","uf":"SP"}}}'
  );
  try
    SubReader := Reader.ObjectAt('emitente');
    try
      Writeln(SubReader.StringAt('cnpj'));              // 12345678000199
      Writeln(SubReader.StringAt('endereco.cidade'));   // São Roque
      Writeln(SubReader.StringAt('endereco.uf'));       // SP

      // Listar chaves do sub-objeto
      for var Key in SubReader.KeysAt('') do
        Writeln('  Chave: ', Key);  // cnpj, endereco
    finally
      SubReader.Free;  // Obrigatório! Mas não destrói os dados do Reader pai
    end;
  finally
    Reader.Free;
  end;
end;
```

### Acesso individual a itens do array

```pascal
var
  Reader, ItemReader: TJsonReader;
begin
  Reader := TJsonReader.Create(
    '{"itens":[{"nome":"A","valor":10},{"nome":"B","valor":20}]}'
  );
  try
    // Por string com índice
    Writeln(Reader.ArrayStringAt('itens', 0));  // retorna o JSON do objeto como string

    // Como reader tipado
    ItemReader := Reader.ArrayObjectAt('itens', 1);
    try
      Writeln(ItemReader.StringAt('nome'));   // B
      Writeln(ItemReader.IntAt('valor'));     // 20
    finally
      ItemReader.Free;
    end;
  finally
    Reader.Free;
  end;
end;
```

### Parse seguro com TryParse

```pascal
var
  Reader: TJsonReader;
begin
  if TJsonReader.TryParse('{"valido": true}', Reader) then
  try
    Writeln(Reader.BoolAt('valido'));  // True
  finally
    Reader.Free;
  end
  else
    Writeln('JSON inválido!');

  // String inválida
  if not TJsonReader.TryParse('isso não é json', Reader) then
    Writeln('Falhou como esperado');
end;
```

### Listar chaves de sub-objetos

```pascal
var
  Reader: TJsonReader;
  Chaves: TArray<string>;
begin
  Reader := TJsonReader.Create(
    '{"config":{"tema":"dark","idioma":"pt-BR","fonte_size":14}}'
  );
  try
    Chaves := Reader.KeysAt('config');
    for var K in Chaves do
      Writeln(K);  // tema, idioma, fonte_size
  finally
    Reader.Free;
  end;
end;
```

---

## Cenário Completo: Montagem de NFC-e

```pascal
var
  Json: TJsonBuilder;
begin
  Json := TJsonBuilder.Create;
  try
    Json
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
        .EndObject
        .BeginObject
          .Add('nItem', 2)
          .BeginObject('prod')
            .Add('cProd', '002')
            .Add('xProd', 'Teclado Mecânico')
            .Add('NCM', '84716054')
            .Add('CFOP', 5102)
            .Add('qCom', '1.0000', jtFloat)
            .Add('vUnCom', '259.90', jtFloat)
            .Add('vProd', '259.90', jtFloat)
          .EndObject
        .EndObject
      .EndArray
      .BeginObject('total')
        .BeginObject('ICMSTot')
          .Add('vBC', '439.70', jtFloat)
          .Add('vICMS', '79.15', jtFloat)
          .Add('vProd', '439.70', jtFloat)
          .Add('vNF', '439.70', jtFloat)
        .EndObject
      .EndObject
      .BeginObject('pag')
        .BeginArray('detPag')
          .BeginObject
            .Add('tPag', '01')
            .Add('vPag', '439.70', jtFloat)
          .EndObject
        .EndArray
      .EndObject;

    Writeln(Json.ToPrettyString);
  finally
    Json.Free;
  end;
end;
```

## Cenário Completo: Leitura de resposta de API REST

```pascal
const
  API_RESPONSE =
    '{' +
    '  "status": 200,' +
    '  "success": true,' +
    '  "data": {' +
    '    "total_registros": 3,' +
    '    "pagina": 1,' +
    '    "clientes": [' +
    '      {"id": 1, "nome": "Maria", "saldo": 1500.50, "ativo": true},' +
    '      {"id": 2, "nome": "Pedro", "saldo": 320.00, "ativo": true},' +
    '      {"id": 3, "nome": "Ana", "saldo": 0.0, "ativo": false}' +
    '    ]' +
    '  },' +
    '  "errors": null' +
    '}';
var
  Reader: TJsonReader;
begin
  Reader := TJsonReader.Create(API_RESPONSE);
  try
    // Verificar status
    if Reader.IntAt('status') <> 200 then
    begin
      Writeln('Erro na API');
      Exit;
    end;

    // Dados da paginação
    Writeln('Total: ', Reader.IntAt('data.total_registros'));
    Writeln('Página: ', Reader.IntAt('data.pagina'));

    // Verificar se tem erros
    if Reader.IsNullAt('errors') then
      Writeln('Sem erros');

    // Iterar clientes
    Reader.ForEachObjectInArray('data.clientes',
      procedure(I: Integer; Cliente: TJsonReader)
      begin
        Writeln(Format('  ID: %d | Nome: %s | Saldo: R$ %.2f | Ativo: %s', [
          Cliente.IntAt('id'),
          Cliente.StringAt('nome'),
          Cliente.FloatAt('saldo'),
          BoolToStr(Cliente.BoolAt('ativo'), True)
        ]));
      end);

    // Acesso direto por índice
    Writeln('Primeiro cliente: ', Reader.StringAt('data.clientes[0].nome'));
    Writeln('Saldo do terceiro: ', Reader.FloatAt('data.clientes[2].saldo'):0:2);
  finally
    Reader.Free;
  end;
end;
```

---

## Aliases de Exportação

Todas as três classes (`TJsonBuilder`, `TJsonArrayBuilder` e `TJsonReader`) oferecem aliases curtos além dos métodos principais:

| Método longo | Alias curto |
|---|---|
| `ToJsonString` | `AsJson` |
| `ToPrettyString` | `AsPretty` |

```pascal
var
  Json: TJsonBuilder;
begin
  Json := TJsonBuilder.Create;
  try
    Json.Add('x', 1).Add('y', 2);

    Writeln(Json.AsJson);        // {"x":1,"y":2}
    Writeln(Json.AsPretty);      // formatado com 2 espaços (padrão)
    Writeln(Json.AsPretty(4));   // formatado com 4 espaços
  finally
    Json.Free;
  end;
end;
```

---

## Funções Utilitárias

```pascal
// Pretty print de qualquer TJSONValue
var
  Obj: TJSONObject;
begin
  Obj := TJSONObject.Create;
  try
    Obj.AddPair('teste', '123');
    Writeln(JsonPrettyPrint(Obj));
  finally
    Obj.Free;
  end;
end;

// Parse rápido de string para TJSONValue (caller deve dar Free)
var
  Val: TJSONValue;
begin
  Val := JsonFromString('{"chave": "valor"}');
  try
    Writeln(Val.ToString);
  finally
    Val.Free;
  end;
end;
```

---

## Gerenciamento de Memória

A lib foi projetada para **zero vazamento de memória**:

- **`TJsonBuilder` e `TJsonArrayBuilder`**: só o builder raiz precisa de `try/finally`. Sub-builders criados por `BeginObject`/`BeginArray` são liberados automaticamente pelo `EndObject`/`EndArray`.
- **`AddObject`/`AddArray` com callback**: o sub-builder é criado e destruído internamente pela lib.
- **`AddRawObject`/`AddRawArray`**: clonam o objeto/array recebido, evitando double-free.
- **`TJsonReader.ObjectAt`/`ArrayObjectAt`**: retornam um reader que **precisa de Free**, mas **não destroem** os dados do reader pai.
- **`ForEachObjectInArray`**: o reader do callback é gerenciado automaticamente.

```pascal
// ✅ Correto - só o raiz precisa de Free
Json := TJsonBuilder.Create;
try
  Json
    .BeginObject('sub')     // sub-builder criado
      .Add('x', 1)
    .EndObject              // sub-builder liberado automaticamente
    .BeginArray('arr')      // array builder criado
      .Add('a')
    .EndArray;              // array builder liberado automaticamente
finally
  Json.Free;               // libera tudo
end;

// ✅ Correto - ObjectAt precisa de Free separado
SubReader := Reader.ObjectAt('config');
try
  Writeln(SubReader.StringAt('tema'));
finally
  SubReader.Free;
end;

// ✅ Correto - ForEach gerencia o reader do callback
Reader.ForEachObjectInArray('itens',
  procedure(I: Integer; Item: TJsonReader)
  begin
    // Item é liberado automaticamente ao sair do callback
    Writeln(Item.StringAt('nome'));
  end);
```

---

## Licença

MIT License

## Autor

WLL Sistemas
