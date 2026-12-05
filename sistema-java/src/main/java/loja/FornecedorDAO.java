package loja;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class FornecedorDAO {

    public List<Fornecedor> listar() throws SQLException {
        List<Fornecedor> lista = new ArrayList<>();
        String sql = "SELECT id_fornecedor, razao_social FROM fornecedor ORDER BY razao_social";

        try (Connection con = Conexao.obter();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Fornecedor f = new Fornecedor(
                    rs.getInt("id_fornecedor"),
                    rs.getString("razao_social")
                );
                lista.add(f);
            }
        }
        return lista;
    }
}