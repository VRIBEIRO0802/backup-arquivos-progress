/*------------------------------------------------------------------------
    Programa: ESCP9962rp.p
    Autor: Vitor Ribeiro
    Descrição: Relatório de OPs ativas sem componentes na reserva. 
------------------------------------------------------------------------*/

/* Recebe os parâmetros da tela (.w) */
DEFINE INPUT PARAMETER dt-inicio AS DATE      NO-UNDO.
DEFINE INPUT PARAMETER dt-fim    AS DATE      NO-UNDO.

/* Buffer para a tabela reserva amarrada ao mgmov */
DEFINE BUFFER bf-reserva FOR mgmov.reserva.

DEFINE VARIABLE c-desc-estado     AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-comando         AS CHARACTER NO-UNDO.

/* Variáveis para controle de contagem */
DEFINE VARIABLE i-total-registros AS INTEGER NO-UNDO INITIAL 0.
DEFINE VARIABLE i-contador        AS INTEGER NO-UNDO INITIAL 0.

/*Define onde o arquivo é salvo*/
OUTPUT TO c:\temp\OPs_sem_reserva.csv NO-CONVERT. 

/* --- BLOCO DE BARRA DE PROGRESSO --- */
DEFINE VARIABLE h-acomp           AS HANDLE  NO-UNDO.

/* Inicializa a barra de progresso padrão do Datasul */
RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
RUN pi-inicializar IN h-acomp (INPUT "Processando").
RUN pi-seta-titulo IN h-acomp (INPUT "Gerando Relatorio de OPs...").
RUN pi-acompanhar  IN h-acomp (INPUT "Calculando volume de dados...").

/* 1. Conta o total de registros para mostrar na barra (ex: 10 de 500) */
FOR EACH ord-prod NO-LOCK 
    WHERE ord-prod.estado < 7
      AND ord-prod.dt-emissao >= dt-inicio
      AND ord-prod.dt-emissao <= dt-fim
      AND ord-prod.it-codigo <> "99980762":
      
    i-total-registros = i-total-registros + 1.
END.

/* Se não encontrou nada, mata a barra de progresso e avisa o usuário */
IF i-total-registros = 0 THEN DO:
    IF VALID-HANDLE(h-acomp) THEN DELETE PROCEDURE h-acomp.
    
    MESSAGE "Nenhuma OP encontrada para o período informado."
        VIEW-AS ALERT-BOX INFORMATION TITLE "Aviso".
    RETURN.
END.

/* Cabeçalho do arquivo (formato CSV) */
PUT UNFORMATTED 
    "Estabelecimento;Nro Ordem;Item;Descricao;Estado;Data Emissao" SKIP.

/* 2. Percorre as OPs gerando o arquivo e atualizando a barra */
FOR EACH ord-prod NO-LOCK 
    WHERE ord-prod.estado < 7
      AND ord-prod.dt-emissao >= dt-inicio
      AND ord-prod.dt-emissao <= dt-fim
      AND ord-prod.it-codigo <> "99980762":

    i-contador = i-contador + 1.

    /* Atualiza a barra de progresso a cada 10 registros para não deixar o programa lento */
    IF i-contador MODULO 10 = 0 OR i-contador = i-total-registros THEN DO:
        RUN pi-acompanhar IN h-acomp (INPUT "Analisando OP " + STRING(ord-prod.nr-ord-produ) + 
                                            " (" + STRING(i-contador) + "/" + STRING(i-total-registros) + ")").
        PROCESS EVENTS.
    END.

    /* Verifica a reserva */
    IF NOT CAN-FIND(FIRST bf-reserva NO-LOCK
                    WHERE bf-reserva.nr-ord-produ = ord-prod.nr-ord-produ) THEN DO:
        
        /* Traduz o código do estado para texto */
        CASE ord-prod.estado:
            WHEN 1 THEN c-desc-estado = "Nao Iniciada".
            WHEN 2 THEN c-desc-estado = "Liberada".
            WHEN 3 THEN c-desc-estado = "Alocada".
            WHEN 4 THEN c-desc-estado = "Separada".
            WHEN 5 THEN c-desc-estado = "Requisitada".
            WHEN 6 THEN c-desc-estado = "Iniciada".
            OTHERWISE   c-desc-estado = STRING(ord-prod.estado).
        END CASE.

        /* Busca a descrição do item */
        FIND FIRST item NO-LOCK 
             WHERE item.it-codigo = ord-prod.it-codigo NO-ERROR.

        /* Imprime a linha no arquivo CSV */
        PUT UNFORMATTED 
            ord-prod.cod-estabel ";"
            ord-prod.nr-ord-produ ";"
            ord-prod.it-codigo ";"
            (IF AVAILABLE item THEN item.desc-item ELSE "Item nao encontrado") ";"
            c-desc-estado ";"
            ord-prod.dt-emissao SKIP.
            
    END. /* IF NOT CAN-FIND */
END. /* FOR EACH ord-prod */

/* Fecha a gravação do arquivo físico */
OUTPUT CLOSE.

/* --- FINALIZAÇÃO DA BARRA DE PROGRESSO --- */
RUN pi-acompanhar IN h-acomp (INPUT "Finalizando...").
/* É fundamental deletar a procedure da memória no final */
IF VALID-HANDLE(h-acomp) THEN DELETE PROCEDURE h-acomp.

MESSAGE "Relatorio gerado com sucesso!" SKIP(1)
               "Salvo em C:\Temp" SKIP(1)
               "Pressione OK para visualizar."
               VIEW-AS ALERT-BOX INFORMATION TITLE "Concluído".

/* Executa o arquivo diretamente via CMD para abrir no programa padrão (Excel) */
OS-COMMAND NO-WAIT VALUE('start "" "' +  "c:\temp\OPs_sem_reserva.csv" + '"').
