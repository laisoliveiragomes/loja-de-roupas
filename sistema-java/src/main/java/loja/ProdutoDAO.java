package loja;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.sql.Statement;

public class ProdutoDAO {

   
    private Produto montar(ResultSet rs) throws SQLException {
        Produto p = new Produto();
        p.setId(rs.getInt("id_produto"));
        p.setCodigo(rs.getString("codigo"));
        p.setNome(rs.getString("nome"));
        p.setDescricao(rs.getString("descricao"));
        p.setMarca(rs.getString("marca"));
        p.setIdCategoria(rs.getInt("id_categoria"));
        p.setIdFornecedor(rs.getInt("id_fornecedor"));
        p.setPrecoCusto(rs.getBigDecimal("preco_custo"));
        p.setPrecoVenda(rs.getBigDecimal("preco_venda"));
        p.setAtivo(rs.getBoolean("ativo"));
        p.setNomeCategoria(rs.getString("nome_categoria"));
        p.setNomeFornecedor(rs.getString("nome_fornecedor"));
        return p;
    }

    private static final String SELECT_BASE =
        "SELECT p.id_produto, p.codigo, p.nome, p.descricao, p.marca, " +
        "       p.id_categoria, p.id_fornecedor, p.preco_custo, p.preco_venda, p.ativo, " +
        "       c.nome AS nome_categoria, f.razao_social AS nome_fornecedor " +
        "FROM produto p " +
        "JOIN categoria c ON c.id_categoria = p.id_categoria " +
        "JOIN fornecedor f ON f.id_fornecedor = p.id_fornecedor ";

    
    public List<Produto> listar() throws SQLException {
        List<Produto> lista = new ArrayList<>();
        String sql = SELECT_BASE + "ORDER BY p.nome";

        try (Connection con = Conexao.obter();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                lista.add(montar(rs));
            }
        }
        return lista;
    }

    
    public Produto buscarPorId(int id) throws SQLException {
        String sql = SELECT_BASE + "WHERE p.id_produto = ?";

        try (Connection con = Conexao.obter();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return montar(rs);
                }
            }
        }
        return null;
    }
    
    public int inserir(Produto p) throws SQLException {
        String sql = "INSERT INTO produto (codigo, nome, descricao, marca, id_categoria, " +
                     "id_fornecedor, preco_custo, preco_venda, ativo) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = Conexao.obter();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, p.getCodigo());
            ps.setString(2, p.getNome());
            ps.setString(3, p.getDescricao());
            ps.setString(4, p.getMarca());
            ps.setInt(5, p.getIdCategoria());
            ps.setInt(6, p.getIdFornecedor());
            ps.setBigDecimal(7, p.getPrecoCusto());
            ps.setBigDecimal(8, p.getPrecoVenda());
            ps.setBoolean(9, p.isAtivo());
            ps.executeUpdate();

            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    // UPDATE: altera todos os campos editáveis de um produto existente
    public boolean atualizar(Produto p) throws SQLException {
        String sql = "UPDATE produto SET codigo = ?, nome = ?, descricao = ?, marca = ?, " +
                     "id_categoria = ?, id_fornecedor = ?, preco_custo = ?, preco_venda = ?, ativo = ? " +
                     "WHERE id_produto = ?";

        try (Connection con = Conexao.obter();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, p.getCodigo());
            ps.setString(2, p.getNome());
            ps.setString(3, p.getDescricao());
            ps.setString(4, p.getMarca());
            ps.setInt(5, p.getIdCategoria());
            ps.setInt(6, p.getIdFornecedor());
            ps.setBigDecimal(7, p.getPrecoCusto());
            ps.setBigDecimal(8, p.getPrecoVenda());
            ps.setBoolean(9, p.isAtivo());
            ps.setInt(10, p.getId());

            return ps.executeUpdate() > 0;
        }
    }

    // DELETE físico: apaga a linha de vez (falha se houver variações ligadas)
    public boolean excluir(int id) throws SQLException {
        String sql = "DELETE FROM produto WHERE id_produto = ?";

        try (Connection con = Conexao.obter();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

}