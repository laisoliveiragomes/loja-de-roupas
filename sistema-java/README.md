# Sistema de Gerenciamento para Loja de Roupas - Modulo Produtos (CRUD)

Trabalho de Banco de Dados 

Programa em Java que realiza as operacoes CRUD (cadastrar, consultar, atualizar e excluir)
sobre a tabela `produto` do banco `loja_roupas`, usando JDBC e MySQL.

## Tecnologias

- Java 21 (compilado com JDK 25)
- Maven
- MySQL 8.0
- JDBC (mysql-connector-j 9.1.0)
- Swing (interface grafica) e menu de console

## Funcionalidades

- Listar todos os produtos
- Buscar por id (console) ou por nome/codigo (tela)
- Cadastrar produto, escolhendo categoria e fornecedor em uma lista
- Editar produto
- Excluir produto (o banco impede a exclusao de produtos com variacoes ligadas,
  e o sistema mostra uma mensagem explicando)

## Validacoes

- Codigo, nome e marca obrigatorios, com tamanho maximo
- Preco de custo maior ou igual a zero e preco de venda maior que zero
- Codigo unico (mensagem amigavel se repetido)

## Estrutura

| Classe | Funcao |
|---|---|
| `Conexao` | Abre a conexao JDBC com o MySQL |
| `Produto`, `Categoria`, `Fornecedor` | Classes modelo (uma linha de tabela = um objeto) |
| `ProdutoDAO` | SQL do CRUD de produtos |
| `CategoriaDAO`, `FornecedorDAO` | Listam as opcoes dos seletores |
| `Main` | Menu de console |
| `TelaProdutos` | Interface grafica Swing |
