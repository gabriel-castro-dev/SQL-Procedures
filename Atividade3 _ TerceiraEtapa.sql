use classicmodels;

select * from payments;

start transaction;

delete from payments;

update Customers set city = 'Belo Horizonte';

rollback;

-- Atividade Avaliativa 3

select * FROM customers; -- Int

select * from employees; -- int

SELECT productCode FROM OrderDetails ORDER BY quantityOrdered Desc LIMIT 5;

SELECT creditLimit = 0 FROM customers;

select * FROM customers WHERE creditLimit = 0;



delimiter $
CREATE procedure Atividade3(in codCliente int, in codVendedor int, in numMatricula int)
begin

DECLARE DataDeHoje date;
DECLARE LimiteCredito DECIMAL(10,2);
DECLARE codProduto varchar(20);
DECLARE somaPedido decimal(10,2) DEFAULT 0;
DECLARE quantidadeEstoque int;
DECLARE NovoId int;
DECLARE Preco decimal(10,2);
DECLARE Contador int DEFAULT 1;
DECLARE Done bool DEFAULT false;

DECLARE Cursor_Produtos CURSOR FOR
	SELECT productCode, quantityInStock, MSRP FROM OrderDetails 
		INNER JOIN products USING(productCode)
		ORDER BY quantityOrdered Desc LIMIT 5;

DECLARE CONTINUE HANDLER FOR NOT FOUND SET DONE = TRUE;

start transaction;

SET DataDeHoje = CURDATE();

SELECT creditLimit INTO LimiteCredito FROM customers WHERE customerNumber = codCliente;

IF LimiteCredito  = 0
then

	UPDATE customers
	SET creditLimit = 100000
	WHERE customerNumber = codCliente;
        
	SELECT max(orderNumber) + 1 into NovoId FROM Orders;
    
	INSERT INTO Orders (orderNumber, orderDate, customerNumber) VALUES (NovoId, DataDeHoje, codCliente);
    
	OPEN Cursor_Produtos;
    LOOP_Produtos: LOOP
    FETCH Cursor_Produtos INTO codProduto, quantidadeEstoque, Preco;
    
    if done = true then
		leave LOOP_Produtos;
	END IF;
        
	if quantidadeEstoque < numMatricula then
		rollback;
		Leave LOOP_Produtos;
	END IF;   
    
	INSERT INTO OrderDetails(orderNumber, productCode, quantityOrdered, priceEach, orderLineNumber)  VALUES (NovoId, codProduto, numMatricula, Preco, Contador);
    SET Contador = Contador + 1;
    SET somaPedido = somaPedido + Preco;
    
    UPDATE products SET quantityInStock = (quantityInStock - numMatricula) WHERE productCode = codProduto;
    UPDATE customers SET salesRepEmployeeNumber = codVendedor WHERE customerNumber = codCliente;
    end loop;
    
    UPDATE payments SET amount = (amount + somaPedido) WHERE customerNumber = codCliente;
    close Cursor_Produtos;
    
END IF;
end$

delimiter ;

drop procedure Atividade3;

