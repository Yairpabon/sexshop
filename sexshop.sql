DROP DATABASE IF EXISTS sexshop;
CREATE DATABASE sexshop;
USE sexshop;

CREATE TABLE categorias (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL
);

CREATE TABLE perfil (
  idPerfil INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
  nombrePerfil VARCHAR(45) NOT NULL
);

INSERT INTO perfil VALUES
(1,'ADMINISTRADOR'),
(2,'TRABAJADOR'),
(3,'CLIENTE');

CREATE TABLE usuario (
  idUsuario INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
  usr VARCHAR(45) NOT NULL,
  pass VARCHAR(45) NOT NULL,
  idPerfil INT NOT NULL,
  CONSTRAINT fk_usuario_perfil FOREIGN KEY (idPerfil)
    REFERENCES perfil (idPerfil)
);


INSERT INTO usuario (usr, pass, idPerfil) VALUES
('ADMIN', '1234', 1),
('SPEREZ', '5678', 2),
('YTSUNODA', '9012', 2),
('YAIR', '1234', 3),
('CHRIS', '5678', 3);

CREATE TABLE productos (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion VARCHAR(300),
    precio DECIMAL(10,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0,
    id_categoria INT,
    CONSTRAINT fk_productos_categoria FOREIGN KEY (id_categoria)
        REFERENCES categorias(id_categoria)
    
);

CREATE TABLE carritos (
    id_carrito INT AUTO_INCREMENT PRIMARY KEY,
    idUsuario INT NOT NULL,
    fecha_creacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_carritos_usuarios FOREIGN KEY (idUsuario)
	REFERENCES usuario(idUsuario)
    
);

CREATE TABLE carrito_detalle (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_carrito INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL DEFAULT 1,
    subtotal DECIMAL(10,2) NOT NULL DEFAULT 0,
    CONSTRAINT fk_detalle_carrito FOREIGN KEY (id_carrito)
	REFERENCES carritos(id_carrito),
    CONSTRAINT fk_detalle_producto FOREIGN KEY (id_producto)
	REFERENCES productos(id_producto)
);

CREATE TABLE pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    idUsuario INT NOT NULL,
    fecha_pedido DATETIME DEFAULT CURRENT_TIMESTAMP,
    estado VARCHAR(100) NOT NULL,
    total DECIMAL(10,2),
    CONSTRAINT fk_pedidos_usuarios FOREIGN KEY (idUsuario)
	REFERENCES usuario(idUsuario)
);

DELIMITER //



CREATE TRIGGER generar_usuario
BEFORE INSERT ON usuario
FOR EACH ROW
BEGIN

  SET NEW.usr = LOWER(NEW.usr);

  SET NEW.pass = CONCAT(NEW.usr, '123');
END;
//
CREATE PROCEDURE registrar_usuarios(IN p_usr VARCHAR(200),IN p_pass VARCHAR(100))
BEGIN
INSERT usuario(usr,pass,idPerfil)VALUES(p_usr,p_pass,3);
SELECT usr AS Usuario,pass AS Contraseña FROM usuario ORDER BY idUsuario DESC LIMIT 1;
END;
//

CREATE PROCEDURE login(p_usuario VARCHAR(45), p_pass VARCHAR(45))
BEGIN
    DECLARE v_idUsuario INT;
    DECLARE v_idPerfil INT;
		
    SELECT idUsuario, idPerfil INTO v_idUsuario, v_idPerfil
    FROM usuario 
    WHERE usr = p_usuario AND pass = p_pass
    LIMIT 1;
		
    IF v_idUsuario IS NOT NULL THEN
        SELECT v_idUsuario AS idUsuario, v_idPerfil AS idPerfil;
    ELSE
        SELECT 0 AS idUsuario, 0 AS idPerfil;
    END IF;
END;
//

CREATE PROCEDURE registrarProductos(
    IN p_nombre VARCHAR(100),
    IN p_descripcion VARCHAR(200),
    IN p_precio DECIMAL(10,2),
    IN p_stock INT,
    IN p_id_categoria INT
)
BEGIN
    INSERT INTO productos(nombre, descripcion, precio, stock, id_categoria)
    VALUES (p_nombre, p_descripcion, p_precio, p_stock, p_id_categoria);
END;
//

CREATE PROCEDURE actualizarProductos(
    IN p_id_producto INT,
    IN p_editar VARCHAR(100),
    IN p_cambiar VARCHAR(300)
)
BEGIN
    IF p_editar = 'NOMBRE' THEN
        UPDATE productos SET nombre = p_cambiar WHERE id_producto = p_id_producto;
    ELSEIF p_editar = 'STOCK' THEN
        UPDATE productos SET stock = CAST(p_cambiar AS UNSIGNED) WHERE id_producto = p_id_producto;
    ELSEIF p_editar = 'PRECIO' THEN
        UPDATE productos SET precio = CAST(p_cambiar AS DECIMAL(10,2)) WHERE id_producto = p_id_producto;
    ELSEIF p_editar = 'DESCRIPCION' THEN
        UPDATE productos SET descripcion = p_cambiar WHERE id_producto = p_id_producto;
    ELSE
        UPDATE productos SET id_categoria = CAST(p_cambiar AS UNSIGNED) WHERE id_producto = p_id_producto;
    END IF;
END;
//

CREATE PROCEDURE eliminarProducto(IN p_id_producto INT)
BEGIN
    DELETE FROM productos WHERE id_producto = p_id_producto;
END;
//

CREATE PROCEDURE llenarCategoria()
BEGIN
    SELECT * FROM categorias;
END;
//

CREATE PROCEDURE mostrarProductos()
BEGIN
    SELECT * FROM productos;
END;
//

CREATE PROCEDURE agregarAlCarrito(
    IN p_idUsuario INT,
    IN p_id_producto INT,
    IN p_cantidad INT
)
BEGIN
    DECLARE v_id_carrito INT;
    DECLARE v_stock INT;
    DECLARE v_exist INT;

    -- Buscar si ya existe un carrito del usuario
    SELECT id_carrito INTO v_id_carrito
    FROM carritos
    WHERE idUsuario = p_idUsuario
    ORDER BY fecha_creacion DESC
    LIMIT 1;

  
    IF v_id_carrito IS NULL THEN
        INSERT INTO carritos (idUsuario) VALUES (p_idUsuario);
        SET v_id_carrito = LAST_INSERT_ID();
    END IF;

    -- Verificar el stock
    SELECT stock INTO v_stock FROM productos WHERE id_producto = p_id_producto;
    IF v_stock < p_cantidad THEN
        SELECT 'Stock insuficiente para agregar este producto al carrito.' AS mensaje;
	ELSE 
     -- Verificar si ya está en el carrito
		 SELECT COUNT(*) INTO v_exist
		FROM carrito_detalle
		WHERE id_carrito = v_id_carrito AND id_producto = p_id_producto;

		IF v_exist > 0 THEN
			UPDATE carrito_detalle
			SET cantidad = cantidad + p_cantidad
			WHERE id_carrito = v_id_carrito AND id_producto = p_id_producto;
		ELSE
			INSERT INTO carrito_detalle (id_carrito, id_producto, cantidad)
			VALUES (v_id_carrito, p_id_producto, p_cantidad);
		END IF;

		-- Reducir el stock del producto
		UPDATE productos SET stock = stock - p_cantidad WHERE id_producto = p_id_producto;
    END IF;
END;
//

CREATE PROCEDURE eliminarProductoCarrito(
    IN p_idUsuario INT,
    IN p_id_producto INT
)
BEGIN
    DECLARE v_id_carrito INT;

    SELECT id_carrito INTO v_id_carrito
    FROM carritos
    WHERE idUsuario = p_idUsuario
    ORDER BY fecha_creacion DESC
    LIMIT 1;

        IF EXISTS (
            SELECT 1 FROM carrito_detalle 
            WHERE id_carrito = v_id_carrito AND id_producto = p_id_producto
        ) THEN
            DELETE FROM carrito_detalle 
            WHERE id_carrito = v_id_carrito AND id_producto = p_id_producto;

            UPDATE productos SET stock = stock + 1 WHERE id_producto = p_id_producto;
        
        END IF;
END;
//

CREATE PROCEDURE verCarrito(
    IN p_idUsuario INT
)
BEGIN
    DECLARE v_id_carrito INT;

    SELECT id_carrito INTO v_id_carrito
    FROM carritos 
    WHERE idUsuario = p_idUsuario
    ORDER BY fecha_creacion DESC
    LIMIT 1;

    IF v_id_carrito IS NULL OR 
       (SELECT COUNT(*) FROM carrito_detalle WHERE id_carrito = v_id_carrito) = 0 THEN
        INSERT INTO carritos (idUsuario) VALUES (p_idUsuario);
        SET v_id_carrito = LAST_INSERT_ID();
    END IF;

    SELECT  
        cd.id_detalle,
        p.nombre AS producto,
        cd.cantidad,
        p.precio,
        (p.precio * cd.cantidad) AS subtotal
    FROM carrito_detalle cd
    JOIN productos p ON cd.id_producto = p.id_producto
    WHERE cd.id_carrito = v_id_carrito;
END;
//
CREATE PROCEDURE filtrar_productos_por_categorias(IN p_id_categoria INT)
BEGIN
    SELECT 
        p.id_producto,
        p.nombre AS producto,
        p.descripcion,
        p.precio,
        p.stock,
        c.nombre AS categoria
    FROM productos p
    INNER JOIN categorias c ON p.id_categoria = c.id_categoria
    WHERE p.id_categoria = p_id_categoria
    ORDER BY p.nombre;
END;
//

CREATE FUNCTION calcularTotalCarrito(p_id_carrito INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_total DECIMAL(10,2);

    SELECT IFNULL(SUM(cd.cantidad * p.precio), 0)
    INTO v_total
    FROM carrito_detalle cd
    JOIN productos p ON p.id_producto = cd.id_producto
    WHERE cd.id_carrito = p_id_carrito;

    RETURN v_total;
END;
//

CREATE PROCEDURE finalizarCarrito(
    IN p_idUsuario INT
)
BEGIN
    DECLARE v_id_carrito INT;
    DECLARE v_total DECIMAL(10,2);

    SELECT id_carrito INTO v_id_carrito
    FROM carritos
    WHERE idUsuario = p_idUsuario
    ORDER BY fecha_creacion DESC
    LIMIT 1;

    IF v_id_carrito IS NOT NULL THEN
        SET v_total = calcularTotalCarrito(v_id_carrito);

         INSERT INTO pedidos (idUsuario, estado, total)
        VALUES (p_idUsuario, 'pendiente', v_total);

        DELETE FROM carrito_detalle WHERE id_carrito = v_id_carrito;
    END IF;
END;
//
CREATE PROCEDURE verPedidos()
BEGIN
    SELECT 
        p.id_pedido,
        u.usr AS usuario,
        p.fecha_pedido,
        p.estado,
        p.total
    FROM pedidos p
    JOIN usuario u ON p.idUsuario = u.idUsuario
    ORDER BY p.fecha_pedido DESC;
END;
//

CREATE PROCEDURE actualizarEstadoPedido(
    IN p_id_pedido INT,
    IN p_nuevo_estado VARCHAR(20)
)
BEGIN
        UPDATE pedidos SET estado = p_nuevo_estado 
        WHERE id_pedido = p_id_pedido;
END;
//

CREATE PROCEDURE reporteVentasPorProducto()
BEGIN
    SELECT 
        p.id_producto,
        p.nombre AS producto,
        SUM(cd.cantidad) AS total_vendido,
        SUM(cd.cantidad * p.precio) AS total_facturado,
        COUNT(DISTINCT c.id_carrito) AS cantidad_de_carritos
    FROM carrito_detalle cd
    INNER JOIN productos p ON cd.id_producto = p.id_producto
    INNER JOIN carritos c ON cd.id_carrito = c.id_carrito
    INNER JOIN pedidos pe ON pe.idUsuario = c.idUsuario
    GROUP BY p.id_producto, p.nombre
    ORDER BY total_vendido DESC, total_facturado DESC;
END;
//

CREATE PROCEDURE reporteVentasPorCategoria()
BEGIN
    SELECT 
        cat.id_categoria,
        cat.nombre AS categoria,
        SUM(cd.cantidad) AS total_unidades_vendidas,
        SUM(cd.cantidad * p.precio) AS total_facturado
    FROM carrito_detalle cd
    INNER JOIN productos p ON cd.id_producto = p.id_producto
    INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
    INNER JOIN carritos c ON cd.id_carrito = c.id_carrito
    INNER JOIN pedidos pe ON pe.idUsuario = c.idUsuario
    GROUP BY cat.id_categoria, cat.nombre
    ORDER BY total_facturado DESC, total_unidades_vendidas DESC;
END;
//

CREATE PROCEDURE reporteInventarios()
BEGIN
    SELECT 
        p.id_producto AS ID,
        p.nombre AS Producto,
        c.nombre AS Categoria,
        p.precio AS Precio,
        p.stock AS Stock_Disponible
    FROM productos p
    LEFT JOIN categorias c ON p.id_categoria = c.id_categoria
    ORDER BY c.nombre, p.nombre;
END;
//

CREATE PROCEDURE reportePedidosPorEstado()
BEGIN
    SELECT 
        estado AS Estado,
        COUNT(*) AS Cantidad_Pedidos,
        SUM(total) AS Total_Ventas
    FROM pedidos
    GROUP BY estado
    ORDER BY Estado;
END;
//
DELIMITER ;


INSERT INTO categorias(nombre) VALUES
('Juguetes'),
('Lencería'),
('Lubricantes'),
('Condones'),
('Aceites y Velas'),
('Juegos de Pareja'),
('BDSM'),
('Bienestar Sexual');


INSERT INTO productos (nombre, descripcion, precio, stock, id_categoria) VALUES
('Vibrador Bunny Deluxe', 'Vibrador de silicona con múltiples velocidades y recargable por USB.', 149000, 20, 1),
('Anillo vibrador dual', 'Anillo elástico con doble vibración para placer compartido.', 89000, 30, 1),
('Plug anal de silicona', 'Diseño ergonómico y base de seguridad, ideal para principiantes.', 65000, 25, 1),


('Conjunto de encaje rojo', 'Lencería de encaje con sujetador ajustable y panty a juego.', 120000, 15, 2),
('Body negro transparente', 'Body elástico con transparencias y espalda descubierta.', 135000, 10, 2),
('Bata satinada rosa', 'Bata corta de satín suave con cinturón ajustable.', 98000, 18, 2),


('Lubricante íntimo neutro', 'Base acuosa, compatible con preservativos y juguetes.', 32000, 40, 3),
('Lubricante sabor fresa', 'Lubricante comestible sabor a fresa, ideal para juegos orales.', 35000, 35, 3),
('Lubricante efecto calor', 'Lubricante que genera sensación cálida en contacto con la piel.', 39000, 25, 3),


('Condones ultra sensibles', 'Preservativos extra delgados para mayor sensibilidad.', 28000, 50, 4),
('Condones texturizados', 'Superficie con puntos y estrías para mayor estimulación.', 29000, 45, 4),
('Condones saborizados', 'Caja surtida con sabores tropicales.', 31000, 40, 4),


('Aceite de masaje de coco', 'Aceite natural con aroma a coco, ideal para masajes relajantes.', 42000, 20, 5),
('Vela de masaje de vainilla', 'Vela que se derrite en aceite tibio, aroma a vainilla.', 48000, 15, 5),


('Juego de cartas eróticas', 'Cartas con retos sensuales para disfrutar en pareja.', 56000, 25, 6),
('Dados del deseo', 'Dos dados con acciones y partes del cuerpo para jugar.', 25000, 40, 6),


('Esposas de cuero con peluche', 'Suaves esposas ajustables con interior acolchado.', 65000, 20, 7),
('Látigo de cuero corto', 'Látigo de cuero sintético ideal para principiantes.', 48000, 18, 7),


('Suplemento energizante', 'Cápsulas naturales para mejorar la libido y energía.', 72000, 25, 8),
('Gel retardante masculino', 'Gel con efecto desensibilizante para prolongar el placer.', 37000, 30, 8);


INSERT INTO carritos (idUsuario, fecha_creacion) VALUES
(1, NOW()),
(2, NOW()),
(3, NOW()),
(4, NOW()) ,
(5, NOW());

INSERT INTO pedidos (idUsuario, fecha_pedido, estado, total) VALUES
(1, NOW(), 'entregado', 300000),
(2, NOW(), 'enviado', 420000),
(3, NOW(), 'pendiente', 250000);



INSERT INTO carrito_detalle (id_carrito, id_producto, cantidad, subtotal) VALUES
(1, 1, 2, 298000),
(1, 3, 1, 65000),
(2, 4, 1, 120000),
(2, 7, 3, 96000),
(3, 10, 2, 56000),
(3, 8, 1, 35000),
(4, 2, 1, 89000),
(4, 5, 2, 270000),
(5, 6, 1, 98000);

