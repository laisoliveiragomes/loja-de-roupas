package loja;

import java.math.BigDecimal;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.List;
import java.util.Scanner;

public class Main {

    private static final Scanner sc = new Scanner(System.in);
    private static final ProdutoDAO produtoDAO = new ProdutoDAO();
    private static final CategoriaDAO categoriaDAO = new CategoriaDAO();
    private static final FornecedorDAO fornecedorDAO = new FornecedorDAO();

    public static void main(String[] args) {
        int opcao;
        do {
            System.out.println("\n=== Produtos ===");
            System.out.println("1 - Listar");
            System.out.println("2 - Buscar por id");
            System.out.println("3 - Cadastrar");
            System.out.println("4 - Editar");
            System.out.println("5 - Excluir");
            System.out.println("0 - Sair");
            opcao = lerInt("Escolha: ");

            try {
                switch (opcao) {
                    case 1 -> listar();
                    case 2 -> buscar();
                    case 3 -> cadastrar();
                    case 4 -> editar();
                    case 5 -> excluir();
                    case 0 -> System.out.println("Ate logo!");
                    default -> System.out.println("Opcao invalida.");
                }
            } catch (SQLException e) {
                System.out.println("Erro no banco de dados: " + e.getMessage());
            }
        } while (opcao != 0);
    }

    // ---------------- OPERACOES ----------------

    private static void listar() throws SQLException {
        List<Produto> lista = produtoDAO.listar();
        System.out.printf("%-5s %-10s %-32s %-28s %10s %-6s%n",
                "ID", "Codigo", "Nome", "Categoria", "Preco", "Ativo");
        for (Produto p : lista) {
            System.out.printf("%-5d %-10s %-32s %-28s %10.2f %-6s%n",
                    p.getId(), p.getCodigo(), p.getNome(), p.getNomeCategoria(),
                    p.getPrecoVenda(), p.isAtivo() ? "Sim" : "Nao");
        }
        System.out.println("Total: " + lista.size() + " produto(s).");
    }

    private static void buscar() throws SQLException {
        int id = lerInt("Id do produto: ");
        Produto p = produtoDAO.buscarPorId(id);
        if (p == null) {
            System.out.println("Produto nao encontrado.");
            return;
        }
        mostrar(p);
    }

    private static void cadastrar() throws SQLException {
        System.out.println("\n--- Novo produto ---");
        Produto p = new Produto();
        p.setCodigo(lerTexto("Codigo", null, 20));
        p.setNome(lerTexto("Nome", null, 100));
        p.setDescricao(lerTexto("Descricao (Enter para pular)", "", 500));
        p.setMarca(lerTexto("Marca", null, 60));
        p.setIdCategoria(escolherCategoria(0));
        p.setIdFornecedor(escolherFornecedor(0));
        p.setPrecoCusto(lerDecimal("Preco de custo", null, true));
        p.setPrecoVenda(lerDecimal("Preco de venda", null, false));

        try {
            int id = produtoDAO.inserir(p);
            System.out.println("Produto cadastrado com id " + id + ".");
        } catch (SQLIntegrityConstraintViolationException e) {
            System.out.println("Nao foi possivel cadastrar: o codigo '" + p.getCodigo() + "' ja existe.");
        }
    }

    private static void editar() throws SQLException {
        int id = lerInt("Id do produto a editar: ");
        Produto p = produtoDAO.buscarPorId(id);
        if (p == null) {
            System.out.println("Produto nao encontrado.");
            return;
        }
        mostrar(p);
        System.out.println("\n(Aperte Enter para manter o valor atual)");

        p.setCodigo(lerTexto("Codigo", p.getCodigo(), 20));
        p.setNome(lerTexto("Nome", p.getNome(), 100));
        p.setDescricao(lerTexto("Descricao", p.getDescricao() == null ? "" : p.getDescricao(), 500));
        p.setMarca(lerTexto("Marca", p.getMarca(), 60));
        p.setIdCategoria(escolherCategoria(p.getIdCategoria()));
        p.setIdFornecedor(escolherFornecedor(p.getIdFornecedor()));
        p.setPrecoCusto(lerDecimal("Preco de custo", p.getPrecoCusto(), true));
        p.setPrecoVenda(lerDecimal("Preco de venda", p.getPrecoVenda(), false));
        String ativo = lerLinha("Ativo? (S/N) [atual: " + (p.isAtivo() ? "S" : "N") + "]: ");
        if (ativo.equalsIgnoreCase("S")) p.setAtivo(true);
        if (ativo.equalsIgnoreCase("N")) p.setAtivo(false);

        try {
            produtoDAO.atualizar(p);
            System.out.println("Produto atualizado.");
        } catch (SQLIntegrityConstraintViolationException e) {
            System.out.println("Nao foi possivel atualizar: o codigo '" + p.getCodigo() + "' ja existe em outro produto.");
        }
    }

    private static void excluir() throws SQLException {
        int id = lerInt("Id do produto a excluir: ");
        Produto p = produtoDAO.buscarPorId(id);
        if (p == null) {
            System.out.println("Produto nao encontrado.");
            return;
        }
        mostrar(p);
        if (!confirmar("Tem certeza que deseja excluir?")) {
            System.out.println("Operacao cancelada.");
            return;
        }

        try {
            produtoDAO.excluir(id);
            System.out.println("Produto excluido.");
        } catch (SQLIntegrityConstraintViolationException e) {
            System.out.println("Nao e possivel excluir: ha registros ligados a este produto (variacoes, por exemplo).");
        }
    }

   

    private static int escolherCategoria(int atual) throws SQLException {
        List<Categoria> lista = categoriaDAO.listar();
        while (true) {
            String txt = lerLinha("Id da categoria" + (atual > 0 ? " [atual: " + atual + "]" : "") + " (L para listar): ");
            if (txt.equalsIgnoreCase("L")) {
                lista.forEach(System.out::println);
                continue;
            }
            if (txt.isEmpty() && atual > 0) return atual;
            try {
                int id = Integer.parseInt(txt);
                for (Categoria c : lista) {
                    if (c.getId() == id) return id;
                }
                System.out.println("Categoria inexistente.");
            } catch (NumberFormatException e) {
                System.out.println("Digite um numero ou L para listar.");
            }
        }
    }

    private static int escolherFornecedor(int atual) throws SQLException {
        List<Fornecedor> lista = fornecedorDAO.listar();
        while (true) {
            String txt = lerLinha("Id do fornecedor" + (atual > 0 ? " [atual: " + atual + "]" : "") + " (L para listar): ");
            if (txt.equalsIgnoreCase("L")) {
                lista.forEach(System.out::println);
                continue;
            }
            if (txt.isEmpty() && atual > 0) return atual;
            try {
                int id = Integer.parseInt(txt);
                for (Fornecedor f : lista) {
                    if (f.getId() == id) return id;
                }
                System.out.println("Fornecedor inexistente.");
            } catch (NumberFormatException e) {
                System.out.println("Digite um numero ou L para listar.");
            }
        }
    }

    // ---------------- LEITURA E VALIDACAO ----------------

    private static String lerLinha(String mensagem) {
        System.out.print(mensagem);
        return sc.nextLine().trim();
    }

    private static int lerInt(String mensagem) {
        while (true) {
            try {
                return Integer.parseInt(lerLinha(mensagem));
            } catch (NumberFormatException e) {
                System.out.println("Digite um numero inteiro valido.");
            }
        }
    }

    
    private static String lerTexto(String rotulo, String atual, int max) {
        while (true) {
            String dica = (atual != null && !atual.isEmpty()) ? " [atual: " + atual + "]" : "";
            String txt = lerLinha(rotulo + dica + ": ");
            if (txt.isEmpty()) {
                if (atual != null) return atual;
                System.out.println("Campo obrigatorio.");
                continue;
            }
            if (txt.length() > max) {
                System.out.println("Maximo de " + max + " caracteres.");
                continue;
            }
            return txt;
        }
    }

    // aceitaZero = true: valor >= 0 (custo). false: valor > 0 (venda).
    private static BigDecimal lerDecimal(String rotulo, BigDecimal atual, boolean aceitaZero) {
        while (true) {
            String dica = atual != null ? " [atual: " + atual + "]" : "";
            String txt = lerLinha(rotulo + dica + ": ").replace(',', '.');
            if (txt.isEmpty() && atual != null) return atual;
            try {
                BigDecimal valor = new BigDecimal(txt);
                int cmp = valor.compareTo(BigDecimal.ZERO);
                if (cmp < 0 || (cmp == 0 && !aceitaZero)) {
                    System.out.println(aceitaZero ? "O valor nao pode ser negativo." : "O valor deve ser maior que zero.");
                    continue;
                }
                return valor.setScale(2, java.math.RoundingMode.HALF_UP);
            } catch (NumberFormatException e) {
                System.out.println("Digite um valor numerico valido (ex.: 49.90).");
            }
        }
    }

    private static boolean confirmar(String pergunta) {
        return lerLinha(pergunta + " (S/N): ").equalsIgnoreCase("S");
    }

    private static void mostrar(Produto p) {
        System.out.println("\nId:         " + p.getId());
        System.out.println("Codigo:     " + p.getCodigo());
        System.out.println("Nome:       " + p.getNome());
        System.out.println("Descricao:  " + (p.getDescricao() == null ? "" : p.getDescricao()));
        System.out.println("Marca:      " + p.getMarca());
        System.out.println("Categoria:  " + p.getNomeCategoria());
        System.out.println("Fornecedor: " + p.getNomeFornecedor());
        System.out.println("Custo:      R$ " + p.getPrecoCusto());
        System.out.println("Venda:      R$ " + p.getPrecoVenda());
        System.out.println("Ativo:      " + (p.isAtivo() ? "Sim" : "Nao"));
    }
}