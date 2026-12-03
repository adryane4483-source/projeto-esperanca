-- Projeto Esperanca - PIE II - Atividade 2
-- Modelo reconstruido para uma ONG que recebe doacoes e distribui
-- itens de apoio a pessoas/familias atendidas.
-- Observacao: como o MER original do PIE I nao foi disponibilizado,
-- este schema representa uma proposta coerente para continuidade do projeto.

SET NAMES utf8mb4;

DROP DATABASE IF EXISTS projeto_esperanca;

CREATE DATABASE projeto_esperanca
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE projeto_esperanca;

-- Pessoas e organizacoes que realizam doacoes.
CREATE TABLE doador (
    id_doador INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE,
    telefone VARCHAR(20),
    tipo_doador ENUM('Pessoa fisica', 'Empresa') NOT NULL DEFAULT 'Pessoa fisica',
    data_cadastro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Pessoas ou familias cadastradas para receber apoio da ONG.
CREATE TABLE beneficiario (
    id_beneficiario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    telefone VARCHAR(20),
    bairro VARCHAR(100),
    quantidade_pessoas INT NOT NULL DEFAULT 1,
    situacao ENUM('Ativo', 'Inativo') NOT NULL DEFAULT 'Ativo',
    data_cadastro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_beneficiario_pessoas CHECK (quantidade_pessoas > 0)
) ENGINE=InnoDB;

-- Pessoas que colaboram voluntariamente com as atividades da ONG.
CREATE TABLE voluntario (
    id_voluntario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE,
    telefone VARCHAR(20),
    area_atuacao VARCHAR(100),
    situacao ENUM('Ativo', 'Inativo') NOT NULL DEFAULT 'Ativo',
    data_cadastro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Registro das doacoes recebidas. Doacoes materiais podem ter itens
-- relacionados em doacao_item; doacoes financeiras registram o valor.
CREATE TABLE doacao (
    id_doacao INT AUTO_INCREMENT PRIMARY KEY,
    id_doador INT NOT NULL,
    tipo ENUM('Financeira', 'Material') NOT NULL,
    data_doacao DATE NOT NULL,
    valor DECIMAL(10,2) NULL,
    observacao VARCHAR(255),
    data_registro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_doacao_valor
      CHECK (
        (tipo = 'Financeira' AND valor IS NOT NULL AND valor > 0)
        OR
        (tipo = 'Material' AND (valor IS NULL OR valor >= 0))
      ),
    CONSTRAINT fk_doacao_doador
      FOREIGN KEY (id_doador) REFERENCES doador (id_doador)
      ON UPDATE CASCADE
      ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Catalogo dos itens que podem ser recebidos e entregues pela ONG.
CREATE TABLE item (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    categoria VARCHAR(80) NOT NULL,
    unidade_medida VARCHAR(30) NOT NULL DEFAULT 'unidade',
    descricao VARCHAR(255),
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_item_nome_categoria UNIQUE (nome, categoria)
) ENGINE=InnoDB;

-- Associacao N:N entre doacoes e itens recebidos.
CREATE TABLE doacao_item (
    id_doacao INT NOT NULL,
    id_item INT NOT NULL,
    quantidade INT NOT NULL,
    PRIMARY KEY (id_doacao, id_item),
    CONSTRAINT chk_doacao_item_quantidade CHECK (quantidade > 0),
    CONSTRAINT fk_doacao_item_doacao
      FOREIGN KEY (id_doacao) REFERENCES doacao (id_doacao)
      ON UPDATE CASCADE
      ON DELETE CASCADE,
    CONSTRAINT fk_doacao_item_item
      FOREIGN KEY (id_item) REFERENCES item (id_item)
      ON UPDATE CASCADE
      ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Atendimento realizado pela ONG a um beneficiario.
CREATE TABLE atendimento (
    id_atendimento INT AUTO_INCREMENT PRIMARY KEY,
    id_beneficiario INT NOT NULL,
    data_atendimento DATE NOT NULL,
    descricao VARCHAR(255) NOT NULL,
    situacao ENUM('Agendado', 'Realizado', 'Cancelado') NOT NULL DEFAULT 'Agendado',
    observacao VARCHAR(255),
    data_registro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_atendimento_beneficiario
      FOREIGN KEY (id_beneficiario) REFERENCES beneficiario (id_beneficiario)
      ON UPDATE CASCADE
      ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Associacao N:N entre atendimentos e itens entregues.
CREATE TABLE atendimento_item (
    id_atendimento INT NOT NULL,
    id_item INT NOT NULL,
    quantidade INT NOT NULL,
    PRIMARY KEY (id_atendimento, id_item),
    CONSTRAINT chk_atendimento_item_quantidade CHECK (quantidade > 0),
    CONSTRAINT fk_atendimento_item_atendimento
      FOREIGN KEY (id_atendimento) REFERENCES atendimento (id_atendimento)
      ON UPDATE CASCADE
      ON DELETE CASCADE,
    CONSTRAINT fk_atendimento_item_item
      FOREIGN KEY (id_item) REFERENCES item (id_item)
      ON UPDATE CASCADE
      ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Associacao N:N: um atendimento pode contar com varios voluntarios,
-- e cada voluntario pode participar de varios atendimentos.
CREATE TABLE atendimento_voluntario (
    id_atendimento INT NOT NULL,
    id_voluntario INT NOT NULL,
    funcao VARCHAR(100),
    PRIMARY KEY (id_atendimento, id_voluntario),
    CONSTRAINT fk_atendimento_voluntario_atendimento
      FOREIGN KEY (id_atendimento) REFERENCES atendimento (id_atendimento)
      ON UPDATE CASCADE
      ON DELETE CASCADE,
    CONSTRAINT fk_atendimento_voluntario_voluntario
      FOREIGN KEY (id_voluntario) REFERENCES voluntario (id_voluntario)
      ON UPDATE CASCADE
      ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Indices auxiliares para consultas frequentes por data e situacao.
CREATE INDEX idx_doacao_data ON doacao (data_doacao);
CREATE INDEX idx_atendimento_data ON atendimento (data_atendimento);
CREATE INDEX idx_atendimento_situacao ON atendimento (situacao);
