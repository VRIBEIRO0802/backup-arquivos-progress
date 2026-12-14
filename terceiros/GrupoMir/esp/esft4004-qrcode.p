/*------------------------------------------------------------------------
    Programa  : esft4004-qrcode.p
    Objetivo  :   Gerar PDF de romaneio log¡stico via HTML, criptografar 
                  e enviar ao SharePoint via Graph API.
    Autor      : Vitor Ribeiro
----------------------------------------------------------------------*/

DEFINE INPUT  PARAMETER p-nome-abrev   AS CHARACTER NO-UNDO.
DEFINE INPUT  PARAMETER p-nr-pedcli    AS CHARACTER NO-UNDO.
DEFINE INPUT  PARAMETER p-nr-embalagem AS INTEGER   NO-UNDO.

DEFINE OUTPUT PARAMETER p-link-azure   AS CHARACTER NO-UNDO INITIAL "OFFLINE".
DEFINE OUTPUT PARAMETER p-senha-pdf    AS CHARACTER NO-UNDO INITIAL "".

/* Vari veis de Controle e Caminhos */
DEFINE VARIABLE c-arq-html         AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-arq-pdf-aberto   AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-arq-pdf-trancado AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-comando-os       AS CHARACTER NO-UNDO.

/* Usando o path de trabalho do Linux */
DEFINE VARIABLE c-path-tmp         AS CHARACTER NO-UNDO INITIAL "/usr/wrk/".
DEFINE VARIABLE c-nome-base        AS CHARACTER NO-UNDO.

/* =====================================================================
   1. Gera‡Æo de Senha e Nomenclatura
   ===================================================================== */
ASSIGN p-senha-pdf = STRING(RANDOM(100000, 999999),"999999").

ASSIGN c-nome-base        = "rm_" + REPLACE(p-nome-abrev,"/","-") + "_" + p-nr-pedcli + "_" + STRING(p-nr-embalagem)
       c-arq-html         = c-path-tmp + c-nome-base + ".html"
       c-arq-pdf-aberto   = c-path-tmp + c-nome-base + "_aberto.pdf"
       c-arq-pdf-trancado = c-path-tmp + c-nome-base + "_trancado.pdf".

/* =====================================================================
   2. MONTAGEM DO LAYOUT (HTML)
   ===================================================================== */
OUTPUT TO VALUE(c-arq-html).

/* Cabe‡alho do HTML com estilo CSS b sico da CASP */
PUT UNFORMATTED 
    "<html>" SKIP
    "<head><style>" SKIP
    "body { font-family: 'Segoe UI', Arial, sans-serif; }" SKIP
    "table { width: 100%; border-collapse: collapse; }" SKIP
    "th { background-color: #333; color: white; padding: 8px; text-align: left; }" SKIP
    "td { border: 1px solid #ddd; padding: 8px; }" SKIP
    "</style></head>" SKIP
    "<body>" SKIP
    "<h2>ROMANEIO DE EMBARQUE DIGITAL</h2>" SKIP
    "<b>Pedido:</b> " p-nr-pedcli " | <b>Volume:</b> " p-nr-embalagem "<br><br>" SKIP
    "<table>" SKIP
    "<tr><th>Item</th><th>Descri‡Æo</th><th>Un.</th><th>Qtde</th></tr>" SKIP.

/* A L¢gica de Extra‡Æo Baseada no esft4006rp.p */
FOR EACH es-ped-item-embal NO-LOCK
   WHERE es-ped-item-embal.nome-abrev   = p-nome-abrev
     AND es-ped-item-embal.nr-pedcli    = p-nr-pedcli
     AND es-ped-item-embal.nr-embalagem = p-nr-embalagem:
     
     FOR FIRST es-ped-item-separ NO-LOCK
         WHERE es-ped-item-separ.nome-abrev   = es-ped-item-embal.nome-abrev
           AND es-ped-item-separ.nr-pedcli    = es-ped-item-embal.nr-pedcli
           AND es-ped-item-separ.nr-embalagem = es-ped-item-embal.nr-embalagem,
         FIRST item NO-LOCK
         WHERE item.it-codigo = es-ped-item-separ.it-codigo:
         
         /* Imprime a linha da tabela no HTML */
         PUT UNFORMATTED 
             "<tr>"
             "<td>" item.it-codigo "</td>"
             "<td>" item.desc-item "</td>"
             "<td>" item.un "</td>"
             "<td>" STRING(es-ped-item-separ.qt-separada) "</td>"
             "</tr>" SKIP.
     END.
END.

/* Fechamento do arquivo HTML */
PUT UNFORMATTED "</table></body></html>" SKIP.
OUTPUT CLOSE.

/* =====================================================================
   3. CONVERSÇO E CRIPTOGRAFIA (Terminal Linux)
   ===================================================================== */
/* Converte o HTML para PDF (Necess rio instalar wkhtmltopdf ou weasyprint no Linux) */
ASSIGN c-comando-os = "wkhtmltopdf " + c-arq-html + " " + c-arq-pdf-aberto.
OS-COMMAND SILENT VALUE(c-comando-os).

/* Tranca o arquivo gerado com o qpdf */
ASSIGN c-comando-os = "qpdf --encrypt " + p-senha-pdf + " " + p-senha-pdf + " 256 -- " + c-arq-pdf-aberto + " " + c-arq-pdf-trancado.
OS-COMMAND SILENT VALUE(c-comando-os).

/* ... Segue para a l¢gica das 3 pancadas do cURL na Microsoft (SharePoint) ... */
