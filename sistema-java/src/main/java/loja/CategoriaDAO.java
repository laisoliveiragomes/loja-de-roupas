package loja;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class CategoriaDAO {

    public List<Categoria> listar() throws SQLException {
        ArrayList<Categoria> lista = new ArrayList<>();
        String sql = "SELECT id_categoria, nome FROM categoria ORDER BY nome";

        try (Connection con = Conexao.obter();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Categoria c = new Categoria(
                    rs.getInt("id_categoria"),
                    rs.getString("nome")
                );
                lista.add(c);
            }
        }
        return lista;
    }
}