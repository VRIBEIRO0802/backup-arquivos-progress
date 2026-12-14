//ASSIGN p-dir-geracao = "\\10.10.1.54\Arquivos\depto\logistica\TOTVS\Fotos\".
ASSIGN p-dir-geracao = "\\10.10.1.12\Fotos\Fotos".


IF SUBSTRING(p-dir-geracao,LENGTH(p-dir-geracao),1) <> "\" THEN 
    ASSIGN p-dir-geracao = p-dir-geracao  + "\".

ASSIGN p-dir-geracao = p-dir-geracao + 
                       REPLACE(REPLACE(p-nome-abrev,"/","-"),"\","-")
                       + "_" + 
                       p-nr-pedcli
                       + "_" + 
                       p-nr-embalagem
                       + "\".

OS-CREATE-DIR VALUE(p-dir-geracao).

   /*
MESSAGE  "MENSAGEM" p-dir-geracao OS-ERROR
    VIEW-AS ALERT-BOX INFORMATION BUTTONS OK.
    
             */
