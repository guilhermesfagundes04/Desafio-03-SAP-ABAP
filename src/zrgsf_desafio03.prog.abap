* Desafio 03 - Exercícios ABAP
" Mostrar nome da companhia aérea, nome da agência de viagens, cidade, quantidade de vendas e valor total.

* Tabela: STRAVELAG - Agencia de viagens
* Relacao: SBOOK-AGENCYNUM (N -> 1) STRAVELAG-AGENCYNUM

* Listar a quantidade de vendas por agencia de viagens para cada empresa aerea e o valor total (SBOOK-LOCCURAM), desconsiderando os estornados (SBOOK-CANCELLED = 'X').
* Se SBOOK-AGENCYNUM estiver vazio, STRAVELAG-NAME = "Sem agencia".

* Colunas de Exibição
* SCARR-CARRNAME
* STRAVELAG-NAME
* STRAVELAG-CITY
* QTD_VENDAS
* VLR_TOTAL

REPORT zrgsf_desafio03.

* Declaro as tabelas que vão ser utilizadas no report *
TABLES: scarr, sbook, stravelag.

* Declaro meus tipos internos que vão ser usados. *
* OBS: Sempre por como campo as chaves primárias das tabelas. *
TYPES: BEGIN OF ty_saida,
         carrname   TYPE scarr-carrname,
         name       TYPE stravelag-name,
         city       TYPE stravelag-city,
         qtd_vendas TYPE i,
         vlr_total  TYPE sbook-loccuram,
       END OF ty_saida,

       BEGIN OF ty_sbook,
         carrid    TYPE sbook-carrid,
         connid    TYPE sbook-connid,
         bookid    TYPE sbook-bookid,
         fldate    TYPE sbook-fldate,
         loccuram  TYPE sbook-loccuram,
         agencynum TYPE sbook-agencynum,
         cancelled TYPE sbook-cancelled,
       END OF ty_sbook,

       BEGIN OF ty_scarr,
         carrid   TYPE scarr-carrid,
         carrname TYPE scarr-carrname,
       END OF ty_scarr,

       BEGIN OF ty_stravelag,
         name      TYPE stravelag-name,
         city      TYPE stravelag-city,
         agencynum TYPE stravelag-agencynum,
       END OF ty_stravelag.

* Declaro minhas tabelas internas(globais) que vão ser utilizadas para os SELECTS *
DATA: gt_saida     TYPE STANDARD TABLE OF ty_saida,
      gt_sbook     TYPE STANDARD TABLE OF ty_sbook,
      gt_scarr     TYPE STANDARD TABLE OF ty_scarr,
      gt_stravelag TYPE STANDARD TABLE OF ty_stravelag.

* Faço um SELECTION-SCREEN para por na tela as minhas seleções que vão ser utilizadas para filtrar os dados que vão ser pesquisados. *
SELECTION-SCREEN BEGIN OF BLOCK bc01 WITH FRAME TITLE TEXT-001.

  SELECT-OPTIONS: s_carrid FOR sbook-carrid,
                  s_agen   FOR sbook-agencynum.

SELECTION-SCREEN END OF BLOCK bc01.

* Faço um START-OF-SELECTION para chamar meu PERFORM de busca. *
START-OF-SELECTION.

  PERFORM zf_busca.

END-OF-SELECTION.

* Chamando os PERFORM's de tratamento e exibição. *
  PERFORM zf_tratamento.
  PERFORM zf_exibe.

* Faço meu formulário de busca (SELECTS) começar sempre do macro pro micro *
FORM zf_busca.

  SELECT carrid, connid, bookid, fldate, loccuram, agencynum, cancelled "SELECIONO esses atributos
    FROM sbook "DA tabela sbook
    INTO CORRESPONDING FIELDS OF TABLE @gt_sbook "EM CAMPOS CORRESPONDENTE DA TABELA gt_sbook
    WHERE carrid  IN @s_carrid "ONDE carrid está EM seleção s_carrid
    AND agencynum IN @s_agen.  "E agencynum está EM seleção s_agencynum

  IF sy-subrc IS INITIAL. "SE sy-subrc É INICIAL (valor padrão = 0)

    SELECT carrid, carrname "SELECIONO esses atributos
      FROM scarr "DA tabela scarr
      INTO CORRESPONDING FIELDS OF TABLE @gt_scarr "EM CAMPOS CORRESPONDENTE DA TABELA gt_scarr
      FOR ALL ENTRIES IN @gt_sbook "PARA TODAS AS ENTRADAS EM gt_sbook
      WHERE carrid EQ @gt_sbook-carrid. "ONDE carrid IGUAL gt_sbook-carrid (chaves tem que ser iguais da tabela do for all entries)

    SELECT name, city, agencynum "SELECIONO esses atributos
      FROM stravelag "DA tabela stravelag
      INTO CORRESPONDING FIELDS OF TABLE @gt_stravelag "EM CAMPOS CORRESPONDENTE DA TABELA gt_stravelag
      FOR ALL ENTRIES IN @gt_sbook "PARA TODAS AS ENTRADAS EM gt_sbook
      WHERE agencynum EQ @gt_sbook-agencynum. "ONDE agencynum IGUAL gt_sbook-agencynum (chaves tem que ser iguais da tabela do for all entries)

  ENDIF.

  PERFORM zf_ordenacao. "Chamo o PERFORM de ordenação.

ENDFORM.

* Faço meu formulário de ordenação (SORT) *
FORM zf_ordenacao.

  SORT: gt_sbook BY carrid ASCENDING connid ASCENDING agencynum ASCENDING, "ORGANIZAR tabela gt_sbook POR chaves primárias em ordem CRESCENTE
        gt_scarr BY carrid ASCENDING, "ORGANIZAR tabela gt_scarr POR chaves primárias em ordem CRESCENTE (só ponho as chaves primárias que tem relação)
        gt_stravelag BY agencynum ASCENDING. "ORGANIZAR tabela gt_stravelag POR chaves primárias em ordem CRESCENTE (só ponho as chaves primárias que tem relação)

ENDFORM.

* Faço meu formulário de tratamento (LÓGICA) *
FORM zf_tratamento.

  CLEAR gt_saida. "LIMPAR tabela interna global gt_saida

* Criação dos meus FIELD-SYMBOLS (SÍMBOLOS DE CAMPO)
  FIELD-SYMBOLS: <fs_saida> TYPE ty_saida,
                 <fs_sbook> TYPE ty_sbook,
                 <fs_scarr> TYPE ty_scarr,
                 <fs_stra>  TYPE ty_stravelag.

  LOOP AT gt_sbook ASSIGNING <fs_sbook> WHERE cancelled NE 'X'. "LAÇO EM gt_sbook ATRIBUINDO fs_sbook ONDE cancelled É DIFERENTE DE 'X' (do macro pro micro)

    READ TABLE gt_scarr ASSIGNING <fs_scarr> WITH KEY carrid = <fs_sbook>-carrid BINARY SEARCH. "LER TABELA gt_scarr ATRIBUINDO fs_scarr COM CHAVE carrid = fs_sbook-carrid BUSCA BINÁRIA
    IF sy-subrc IS NOT INITIAL. "SE sy-subrc É NÃO INICIAL (não tá com valor padrão <> 0) OBS: NÃO VAI EXECUTAR ESSE IF PORQUE SY-SURBC É INITIAL
      CONTINUE. "CONTINUAR (pula toda a iteração do loop e volta)
    ENDIF.

* Declarando minhas varáiveis locais name e city.
    DATA: lv_name TYPE stravelag-name, "TIPO stravelag-name
          lv_city TYPE stravelag-city. "TIPO stravelag-city

    lv_name = 'SEM AGÊNCIA'. "Atribuindo valor inicial a variável name
    lv_city = 'SEM CIDADE'.  "Atribuindo valor inicial a variável city

    IF <fs_sbook>-agencynum IS NOT INITIAL. "SE <fs_sbook>-agencynum É NÃO INICIAL (não tá com valor padrão)
      READ TABLE gt_stravelag ASSIGNING <fs_stra> WITH KEY agencynum = <fs_sbook>-agencynum BINARY SEARCH. "LER TABELA gt_stravelag ATRIBUINDO fs_stra COM CHAVE agencynum = fs_sbook-agencynum BUSCA BINÁRIA
      IF sy-subrc IS INITIAL. "SE sy-subrc É INICIAL (valor padrão = 0)
        lv_name = <fs_stra>-name. "Atribui a minha variável name o valor de <fs_stra>-name
        lv_city = <fs_stra>-city. "Atribui a minha variável city o valor de <fs_stra>-city
      ENDIF.
    ENDIF.

    READ TABLE gt_saida ASSIGNING <fs_saida> WITH KEY carrname = <fs_scarr>-carrname  name = lv_name  city = lv_city. "LER TABELA gt_saida ATRIBUINDO fs_saida COM CHAVE carnname, name e city BUSCA BINÁRIA
    IF sy-subrc IS NOT INITIAL. "SE sy-subrc É NÃO INICIAL (não tá com valor padrão <> 0)
      APPEND INITIAL LINE TO gt_saida ASSIGNING <fs_saida>. "ANEXAR LINHA INICIAL A tabela gt_saida ATRIBUINDO fs_saida
      <fs_saida>-carrname = <fs_scarr>-carrname. "Simbolo de campo_saida-carrname IGUAL simbolo de campo_scarr-carrname (É O QUE EU TENHO NA TABELA SCARR E QUERO EXIBIR NA TELA)
      <fs_saida>-name = lv_name. "Simbolo de campo_saida-connid IGUAL simbolo de campo_sbook-connid (É O QUE EU TENHO NA VARIÁVEL NAME E QUERO EXIBIR NA TELA)
      <fs_saida>-city = lv_city. "Simbolo de campo_saida-connid IGUAL simbolo de campo_sbook-connid (É O QUE EU TENHO NA VARIÁVEL CITY E QUERO EXIBIR NA TELA)
    ENDIF.

    ADD <fs_sbook>-loccuram TO <fs_saida>-vlr_total. "ADICIONAR fs_sbook-loccuram PARA fs_saida-vlr_total
    ADD 1 TO <fs_saida>-qtd_vendas. "ADICIONAR 1 PARA fs_saida-qtd_vendas

  ENDLOOP.

ENDFORM.

* Faço meu formulário de exibição (MOSTRAR NA TELA)
FORM zf_exibe.
  DATA: lr_table     TYPE REF TO cl_salv_table,
        lr_functions TYPE REF TO cl_salv_functions,
        lr_columns   TYPE REF TO cl_salv_columns_table,
        lr_column    TYPE REF TO cl_salv_column.

  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = lr_table
                              CHANGING  t_table      = gt_saida ). "Aqui vai ser a minha tabela interna global principal

      lr_functions = lr_table->get_functions( ).
      lr_functions->set_all( abap_true ).

      lr_columns = lr_table->get_columns( ).
      lr_columns->set_optimize( abap_true ).

      lr_column ?= lr_columns->get_column( 'QTD_VENDAS' ).
      lr_column->set_short_text( 'Ven.' ).
      lr_column->set_medium_text( 'Qtd. Vendas' ).
      lr_column->set_long_text( 'Quantidade de vendas' ).

      lr_column ?= lr_columns->get_column( 'VLR_TOTAL' ).
      lr_column->set_short_text( 'V. Tot.' ).
      lr_column->set_medium_text( 'Val. Total' ).
      lr_column->set_long_text( 'Valor total de vendas' ).

      lr_table->display( ).
    CATCH cx_salv_msg.
    CATCH cx_salv_not_found.
  ENDTRY.
ENDFORM.
