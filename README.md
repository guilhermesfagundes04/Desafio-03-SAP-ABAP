# Desafio-03-SAP-ABAP

**Tabela:** STRAVELAG - Agência de viagens  

**Relação:** SBOOK-AGENCYNUM (N -> 1) STRAVELAG-AGENCYNUM  

Listar a quantidade de vendas por agência de viagens para cada empresa aérea e o valor total (SBOOK-LOCCURAM), desconsiderando os estornados (SBOOK-CANCELLED = 'X'). 
Se SBOOK-AGENCYNUM estiver vazio, STRAVELAG-NAME = "Sem agência".  

**Colunas de Exibição:**  

- SCARR-CARRNAME
- STRAVELAG-NAME  
- STRAVELAG-CITY  
- QTD_VENDAS  
- VLR_TOTAL  
