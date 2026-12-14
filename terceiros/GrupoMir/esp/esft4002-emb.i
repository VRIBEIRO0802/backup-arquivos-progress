// ASSIGN p-dir-geracao = "\\10.10.1.54\Arquivos\depto\logistica\TOTVS\Fotos_Embarque".
ASSIGN p-dir-geracao = "\\10.10.1.12\Fotos\Fotos_Embarque".

IF SUBSTRING(p-dir-geracao,LENGTH(p-dir-geracao),1) <> "\" THEN 
    ASSIGN p-dir-geracao = p-dir-geracao  + "\".

ASSIGN p-dir-geracao = p-dir-geracao + 
                       REPLACE(REPLACE(p-nome-abrev,"/","-"),"\","-")
                       + "_" + 
                       p-nr-pedcli
                       + "_" + 
                       p-nr-seq-embarq
                       + "\".

OS-CREATE-DIR VALUE(p-dir-geracao).
