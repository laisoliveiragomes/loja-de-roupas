package loja;

import javax.swing.*;
import javax.swing.table.DefaultTableModel;
import java.awt.*;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.ArrayList;
import java.util.List;

public class TelaProdutos extends JFrame {

    private final ProdutoDAO produtoDAO = new ProdutoDAO();
    private final CategoriaDAO categoriaDAO = new CategoriaDAO();
    private final FornecedorDAO fornecedorDAO = new FornecedorDAO();

    // Produtos que estao na tabela agora (a linha N da tabela = posicao N desta lista)
    private List<Produto> exibidos = new ArrayList<>();

    private final DefaultTableModel modelo = new DefaultTableModel(
            new String[]{"ID", "Codigo", "Nome", "Categoria", "Fornecedor", "Preco", "Ativo"}, 0) {
        @Override
        public boolean isCellEditable(int linha, int coluna) { return false; }
    };
    private final JTable tabela = new JTable(modelo);

    private final JTextField txtBusca = new JTextField(20);
    private final JTextField txtId = new JTextField();
    private final JTextField txtCodigo = new JTextField();
    private final JTextField txtNome = new JTextField();
    private final JTextField txtDescricao = new JTextField();
    private final JTextField txtMarca = new JTextField();
    private final JComboBox<Categoria> cmbCategoria = new JComboBox<>();
    private final JComboBox<Fornecedor> cmbFornecedor = new JComboBox<>();
    private final JTextField txtCusto = new JTextField();
    private final JTextField txtVenda = new JTextField();
    private final JCheckBox chkAtivo = new JCheckBox("Ativo", true);

    public TelaProdutos() {
        setTitle("Loja de Roupas - Produtos");
        setDefaultCloseOperation(EXIT_ON_CLOSE);
        setSize(1000, 650);
        setLocationRelativeTo(null);
        setLayout(new BorderLayout(8, 8));

        add(montarPainelBusca(), BorderLayout.NORTH);
        add(new JScrollPane(tabela), BorderLayout.CENTER);
        add(montarPainelSul(), BorderLayout.SOUTH);

        tabela.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);
        tabela.getSelectionModel().addListSelectionListener(e -> {
            if (!e.getValueIsAdjusting()) {
                int linha = tabela.getSelectedRow();
                if (linha >= 0) preencher(exibidos.get(linha));
            }
        });

        carregarCombos();
        carregarTabela();
    }

    // ---------------- MONTAGEM DA TELA ----------------

    private JPanel montarPainelBusca() {
        JPanel p = new JPanel(new FlowLayout(FlowLayout.LEFT));
        JButton btnBuscar = new JButton("Buscar");
        JButton btnTodos = new JButton("Mostrar todos");
        btnBuscar.addActionListener(e -> carregarTabela());
        txtBusca.addActionListener(e -> carregarTabela()); // Enter tambem busca
        btnTodos.addActionListener(e -> { txtBusca.setText(""); carregarTabela(); });
        p.add(new JLabel("Buscar por nome ou codigo:"));
        p.add(txtBusca);
        p.add(btnBuscar);
        p.add(btnTodos);
        return p;
    }

    private JPanel montarPainelSul() {
        txtId.setEditable(false);

        JPanel form = new JPanel(new GridLayout(0, 4, 8, 6));
        form.setBorder(BorderFactory.createTitledBorder("Dados do produto"));
        form.add(new JLabel("Codigo*"));     form.add(txtCodigo);
        form.add(new JLabel("Nome*"));       form.add(txtNome);
        form.add(new JLabel("Descricao"));   form.add(txtDescricao);
        form.add(new JLabel("Marca*"));      form.add(txtMarca);
        form.add(new JLabel("Categoria*"));  form.add(cmbCategoria);
        form.add(new JLabel("Fornecedor*")); form.add(cmbFornecedor);
        form.add(new JLabel("Preco de custo*")); form.add(txtCusto);
        form.add(new JLabel("Preco de venda*")); form.add(txtVenda);
        form.add(chkAtivo);                  form.add(new JLabel(""));
        form.add(new JLabel("Id"));          form.add(txtId);

        JButton btnNovo = new JButton("Novo / Limpar");
        JButton btnSalvar = new JButton("Salvar");
        JButton btnExcluir = new JButton("Excluir");
        btnNovo.addActionListener(e -> limpar());
        btnSalvar.addActionListener(e -> salvar());
        btnExcluir.addActionListener(e -> excluir());

        JPanel botoes = new JPanel(new FlowLayout(FlowLayout.CENTER));
        botoes.add(btnNovo);
        botoes.add(btnSalvar);
        botoes.add(btnExcluir);

        JPanel sul = new JPanel(new BorderLayout());
        sul.add(form, BorderLayout.CENTER);
        sul.add(botoes, BorderLayout.SOUTH);
        return sul;
    }

    // ---------------- CARREGAR DADOS ----------------

    private void carregarCombos() {
        try {
            for (Categoria c : categoriaDAO.listar()) cmbCategoria.addItem(c);
            for (Fornecedor f : fornecedorDAO.listar()) cmbFornecedor.addItem(f);
        } catch (SQLException e) {
            erro(e);
        }
    }

    private void carregarTabela() {
        try {
            String filtro = txtBusca.getText().trim().toLowerCase();
            exibidos = new ArrayList<>();
            modelo.setRowCount(0);
            for (Produto p : produtoDAO.listar()) {
                boolean combina = filtro.isEmpty()
                        || vazio(p.getNome()).toLowerCase().contains(filtro)
                        || vazio(p.getCodigo()).toLowerCase().contains(filtro);
                if (!combina) continue;
                exibidos.add(p);
                modelo.addRow(new Object[]{
                        p.getId(), p.getCodigo(), vazio(p.getNome()),
                        p.getNomeCategoria(), p.getNomeFornecedor(),
                        String.format("%.2f", p.getPrecoVenda()),
                        p.isAtivo() ? "Sim" : "Nao"});
            }
        } catch (SQLException e) {
            erro(e);
        }
    }

    // ---------------- FORMULARIO ----------------

    private void preencher(Produto p) {
        txtId.setText(String.valueOf(p.getId()));
        txtCodigo.setText(p.getCodigo());
        txtNome.setText(vazio(p.getNome()));
        txtDescricao.setText(vazio(p.getDescricao()));
        txtMarca.setText(p.getMarca());
        txtCusto.setText(p.getPrecoCusto().toPlainString());
        txtVenda.setText(p.getPrecoVenda().toPlainString());
        chkAtivo.setSelected(p.isAtivo());
        for (int i = 0; i < cmbCategoria.getItemCount(); i++) {
            if (cmbCategoria.getItemAt(i).getId() == p.getIdCategoria()) cmbCategoria.setSelectedIndex(i);
        }
        for (int i = 0; i < cmbFornecedor.getItemCount(); i++) {
            if (cmbFornecedor.getItemAt(i).getId() == p.getIdFornecedor()) cmbFornecedor.setSelectedIndex(i);
        }
    }

    private void limpar() {
        txtId.setText("");
        txtCodigo.setText("");
        txtNome.setText("");
        txtDescricao.setText("");
        txtMarca.setText("");
        txtCusto.setText("");
        txtVenda.setText("");
        chkAtivo.setSelected(true);
        if (cmbCategoria.getItemCount() > 0) cmbCategoria.setSelectedIndex(0);
        if (cmbFornecedor.getItemCount() > 0) cmbFornecedor.setSelectedIndex(0);
        tabela.clearSelection();
    }

    // ---------------- CREATE / UPDATE ----------------

    private void salvar() {
        String codigo = txtCodigo.getText().trim();
        String nome = txtNome.getText().trim();
        String marca = txtMarca.getText().trim();

        if (codigo.isEmpty() || nome.isEmpty() || marca.isEmpty()) {
            aviso("Codigo, nome e marca sao obrigatorios.");
            return;
        }
        if (codigo.length() > 20 || nome.length() > 100 || marca.length() > 60
                || txtDescricao.getText().length() > 500) {
            aviso("Algum campo passou do tamanho maximo (codigo 20, nome 100, marca 60, descricao 500).");
            return;
        }

        BigDecimal custo;
        BigDecimal venda;
        try {
            custo = lerValor(txtCusto.getText());
            venda = lerValor(txtVenda.getText());
        } catch (NumberFormatException e) {
            aviso("Preco invalido. Use um numero, por exemplo 49.90.");
            return;
        }
        if (custo.signum() < 0) {
            aviso("O preco de custo nao pode ser negativo.");
            return;
        }
        if (venda.signum() <= 0) {
            aviso("O preco de venda deve ser maior que zero.");
            return;
        }

        Produto p = new Produto();
        p.setCodigo(codigo);
        p.setNome(nome);
        p.setDescricao(txtDescricao.getText().trim());
        p.setMarca(marca);
        p.setIdCategoria(((Categoria) cmbCategoria.getSelectedItem()).getId());
        p.setIdFornecedor(((Fornecedor) cmbFornecedor.getSelectedItem()).getId());
        p.setPrecoCusto(custo);
        p.setPrecoVenda(venda);
        p.setAtivo(chkAtivo.isSelected());

        try {
            if (txtId.getText().isEmpty()) {
                int id = produtoDAO.inserir(p);
                info("Produto cadastrado com id " + id + ".");
            } else {
                p.setId(Integer.parseInt(txtId.getText()));
                produtoDAO.atualizar(p);
                info("Produto atualizado.");
            }
            limpar();
            carregarTabela();
        } catch (SQLIntegrityConstraintViolationException e) {
            aviso("O codigo '" + codigo + "' ja existe em outro produto.");
        } catch (SQLException e) {
            erro(e);
        }
    }

    // ---------------- DELETE ----------------

    private void excluir() {
        if (txtId.getText().isEmpty()) {
            aviso("Selecione um produto na tabela.");
            return;
        }
        int id = Integer.parseInt(txtId.getText());
        int resp = JOptionPane.showConfirmDialog(this,
                "Excluir o produto " + txtCodigo.getText() + "?", "Confirmar exclusao",
                JOptionPane.YES_NO_OPTION);
        if (resp != JOptionPane.YES_OPTION) return;

        try {
            produtoDAO.excluir(id);
            info("Produto excluido.");
        } catch (SQLIntegrityConstraintViolationException e) {
            aviso("Nao e possivel excluir: ha registros ligados a este produto (variacoes, por exemplo).");
        } catch (SQLException e) {
            erro(e);
        }
        limpar();
        carregarTabela();
    }

    // ---------------- AUXILIARES ----------------

    private BigDecimal lerValor(String texto) {
        return new BigDecimal(texto.trim().replace(',', '.')).setScale(2, RoundingMode.HALF_UP);
    }

    private String vazio(String s) { return s == null ? "" : s; }

    private void info(String msg) {
        JOptionPane.showMessageDialog(this, msg, "Informacao", JOptionPane.INFORMATION_MESSAGE);
    }

    private void aviso(String msg) {
        JOptionPane.showMessageDialog(this, msg, "Atencao", JOptionPane.WARNING_MESSAGE);
    }

    private void erro(Exception e) {
        JOptionPane.showMessageDialog(this, "Erro no banco de dados: " + e.getMessage(),
                "Erro", JOptionPane.ERROR_MESSAGE);
    }

    public static void main(String[] args) {
    	SwingUtilities.invokeLater(() -> new TelaProdutos().setVisible(true));
    }
}