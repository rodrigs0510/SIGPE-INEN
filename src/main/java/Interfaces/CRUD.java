package Interfaces;

import Modelo.Personal;
import java.util.List;

public interface CRUD {
    public List<Personal> listar();
    public Personal list(int id);
    public boolean add(Personal per);
    public boolean edit(Personal per);
    public boolean eliminar(int id);
}