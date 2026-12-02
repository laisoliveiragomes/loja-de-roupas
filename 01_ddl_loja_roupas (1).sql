DROP DATABASE IF EXISTS loja_roupas;
CREATE DATABASE loja_roupas
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE loja_roupas;

CREATE TABLE perfil (
    id_perfil   INT          NOT NULL AUTO_INCREMENT,
    nome        VARCHAR(30)  NOT NULL,
    descricao   VARCHAR(255) NULL,
    CONSTRAINT pk_perfil PRIMARY KEY (id_perfil),
    CONSTRAINT uq_perfil_nome UNIQUE (nome)
) ENGINE = InnoDB;

CREATE TABLE categoria (
    id_categoria INT          NOT NULL AUTO_INCREMENT,
    nome         VARCHAR(50)  NOT NULL,
    descricao    VARCHAR(255) NULL,
    CONSTRAINT pk_categoria PRIMARY KEY (id_categoria),
    CONSTRAINT uq_categoria_nome UNIQUE (nome)
) ENGINE = InnoDB;

CREATE TABLE fornecedor (
    id_fornecedor INT          NOT NULL AUTO_INCREMENT,
    razao_social  VARCHAR(150) NOT NULL,
    cnpj          CHAR(14)     NOT NULL,
    telefone      VARCHAR(11)  NULL,
    email         VARCHAR(254) NULL,
    logradouro    VARCHAR(150) NULL,
    numero        VARCHAR(10)  NULL,
    complemento   VARCHAR(60)  NULL,
    bairro        VARCHAR(60)  NULL,
    cidade        VARCHAR(60)  NULL,
    uf            CHAR(2)      NULL,
    cep           CHAR(8)      NULL,
    ativo         BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_fornecedor PRIMARY KEY (id_fornecedor),
    CONSTRAINT uq_fornecedor_cnpj UNIQUE (cnpj),
    CONSTRAINT ck_fornecedor_cnpj     CHECK (REGEXP_LIKE(cnpj, '^[0-9A-Z]{12}[0-9]{2}$', 'c')),
    CONSTRAINT ck_fornecedor_telefone CHECK (telefone IS NULL OR REGEXP_LIKE(telefone, '^[0-9]{10,11}$')),
    CONSTRAINT ck_fornecedor_email    CHECK (email IS NULL OR email LIKE '%_@_%._%'),
    CONSTRAINT ck_fornecedor_uf       CHECK (uf IS NULL OR REGEXP_LIKE(uf, '^[A-Z]{2}$', 'c')),
    CONSTRAINT ck_fornecedor_cep      CHECK (cep IS NULL OR REGEXP_LIKE(cep, '^[0-9]{8}$'))
) ENGINE = InnoDB;

CREATE TABLE cliente (
    id_cliente      INT          NOT NULL AUTO_INCREMENT,
    nome            VARCHAR(150) NOT NULL,
    cpf             CHAR(11)     NOT NULL,
    telefone        VARCHAR(11)  NULL,
    email           VARCHAR(254) NULL,
    data_nascimento DATE         NULL,
    logradouro      VARCHAR(150) NULL,
    numero          VARCHAR(10)  NULL,
    complemento     VARCHAR(60)  NULL,
    bairro          VARCHAR(60)  NULL,
    cidade          VARCHAR(60)  NULL,
    uf              CHAR(2)      NULL,
    cep             CHAR(8)      NULL,
    ativo           BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_cliente PRIMARY KEY (id_cliente),
    CONSTRAINT uq_cliente_cpf UNIQUE (cpf),
    CONSTRAINT ck_cliente_cpf      CHECK (REGEXP_LIKE(cpf, '^[0-9]{11}$')),
    CONSTRAINT ck_cliente_telefone CHECK (telefone IS NULL OR REGEXP_LIKE(telefone, '^[0-9]{10,11}$')),
    CONSTRAINT ck_cliente_email    CHECK (email IS NULL OR email LIKE '%_@_%._%'),
    CONSTRAINT ck_cliente_uf       CHECK (uf IS NULL OR REGEXP_LIKE(uf, '^[A-Z]{2}$', 'c')),
    CONSTRAINT ck_cliente_cep      CHECK (cep IS NULL OR REGEXP_LIKE(cep, '^[0-9]{8}$'))
) ENGINE = InnoDB;

CREATE TABLE forma_pagamento (
    id_forma_pagamento   INT         NOT NULL AUTO_INCREMENT,
    nome                 VARCHAR(30) NOT NULL,
    permite_parcelamento BOOLEAN     NOT NULL DEFAULT FALSE,
    CONSTRAINT pk_forma_pagamento PRIMARY KEY (id_forma_pagamento),
    CONSTRAINT uq_forma_pagamento_nome UNIQUE (nome)
) ENGINE = InnoDB;

CREATE TABLE funcionario (
    id_funcionario    INT              NOT NULL AUTO_INCREMENT,
    nome              VARCHAR(150)     NOT NULL,
    cpf               CHAR(11)         NOT NULL,
    telefone          VARCHAR(11)      NULL,
    email             VARCHAR(254)     NULL,
    cargo             VARCHAR(50)      NOT NULL,
    data_admissao     DATE             NOT NULL,
    login             VARCHAR(50)      NOT NULL,
    senha_hash        VARCHAR(255)     NOT NULL,
    id_perfil         INT              NOT NULL,
    tentativas_falhas TINYINT UNSIGNED NOT NULL DEFAULT 0,
    ativo             BOOLEAN          NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_funcionario PRIMARY KEY (id_funcionario),
    CONSTRAINT uq_funcionario_cpf   UNIQUE (cpf),
    CONSTRAINT uq_funcionario_login UNIQUE (login),
    CONSTRAINT fk_funcionario_perfil FOREIGN KEY (id_perfil)
        REFERENCES perfil (id_perfil)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_funcionario_cpf        CHECK (REGEXP_LIKE(cpf, '^[0-9]{11}$')),
    CONSTRAINT ck_funcionario_telefone   CHECK (telefone IS NULL OR REGEXP_LIKE(telefone, '^[0-9]{10,11}$')),
    CONSTRAINT ck_funcionario_email      CHECK (email IS NULL OR email LIKE '%_@_%._%'),
    CONSTRAINT ck_funcionario_tentativas CHECK (tentativas_falhas <= 5)
) ENGINE = InnoDB;

CREATE TABLE produto (
    id_produto    INT           NOT NULL AUTO_INCREMENT,
    codigo        VARCHAR(20)   NOT NULL,
    nome          VARCHAR(100)  NOT NULL,
    descricao     VARCHAR(500)  NULL,
    marca         VARCHAR(60)   NULL,
    id_categoria  INT           NOT NULL,
    id_fornecedor INT           NOT NULL,
    preco_custo   DECIMAL(10,2) NOT NULL,
    preco_venda   DECIMAL(10,2) NOT NULL,
    ativo         BOOLEAN       NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_produto PRIMARY KEY (id_produto),
    CONSTRAINT uq_produto_codigo UNIQUE (codigo),
    CONSTRAINT fk_produto_categoria FOREIGN KEY (id_categoria)
        REFERENCES categoria (id_categoria)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_produto_fornecedor FOREIGN KEY (id_fornecedor)
        REFERENCES fornecedor (id_fornecedor)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_produto_preco_custo CHECK (preco_custo >= 0),
    CONSTRAINT ck_produto_preco_venda CHECK (preco_venda > 0)
) ENGINE = InnoDB;

CREATE TABLE variacao_produto (
    id_variacao        INT         NOT NULL AUTO_INCREMENT,
    id_produto         INT         NOT NULL,
    tamanho            VARCHAR(10) NOT NULL,
    cor                VARCHAR(30) NOT NULL,
    codigo_barras      VARCHAR(14) NULL,
    quantidade_estoque INT         NOT NULL DEFAULT 0,
    estoque_minimo     INT         NOT NULL DEFAULT 0,
    ativo              BOOLEAN     NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_variacao_produto PRIMARY KEY (id_variacao),
    CONSTRAINT uq_variacao_produto_tam_cor UNIQUE (id_produto, tamanho, cor),
    CONSTRAINT uq_variacao_codigo_barras UNIQUE (codigo_barras),
    CONSTRAINT fk_variacao_produto FOREIGN KEY (id_produto)
        REFERENCES produto (id_produto)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_variacao_qtd_estoque  CHECK (quantidade_estoque >= 0),
    CONSTRAINT ck_variacao_estoque_min  CHECK (estoque_minimo >= 0),
    CONSTRAINT ck_variacao_codigo_barras CHECK (codigo_barras IS NULL OR REGEXP_LIKE(codigo_barras, '^[0-9]{8,14}$'))
) ENGINE = InnoDB;

CREATE TABLE entrada_estoque (
    id_entrada     INT         NOT NULL AUTO_INCREMENT,
    data_entrada   DATE        NOT NULL,
    id_fornecedor  INT         NOT NULL,
    nota_fiscal    VARCHAR(44) NOT NULL,
    id_funcionario INT         NOT NULL,
    CONSTRAINT pk_entrada_estoque PRIMARY KEY (id_entrada),
    CONSTRAINT uq_entrada_fornecedor_nf UNIQUE (id_fornecedor, nota_fiscal),
    CONSTRAINT fk_entrada_fornecedor FOREIGN KEY (id_fornecedor)
        REFERENCES fornecedor (id_fornecedor)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_entrada_funcionario FOREIGN KEY (id_funcionario)
        REFERENCES funcionario (id_funcionario)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE item_entrada (
    id_entrada     INT           NOT NULL,
    id_variacao    INT           NOT NULL,
    quantidade     INT           NOT NULL,
    custo_unitario DECIMAL(10,2) NOT NULL,
    CONSTRAINT pk_item_entrada PRIMARY KEY (id_entrada, id_variacao),
    CONSTRAINT fk_item_entrada_entrada FOREIGN KEY (id_entrada)
        REFERENCES entrada_estoque (id_entrada)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_item_entrada_variacao FOREIGN KEY (id_variacao)
        REFERENCES variacao_produto (id_variacao)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_item_entrada_qtd   CHECK (quantidade > 0),
    CONSTRAINT ck_item_entrada_custo CHECK (custo_unitario >= 0)
) ENGINE = InnoDB;

CREATE TABLE venda (
    id_venda               INT           NOT NULL AUTO_INCREMENT,
    data_hora              DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_cliente             INT           NULL,
    id_funcionario         INT           NOT NULL,
    status                 ENUM('ABERTA','CONCLUIDA','CANCELADA') NOT NULL DEFAULT 'ABERTA',
    tipo_desconto          ENUM('PERCENTUAL','VALOR') NULL,
    valor_desconto         DECIMAL(10,2) NULL,
    id_gerente_autorizador INT           NULL,
    valor_total            DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT pk_venda PRIMARY KEY (id_venda),
    CONSTRAINT fk_venda_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_venda_funcionario FOREIGN KEY (id_funcionario)
        REFERENCES funcionario (id_funcionario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_venda_gerente_autorizador FOREIGN KEY (id_gerente_autorizador)
        REFERENCES funcionario (id_funcionario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_venda_valor_total CHECK (valor_total >= 0),
    CONSTRAINT ck_venda_desconto CHECK (
        (tipo_desconto IS NULL AND valor_desconto IS NULL)
        OR (tipo_desconto IS NOT NULL AND valor_desconto > 0)
    ),
    CONSTRAINT ck_venda_desconto_perc CHECK (
        tipo_desconto IS NULL OR tipo_desconto <> 'PERCENTUAL' OR valor_desconto <= 100
    )
) ENGINE = InnoDB;

CREATE TABLE item_venda (
    id_item_venda          INT           NOT NULL AUTO_INCREMENT,
    id_venda               INT           NOT NULL,
    id_variacao            INT           NOT NULL,
    quantidade             INT           NOT NULL,
    preco_unitario         DECIMAL(10,2) NOT NULL,
    tipo_desconto          ENUM('PERCENTUAL','VALOR') NULL,
    valor_desconto         DECIMAL(10,2) NULL,
    id_gerente_autorizador INT           NULL,
    CONSTRAINT pk_item_venda PRIMARY KEY (id_item_venda),
    CONSTRAINT uq_item_venda_venda_variacao UNIQUE (id_venda, id_variacao),
    CONSTRAINT fk_item_venda_venda FOREIGN KEY (id_venda)
        REFERENCES venda (id_venda)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_item_venda_variacao FOREIGN KEY (id_variacao)
        REFERENCES variacao_produto (id_variacao)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_item_venda_gerente_autorizador FOREIGN KEY (id_gerente_autorizador)
        REFERENCES funcionario (id_funcionario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_item_venda_qtd   CHECK (quantidade > 0),
    CONSTRAINT ck_item_venda_preco CHECK (preco_unitario >= 0),
    CONSTRAINT ck_item_venda_desconto CHECK (
        (tipo_desconto IS NULL AND valor_desconto IS NULL)
        OR (tipo_desconto IS NOT NULL AND valor_desconto > 0)
    ),
    CONSTRAINT ck_item_venda_desconto_perc CHECK (
        tipo_desconto IS NULL OR tipo_desconto <> 'PERCENTUAL' OR valor_desconto <= 100
    )
) ENGINE = InnoDB;

CREATE TABLE pagamento (
    id_pagamento       INT              NOT NULL AUTO_INCREMENT,
    id_venda           INT              NOT NULL,
    id_forma_pagamento INT              NOT NULL,
    valor_pago         DECIMAL(10,2)    NOT NULL,
    numero_parcelas    TINYINT UNSIGNED NOT NULL DEFAULT 1,
    CONSTRAINT pk_pagamento PRIMARY KEY (id_pagamento),
    CONSTRAINT fk_pagamento_venda FOREIGN KEY (id_venda)
        REFERENCES venda (id_venda)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pagamento_forma FOREIGN KEY (id_forma_pagamento)
        REFERENCES forma_pagamento (id_forma_pagamento)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_pagamento_valor    CHECK (valor_pago > 0),
    CONSTRAINT ck_pagamento_parcelas CHECK (numero_parcelas >= 1)
) ENGINE = InnoDB;

CREATE TABLE cancelamento_venda (
    id_venda       INT          NOT NULL,
    data_hora      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    motivo         VARCHAR(255) NOT NULL,
    id_gerente     INT          NOT NULL,
    CONSTRAINT pk_cancelamento_venda PRIMARY KEY (id_venda),
    CONSTRAINT fk_cancelamento_venda FOREIGN KEY (id_venda)
        REFERENCES venda (id_venda)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_cancelamento_gerente FOREIGN KEY (id_gerente)
        REFERENCES funcionario (id_funcionario)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE troca_devolucao (
    id_troca_devolucao INT           NOT NULL AUTO_INCREMENT,
    id_venda_original  INT           NOT NULL,
    tipo               ENUM('TROCA','DEVOLUCAO') NOT NULL,
    motivo             VARCHAR(255)  NOT NULL,
    data_hora          DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tipo_reembolso     ENUM('CREDITO','ESTORNO') NOT NULL,
    valor_reembolso    DECIMAL(10,2) NOT NULL,
    id_funcionario     INT           NOT NULL,
    CONSTRAINT pk_troca_devolucao PRIMARY KEY (id_troca_devolucao),
    CONSTRAINT fk_troca_venda_original FOREIGN KEY (id_venda_original)
        REFERENCES venda (id_venda)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_troca_funcionario FOREIGN KEY (id_funcionario)
        REFERENCES funcionario (id_funcionario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_troca_valor_reembolso CHECK (valor_reembolso >= 0)
) ENGINE = InnoDB;

CREATE TABLE item_troca_devolucao (
    id_troca_devolucao INT NOT NULL,
    id_item_venda      INT NOT NULL,
    quantidade         INT NOT NULL,
    CONSTRAINT pk_item_troca_devolucao PRIMARY KEY (id_troca_devolucao, id_item_venda),
    CONSTRAINT fk_item_troca_troca FOREIGN KEY (id_troca_devolucao)
        REFERENCES troca_devolucao (id_troca_devolucao)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_item_troca_item_venda FOREIGN KEY (id_item_venda)
        REFERENCES item_venda (id_item_venda)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_item_troca_qtd CHECK (quantidade > 0)
) ENGINE = InnoDB;

CREATE TABLE movimentacao_estoque (
    id_movimentacao    INT      NOT NULL AUTO_INCREMENT,
    id_variacao        INT      NOT NULL,
    tipo_movimentacao  ENUM('ENTRADA','VENDA','TROCA','DEVOLUCAO','CANCELAMENTO') NOT NULL,
    quantidade         INT      NOT NULL,
    data_hora          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_entrada         INT      NULL,
    id_venda           INT      NULL,
    id_troca_devolucao INT      NULL,
    CONSTRAINT pk_movimentacao_estoque PRIMARY KEY (id_movimentacao),
    CONSTRAINT fk_mov_variacao FOREIGN KEY (id_variacao)
        REFERENCES variacao_produto (id_variacao)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_mov_entrada FOREIGN KEY (id_entrada)
        REFERENCES entrada_estoque (id_entrada)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_mov_venda FOREIGN KEY (id_venda)
        REFERENCES venda (id_venda)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_mov_troca FOREIGN KEY (id_troca_devolucao)
        REFERENCES troca_devolucao (id_troca_devolucao)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_mov_quantidade CHECK (quantidade > 0),
    CONSTRAINT ck_mov_origem CHECK (
        (tipo_movimentacao = 'ENTRADA'
            AND id_entrada IS NOT NULL AND id_venda IS NULL AND id_troca_devolucao IS NULL)
        OR (tipo_movimentacao IN ('VENDA','CANCELAMENTO')
            AND id_venda IS NOT NULL AND id_entrada IS NULL AND id_troca_devolucao IS NULL)
        OR (tipo_movimentacao IN ('TROCA','DEVOLUCAO')
            AND id_troca_devolucao IS NOT NULL AND id_entrada IS NULL AND id_venda IS NULL)
    )
) ENGINE = InnoDB;

CREATE TABLE log_operacao (
    id_log              BIGINT       NOT NULL AUTO_INCREMENT,
    id_funcionario      INT          NOT NULL,
    tipo_operacao       ENUM('VENDA','CANCELAMENTO','EXCLUSAO','ALTERACAO_PRECO') NOT NULL,
    tabela_afetada      VARCHAR(64)  NOT NULL,
    id_registro_afetado INT          NOT NULL,
    data_hora           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    detalhe             VARCHAR(255) NULL,
    CONSTRAINT pk_log_operacao PRIMARY KEY (id_log),
    CONSTRAINT fk_log_funcionario FOREIGN KEY (id_funcionario)
        REFERENCES funcionario (id_funcionario)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE INDEX idx_venda_data_hora ON venda (data_hora);
CREATE INDEX idx_venda_status_data ON venda (status, data_hora);

CREATE INDEX idx_cliente_nome ON cliente (nome);

CREATE INDEX idx_produto_nome ON produto (nome);

CREATE INDEX idx_mov_variacao_data ON movimentacao_estoque (id_variacao, data_hora);

CREATE INDEX idx_log_data_hora ON log_operacao (data_hora);
