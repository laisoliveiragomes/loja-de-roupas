USE loja_roupas;
SET NAMES utf8mb4;

INSERT INTO perfil (nome, descricao)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100)
SELECT
    CASE n
        WHEN 1 THEN 'Administrador'
        WHEN 2 THEN 'Gerente'
        WHEN 3 THEN 'Vendedor'
        WHEN 4 THEN 'Estoquista'
        WHEN 5 THEN 'Caixa'
        ELSE CONCAT('Perfil Operacional ', LPAD(n, 3, '0'))
    END,
    CONCAT('Descricao das permissoes do perfil ', LPAD(n, 3, '0'))
FROM seq;

INSERT INTO categoria (nome, descricao)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100)
SELECT
    CONCAT(
        ELT(((n - 1) % 10) + 1, 'Camisetas', 'Calcas Jeans', 'Vestidos', 'Jaquetas', 'Camisas', 'Bermudas', 'Saias', 'Moletons', 'Blazers', 'Acessorios'),
        ' - Linha ', LPAD(n, 3, '0')
    ),
    CONCAT('Colecao de vestuario da categoria ', LPAD(n, 3, '0'))
FROM seq;

INSERT INTO fornecedor (razao_social, cnpj, telefone, email, logradouro, numero, complemento, bairro, cidade, uf, cep, ativo)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100)
SELECT
    CONCAT('Confeccoes e Textil ', LPAD(n, 3, '0'), ' Ltda'),
    CONCAT(LPAD(10000000 + n, 8, '0'), '0001', LPAD(10 + (n % 89), 2, '0')),
    CONCAT('2898', LPAD(n, 7, '0')),
    CONCAT('contato', LPAD(n, 3, '0'), '@fornecedor', LPAD(n, 3, '0'), '.com.br'),
    CONCAT('Rua Comercial ', n),
    CAST(100 + n AS CHAR),
    IF(n % 2 = 0, CONCAT('Galpao ', (n % 5) + 1), NULL),
    'Centro',
    ELT(((n - 1) % 5) + 1, 'Alegre', 'Vitoria', 'Vila Velha', 'Sao Paulo', 'Belo Horizonte'),
    ELT(((n - 1) % 5) + 1, 'ES', 'ES', 'ES', 'SP', 'MG'),
    CONCAT('29500', LPAD(100 + n, 3, '0')),
    IF(n <= 95, TRUE, FALSE)
FROM seq;

INSERT INTO cliente (nome, cpf, telefone, email, data_nascimento, logradouro, numero, complemento, bairro, cidade, uf, cep, ativo)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100)
SELECT
    CONCAT(
        ELT(((n - 1) % 10) + 1, 'Lucas', 'Ana', 'Mateus', 'Juliana', 'Rafael', 'Camila', 'Pedro', 'Fernanda', 'Bruno', 'Beatriz'),
        ' ',
        ELT(((n - 1) % 8) + 1, 'Silva', 'Santos', 'Oliveira', 'Souza', 'Pereira', 'Costa', 'Almeida', 'Ferreira'),
        ' ', LPAD(n, 3, '0')
    ),
    LPAD(10000000000 + n * 137, 11, '0'),
    CONCAT('2799', LPAD(n, 7, '0')),
    CONCAT('cliente', LPAD(n, 3, '0'), '@email.com.br'),
    DATE_ADD('1980-01-01', INTERVAL n * 90 DAY),
    CONCAT('Rua Residencial ', n),
    CAST(10 + n AS CHAR),
    IF(n % 3 = 0, CONCAT('Apto ', 100 + n), NULL),
    'Centro',
    ELT(((n - 1) % 5) + 1, 'Alegre', 'Cachoeiro de Itapemirim', 'Vitoria', 'Vila Velha', 'Serra'),
    'ES',
    CONCAT('29100', LPAD(100 + n, 3, '0')),
    IF(n <= 96, TRUE, FALSE)
FROM seq;

INSERT INTO forma_pagamento (nome, permite_parcelamento)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100)
SELECT
    CASE n
        WHEN 1 THEN 'Dinheiro'
        WHEN 2 THEN 'PIX'
        WHEN 3 THEN 'Cartao Debito'
        WHEN 4 THEN 'Cartao Credito Visa'
        WHEN 5 THEN 'Cartao Credito Master'
        ELSE CONCAT('Forma Pagamento ', LPAD(n, 3, '0'))
    END,
    IF(n >= 4 AND n % 2 = 0, TRUE, FALSE)
FROM seq;

INSERT INTO funcionario (nome, cpf, telefone, email, cargo, data_admissao, login, senha_hash, id_perfil, tentativas_falhas, ativo)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100)
SELECT
    CONCAT('Funcionario ', LPAD(n, 3, '0')),
    LPAD(20000000000 + n * 193, 11, '0'),
    CONCAT('2899', LPAD(n, 7, '0')),
    CONCAT('func', LPAD(n, 3, '0'), '@lojaroupas.com.br'),
    CASE WHEN n <= 5 THEN 'Administrador' WHEN n <= 15 THEN 'Gerente' ELSE ELT(((n - 1) % 3) + 1, 'Vendedor', 'Estoquista', 'Caixa') END,
    DATE_ADD('2021-01-01', INTERVAL n * 15 DAY),
    CONCAT('func_', LPAD(n, 3, '0')),
    SHA2(CONCAT('senha_segura_', n), 256),
    CASE WHEN n <= 5 THEN 1 WHEN n <= 15 THEN 2 ELSE ((n - 1) % 3) + 3 END,
    IF(n <= 95, n % 3, 5),
    IF(n <= 95, TRUE, FALSE)
FROM seq;

INSERT INTO produto (codigo, nome, descricao, marca, id_categoria, id_fornecedor, preco_custo, preco_venda, ativo)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100)
SELECT
    CONCAT('PRD-', LPAD(n, 4, '0')),
    CONCAT(ELT(((n - 1) % 5) + 1, 'Camiseta Algodao', 'Calca Jeans Slim', 'Vestido Midi', 'Jaqueta Sarja', 'Camisa Linho'), ' Modelo ', LPAD(n, 3, '0')),
    CONCAT('Peca de vestuario colecao 2026 referencia ', LPAD(n, 3, '0')),
    ELT(((n - 1) % 4) + 1, 'UrbanStyle', 'VentoSul', 'Capixaba Wear', 'ModaViva'),
    n,
    n,
    ROUND(30.00 + (n % 20) * 5.00, 2),
    ROUND((30.00 + (n % 20) * 5.00) * 2.10, 2),
    IF(n <= 97, TRUE, FALSE)
FROM seq;

INSERT INTO variacao_produto (id_produto, tamanho, cor, codigo_barras, quantidade_estoque, estoque_minimo, ativo)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100)
SELECT
    n,
    ELT(((n - 1) % 5) + 1, 'PP', 'P', 'M', 'G', 'GG'),
    ELT(((n - 1) % 5) + 1, 'Preto', 'Branco', 'Azul Marinho', 'Bege', 'Verde Musgo'),
    CONCAT('7891000', LPAD(n, 6, '0')),
    20 + (n % 30),
    5 + (n % 10),
    TRUE
FROM seq;

INSERT INTO entrada_estoque (data_entrada, id_fornecedor, nota_fiscal, id_funcionario)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100)
SELECT
    DATE_ADD('2026-01-05', INTERVAL n * 2 DAY),
    n,
    CONCAT('3226011000000155001000000001100000', LPAD(n, 10, '0')),
    16 + (n % 80)
FROM seq;

INSERT INTO item_entrada (id_entrada, id_variacao, quantidade, custo_unitario)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100)
SELECT
    n,
    n,
    10 + (n % 20),
    ROUND(30.00 + (n % 20) * 5.00, 2)
FROM seq;

INSERT INTO venda (data_hora, id_cliente, id_funcionario, status, tipo_desconto, valor_desconto, id_gerente_autorizador, valor_total)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 210)
SELECT
    DATE_ADD('2026-02-01 09:00:00', INTERVAL n * 12 HOUR),
    IF(n % 15 = 0, NULL, ((n - 1) % 100) + 1),
    16 + (n % 80),
    CASE WHEN n <= 105 THEN 'CONCLUIDA' WHEN n <= 205 THEN 'CANCELADA' ELSE 'ABERTA' END,
    IF(n % 4 = 0, 'PERCENTUAL', NULL),
    IF(n % 4 = 0, 10.00, NULL),
    IF(n % 4 = 0, 6 + (n % 10), NULL),
    ROUND(120.00 + (n % 50) * 4.50, 2)
FROM seq;

INSERT INTO item_venda (id_venda, id_variacao, quantidade, preco_unitario, tipo_desconto, valor_desconto, id_gerente_autorizador)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 210)
SELECT
    n,
    ((n - 1) % 100) + 1,
    1 + (n % 3),
    ROUND(65.00 + (n % 20) * 10.00, 2),
    IF(n % 8 = 0, 'VALOR', NULL),
    IF(n % 8 = 0, 5.00, NULL),
    IF(n % 8 = 0, 6 + (n % 10), NULL)
FROM seq;

INSERT INTO pagamento (id_venda, id_forma_pagamento, valor_pago, numero_parcelas)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 105)
SELECT
    n,
    ((n - 1) % 10) + 1,
    ROUND(120.00 + (n % 50) * 4.50, 2),
    IF(((n - 1) % 10) + 1 >= 4 AND (((n - 1) % 10) + 1) % 2 = 0, 1 + (n % 3), 1)
FROM seq;

INSERT INTO cancelamento_venda (id_venda, data_hora, motivo, id_gerente)
WITH RECURSIVE seq(n) AS (SELECT 106 UNION ALL SELECT n + 1 FROM seq WHERE n < 205)
SELECT
    n,
    DATE_ADD('2026-02-01 09:15:00', INTERVAL n * 12 HOUR),
    ELT(((n - 1) % 3) + 1, 'Desistencia do cliente no caixa.', 'Erro na digitacao dos itens.', 'Pagamento recusado pela operadora.'),
    6 + (n % 10)
FROM seq;

INSERT INTO troca_devolucao (id_venda_original, tipo, motivo, data_hora, tipo_reembolso, valor_reembolso, id_funcionario)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100)
SELECT
    n,
    IF(n % 2 = 1, 'TROCA', 'DEVOLUCAO'),
    IF(n % 2 = 1, 'Tamanho nao serviu adequadamente.', 'Devolucao solicitada dentro do prazo.'),
    DATE_ADD('2026-02-04 10:00:00', INTERVAL n * 12 HOUR),
    IF(n % 2 = 1, 'CREDITO', 'ESTORNO'),
    ROUND(65.00 + (n % 20) * 10.00, 2),
    16 + (n % 80)
FROM seq;

INSERT INTO item_troca_devolucao (id_troca_devolucao, id_item_venda, quantidade)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100)
SELECT n, n, 1 FROM seq;

INSERT INTO movimentacao_estoque (id_variacao, tipo_movimentacao, quantidade, data_hora, id_entrada, id_venda, id_troca_devolucao)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 120)
SELECT
    ((n - 1) % 100) + 1,
    CASE
        WHEN n <= 40 THEN 'ENTRADA'
        WHEN n <= 80 THEN 'VENDA'
        WHEN n <= 100 THEN 'CANCELAMENTO'
        WHEN n % 2 = 1 THEN 'TROCA'
        ELSE 'DEVOLUCAO'
    END,
    1 + (n % 5),
    DATE_ADD('2026-02-01 10:00:00', INTERVAL n * 6 HOUR),
    IF(n <= 40, n, NULL),
    CASE WHEN n BETWEEN 41 AND 80 THEN n - 40 WHEN n BETWEEN 81 AND 100 THEN n + 25 ELSE NULL END,
    IF(n > 100, n - 100, NULL)
FROM seq;

INSERT INTO log_operacao (id_funcionario, tipo_operacao, tabela_afetada, id_registro_afetado, data_hora, detalhe)
WITH RECURSIVE seq(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM seq WHERE n < 100)
SELECT
    CASE WHEN n <= 40 THEN 16 + (n % 80) WHEN n <= 70 THEN 6 + (n % 10) ELSE 1 + (n % 5) END,
    CASE WHEN n <= 40 THEN 'VENDA' WHEN n <= 70 THEN 'CANCELAMENTO' WHEN n <= 85 THEN 'ALTERACAO_PRECO' ELSE 'EXCLUSAO' END,
    CASE WHEN n <= 70 THEN 'venda' WHEN n <= 85 THEN 'produto' ELSE 'cliente' END,
    IF(n BETWEEN 41 AND 70, n + 65, n),
    DATE_ADD('2026-02-01 11:00:00', INTERVAL n * 10 HOUR),
    CONCAT('Registro de auditoria automatica #', LPAD(n, 3, '0'))
FROM seq;

SELECT 'perfil' AS tabela, COUNT(*) AS total FROM perfil
UNION ALL SELECT 'categoria', COUNT(*) FROM categoria
UNION ALL SELECT 'fornecedor', COUNT(*) FROM fornecedor
UNION ALL SELECT 'cliente', COUNT(*) FROM cliente
UNION ALL SELECT 'forma_pagamento', COUNT(*) FROM forma_pagamento
UNION ALL SELECT 'funcionario', COUNT(*) FROM funcionario
UNION ALL SELECT 'produto', COUNT(*) FROM produto
UNION ALL SELECT 'variacao_produto', COUNT(*) FROM variacao_produto
UNION ALL SELECT 'entrada_estoque', COUNT(*) FROM entrada_estoque
UNION ALL SELECT 'item_entrada', COUNT(*) FROM item_entrada
UNION ALL SELECT 'venda', COUNT(*) FROM venda
UNION ALL SELECT 'item_venda', COUNT(*) FROM item_venda
UNION ALL SELECT 'pagamento', COUNT(*) FROM pagamento
UNION ALL SELECT 'cancelamento_venda', COUNT(*) FROM cancelamento_venda
UNION ALL SELECT 'troca_devolucao', COUNT(*) FROM troca_devolucao
UNION ALL SELECT 'item_troca_devolucao', COUNT(*) FROM item_troca_devolucao
UNION ALL SELECT 'movimentacao_estoque', COUNT(*) FROM movimentacao_estoque
UNION ALL SELECT 'log_operacao', COUNT(*) FROM log_operacao;