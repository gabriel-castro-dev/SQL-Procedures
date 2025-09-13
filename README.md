# 📌 Procedure de Criação de Pedido para Cliente sem Crédito  

Este projeto contém uma **procedure em SQL** que automatiza o processo de criação de um pedido para um cliente que inicialmente possui **limite de crédito igual a zero** no banco de dados **ClassicModels**.  

A procedure recebe como **parâmetros de entrada**:  
- `@CustomerNumber` → código do cliente (sem crédito).  
- `@SalesRepEmployeeNumber` → código do vendedor.  

---

## 🚀 Funcionalidades da Procedure  

A procedure executa os seguintes passos:  

0. **Início da transação** – garante que todas as operações sejam atômicas.  
1. **Atualiza o crédito do cliente** → de `0` para `100.000`.  
2. **Criação do pedido** → insere registro na tabela `orders`.  
3. **Geração dos itens do pedido** → via cursor, insere os **5 produtos mais vendidos**.  
   - Quantidade de compra = **últimos 3 dígitos da matrícula do aluno**.  
4. **Validação do estoque** → se algum produto não tiver quantidade suficiente (`quantityInStock`), a procedure executa `ROLLBACK`.  
5. **Baixa no estoque** → decrementa `quantityInStock` na tabela `products`.  
6. **Vínculo cliente-vendedor** → atualiza o campo `salesRepEmployeeNumber` na tabela `customers`.  
7. **Faturamento** → gera registro na tabela `payments`.  

---

## 🗂 Estrutura Utilizada no ClassicModels  

A procedure utiliza as seguintes tabelas do **ClassicModels**:  

- **customers** (`customerNumber`, `customerName`, `creditLimit`, `salesRepEmployeeNumber`, ...)  
- **orders** (`orderNumber`, `orderDate`, `requiredDate`, `shippedDate`, `status`, `comments`, `customerNumber`)  
- **orderdetails** (`orderNumber`, `productCode`, `quantityOrdered`, `priceEach`, `orderLineNumber`)  
- **products** (`productCode`, `productName`, `productLine`, `quantityInStock`, `buyPrice`, `MSRP`)  
- **payments** (`customerNumber`, `checkNumber`, `paymentDate`, `amount`)  

---

## 🔧 Pré-requisitos  

- Banco de dados **ClassicModels** instalado.  
- Cliente cadastrado com **limite de crédito = 0**.  
- Produtos com vendas registradas (para identificar os **5 mais vendidos**).  

---

## ▶️ Exemplo de Execução  

```sql
CALL CriarPedidoClienteSemCredito (123, 1370);
