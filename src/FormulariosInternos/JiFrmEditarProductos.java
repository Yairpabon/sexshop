/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/GUIForms/JInternalFrame.java to edit this template
 */
package FormulariosInternos;

import Clases.bd;
import Clases.categoria;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import javax.swing.JOptionPane;
import javax.swing.table.DefaultTableModel;

/**
 *
 * @author user
 */
public class JiFrmEditarProductos extends javax.swing.JInternalFrame {

    /**
     * Creates new form JiFrmEditarProductos
     */
    bd conexion;
    
    ArrayList<categoria>categorias;
   
    public JiFrmEditarProductos() {
        initComponents();
        categorias = new ArrayList();
        txtEditar.setText("");
        txtIdProducto.setText("");
        conexion=new bd();
        llenarComboCategorias();
        mostrarProductos();
    }
    public void llenarComboCategorias(){
        try(Connection con = DriverManager.getConnection(conexion.getUrl(),
                conexion.getUser(), conexion.getPass())){
            comboCategorias.removeAllItems();
            comboCategorias.addItem("Seleccione..");
            categorias.clear();
            Statement stm = con.createStatement();
            String query ="call llenarCategoria()";
            ResultSet rs = stm.executeQuery(query);
            
            while(rs.next()){
                int id =rs.getInt("id_categoria");
                String nombre = rs.getString("nombre");
                categorias.add(new categoria(id,nombre));
                comboCategorias.addItem(nombre);
            }
            
        }catch(SQLException e){
            JOptionPane.showMessageDialog(rootPane, e.toString());
        }
    }
    public void editarProducto()
    {
        try(Connection con = DriverManager.getConnection(conexion.getUrl(),conexion.getUser(), conexion.getPass()))
        {
            int posCombo = comboCategorias.getSelectedIndex()-1;
            int stock= Integer.parseInt(txtIdProducto.getText());
            int IdProductos=Integer.parseInt(txtIdProducto.getText());
          
            String editar="";
            String valorCambiar="";
            PreparedStatement pstm = con.prepareCall("call actualizarProductos(?,?,?)");
             if (rbNombre.isSelected()) {
                editar = "NOMBRE";
                valorCambiar = txtEditar.getText();
            } else if (rbStock.isSelected()) {
                editar = "STOCK";
                valorCambiar = txtEditar.getText();
            } else if (rbPrecio.isSelected()) {
                editar = "PRECIO";
                valorCambiar = txtEditar.getText();
            } else if (rbDescripcion.isSelected()) {
                editar = "DESCRIPCION";
                valorCambiar = txtEditar.getText();
            } else if (rbCategorias.isSelected()) {
                editar = "CATEGORIA";
                valorCambiar = String.valueOf(categorias.get(posCombo).getIdCategoria());
            } else {
                JOptionPane.showMessageDialog(rootPane, "Debe seleccionar una opción de edición");
                
            }

            
            pstm.setInt(1, IdProductos);
            pstm.setString(2,editar);
            pstm.setString(3,valorCambiar);
            
            pstm.executeQuery();
            mostrarProductos();
            JOptionPane.showMessageDialog(rootPane, "Datos Guardados correctamente");
           
            
            
        }catch(SQLException e){
            JOptionPane.showMessageDialog(rootPane, e.toString());
        }
    
    
    }
    public void mostrarProductos(){
     try(Connection con = DriverManager.getConnection(conexion.getUrl(),
                conexion.getUser(), conexion.getPass())){
            
            DefaultTableModel modelo = new DefaultTableModel();
            
            PreparedStatement pstmn = con.prepareCall("call mostrarProductos()");
           
            
            ResultSet rs = pstmn.executeQuery();
            ResultSetMetaData rsmt = rs.getMetaData();
            
            for(int i = 1; i<=rsmt.getColumnCount(); i++){
                modelo.addColumn(rsmt.getColumnLabel(i));
            }
            
            while(rs.next()){
                Object[] filas = new Object[rsmt.getColumnCount()];
                for(int i = 1; i<=rsmt.getColumnCount(); i++){
                    filas[i-1] = rs.getObject(i);
                }
                modelo.addRow(filas);
            }
            tableProductos.setModel(modelo);
            
            
    }catch(SQLException e){
            JOptionPane.showMessageDialog(rootPane, e.toString());
        }
    }
       

    /**
     * This method is called from within the constructor to initialize the form.
     * WARNING: Do NOT modify this code. The content of this method is always
     * regenerated by the Form Editor.
     */
    @SuppressWarnings("unchecked")
    // <editor-fold defaultstate="collapsed" desc="Generated Code">//GEN-BEGIN:initComponents
    private void initComponents() {

        buttonGroup1 = new javax.swing.ButtonGroup();
        jLabel1 = new javax.swing.JLabel();
        jLabel2 = new javax.swing.JLabel();
        txtIdProducto = new javax.swing.JTextField();
        txtEditar = new javax.swing.JTextField();
        comboCategorias = new javax.swing.JComboBox<>();
        btnEditar = new javax.swing.JButton();
        jScrollPane1 = new javax.swing.JScrollPane();
        tableProductos = new javax.swing.JTable();
        jLabel6 = new javax.swing.JLabel();
        rbNombre = new javax.swing.JRadioButton();
        rbStock = new javax.swing.JRadioButton();
        rbPrecio = new javax.swing.JRadioButton();
        rbDescripcion = new javax.swing.JRadioButton();
        rbCategorias = new javax.swing.JRadioButton();

        setClosable(true);
        setIconifiable(true);
        setMaximizable(true);
        setResizable(true);

        jLabel1.setText("ID Producto:");

        jLabel2.setText("Editar producto:");

        txtEditar.setText("jTextField2");

        comboCategorias.setModel(new javax.swing.DefaultComboBoxModel<>(new String[] { "Item 1", "Item 2", "Item 3", "Item 4" }));

        btnEditar.setText("Editar");
        btnEditar.addActionListener(new java.awt.event.ActionListener() {
            public void actionPerformed(java.awt.event.ActionEvent evt) {
                btnEditarActionPerformed(evt);
            }
        });

        tableProductos.setModel(new javax.swing.table.DefaultTableModel(
            new Object [][] {
                {null, null, null, null},
                {null, null, null, null},
                {null, null, null, null},
                {null, null, null, null}
            },
            new String [] {
                "Title 1", "Title 2", "Title 3", "Title 4"
            }
        ));
        jScrollPane1.setViewportView(tableProductos);

        jLabel6.setText("Elija lo que quiere editar:");

        buttonGroup1.add(rbNombre);
        rbNombre.setText("Nombre");

        buttonGroup1.add(rbStock);
        rbStock.setText("Stock");

        buttonGroup1.add(rbPrecio);
        rbPrecio.setText("Precio");

        buttonGroup1.add(rbDescripcion);
        rbDescripcion.setText("Descripcion");

        buttonGroup1.add(rbCategorias);
        rbCategorias.setText("Categorias");

        javax.swing.GroupLayout layout = new javax.swing.GroupLayout(getContentPane());
        getContentPane().setLayout(layout);
        layout.setHorizontalGroup(
            layout.createParallelGroup(javax.swing.GroupLayout.Alignment.LEADING)
            .addComponent(jScrollPane1)
            .addGroup(layout.createSequentialGroup()
                .addContainerGap()
                .addGroup(layout.createParallelGroup(javax.swing.GroupLayout.Alignment.LEADING)
                    .addGroup(layout.createSequentialGroup()
                        .addGroup(layout.createParallelGroup(javax.swing.GroupLayout.Alignment.LEADING)
                            .addComponent(jLabel1)
                            .addComponent(txtIdProducto, javax.swing.GroupLayout.PREFERRED_SIZE, 83, javax.swing.GroupLayout.PREFERRED_SIZE))
                        .addGap(59, 59, 59)
                        .addGroup(layout.createParallelGroup(javax.swing.GroupLayout.Alignment.LEADING, false)
                            .addComponent(jLabel2, javax.swing.GroupLayout.DEFAULT_SIZE, javax.swing.GroupLayout.DEFAULT_SIZE, Short.MAX_VALUE)
                            .addComponent(txtEditar))
                        .addGap(35, 35, 35)
                        .addComponent(comboCategorias, javax.swing.GroupLayout.PREFERRED_SIZE, 102, javax.swing.GroupLayout.PREFERRED_SIZE))
                    .addComponent(btnEditar, javax.swing.GroupLayout.PREFERRED_SIZE, 107, javax.swing.GroupLayout.PREFERRED_SIZE))
                .addGap(77, 77, 77)
                .addGroup(layout.createParallelGroup(javax.swing.GroupLayout.Alignment.LEADING)
                    .addComponent(rbCategorias)
                    .addComponent(rbDescripcion)
                    .addComponent(rbStock)
                    .addComponent(rbNombre)
                    .addComponent(jLabel6)
                    .addComponent(rbPrecio))
                .addContainerGap(119, Short.MAX_VALUE))
        );
        layout.setVerticalGroup(
            layout.createParallelGroup(javax.swing.GroupLayout.Alignment.LEADING)
            .addGroup(layout.createSequentialGroup()
                .addContainerGap(21, Short.MAX_VALUE)
                .addGroup(layout.createParallelGroup(javax.swing.GroupLayout.Alignment.BASELINE)
                    .addComponent(jLabel1)
                    .addComponent(jLabel2)
                    .addComponent(jLabel6))
                .addGroup(layout.createParallelGroup(javax.swing.GroupLayout.Alignment.LEADING)
                    .addGroup(layout.createSequentialGroup()
                        .addPreferredGap(javax.swing.LayoutStyle.ComponentPlacement.RELATED)
                        .addGroup(layout.createParallelGroup(javax.swing.GroupLayout.Alignment.BASELINE)
                            .addComponent(txtIdProducto, javax.swing.GroupLayout.PREFERRED_SIZE, javax.swing.GroupLayout.DEFAULT_SIZE, javax.swing.GroupLayout.PREFERRED_SIZE)
                            .addComponent(txtEditar, javax.swing.GroupLayout.PREFERRED_SIZE, javax.swing.GroupLayout.DEFAULT_SIZE, javax.swing.GroupLayout.PREFERRED_SIZE)
                            .addComponent(comboCategorias, javax.swing.GroupLayout.PREFERRED_SIZE, javax.swing.GroupLayout.DEFAULT_SIZE, javax.swing.GroupLayout.PREFERRED_SIZE))
                        .addGap(18, 18, 18)
                        .addComponent(btnEditar))
                    .addGroup(layout.createSequentialGroup()
                        .addGap(23, 23, 23)
                        .addComponent(rbNombre)
                        .addPreferredGap(javax.swing.LayoutStyle.ComponentPlacement.RELATED)
                        .addComponent(rbStock)
                        .addPreferredGap(javax.swing.LayoutStyle.ComponentPlacement.RELATED)
                        .addComponent(rbPrecio)
                        .addPreferredGap(javax.swing.LayoutStyle.ComponentPlacement.RELATED)
                        .addComponent(rbDescripcion)))
                .addPreferredGap(javax.swing.LayoutStyle.ComponentPlacement.RELATED)
                .addComponent(rbCategorias)
                .addGap(20, 20, 20)
                .addComponent(jScrollPane1, javax.swing.GroupLayout.PREFERRED_SIZE, 166, javax.swing.GroupLayout.PREFERRED_SIZE))
        );

        pack();
    }// </editor-fold>//GEN-END:initComponents

    private void btnEditarActionPerformed(java.awt.event.ActionEvent evt) {//GEN-FIRST:event_btnEditarActionPerformed
        // TODO add your handling code here:
        editarProducto();
    }//GEN-LAST:event_btnEditarActionPerformed


    // Variables declaration - do not modify//GEN-BEGIN:variables
    private javax.swing.JButton btnEditar;
    private javax.swing.ButtonGroup buttonGroup1;
    private javax.swing.JComboBox<String> comboCategorias;
    private javax.swing.JLabel jLabel1;
    private javax.swing.JLabel jLabel2;
    private javax.swing.JLabel jLabel6;
    private javax.swing.JScrollPane jScrollPane1;
    private javax.swing.JRadioButton rbCategorias;
    private javax.swing.JRadioButton rbDescripcion;
    private javax.swing.JRadioButton rbNombre;
    private javax.swing.JRadioButton rbPrecio;
    private javax.swing.JRadioButton rbStock;
    private javax.swing.JTable tableProductos;
    private javax.swing.JTextField txtEditar;
    private javax.swing.JTextField txtIdProducto;
    // End of variables declaration//GEN-END:variables
}
