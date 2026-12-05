package loja;

//importando bibliotecas 

import java.sql.Connection; 
import java.sql.DriverManager;
import java.sql.SQLException;

public class Conexao {
	
	private static final String URL =  "jdbc:mysql://localhost:3306/loja_roupas?serverTimezone=America/Sao_Paulo&useSSL=false&allowPublicKeyRetrieval=true";
	private static final String USUARIO = "root";
	private static final String SENHA = "lais12345";

	    public static Connection obter() throws SQLException {
	        return DriverManager.getConnection(URL, USUARIO, SENHA);
	    }
	}


