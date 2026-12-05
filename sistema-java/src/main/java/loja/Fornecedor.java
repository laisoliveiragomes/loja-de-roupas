package loja;

public class Fornecedor {
	
	private int id;
	private String razaoSocial;
	
	public Fornecedor(int id, String razaoSocial) {
		this.id=id;
		this.razaoSocial=razaoSocial;
		
	}
	
	public int getId() { return id; }
    public String getRazaoSocial() { return razaoSocial; }
    
    @Override
    public String toString() {
        return id + " - " + razaoSocial;
    }
}
