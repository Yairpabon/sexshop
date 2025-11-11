/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package Clases;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 *
 * @author user
 */
public class bd {
    static String url = "jdbc:mysql://localhost:3306/sexshop";
    static String user = "root";
    static String pass = "cbn2016";
    
    public static Connection conectar(){
        Connection conn = null;
        try{
            conn = DriverManager.getConnection(url, user, pass);
            System.out.println("Conexion a la base de datos exitosa!");
        }catch(SQLException e){
            System.out.println("Error de conexion con la base de datos");
            e.printStackTrace();
        }
        return conn;
    }

    public static String getUrl() {
        return url;
    }

    public static String getUser() {
        return user;
    }

    public static String getPass() {
        return pass;
    }
    
    
}
