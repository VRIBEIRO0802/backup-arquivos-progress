# Projeto-modelo de Relatório — React + Vite

Equivalente React do report.config.ts (Angular) / relatorio.ctrl.js
(AngularJS). Backend ABL genérico não muda nada.

## Como criar um relatório novo a partir daqui

1. Duplique esta pasta inteira com o nome do relatório novo.
2. Edite **só o `src/report.config.ts`**: appId, títulos, apiBaseUrl,
   colunas, filtros e cartaoDestaque se precisar.
3. Renomeie os arquivos ABL e escreva a query real em pi-listar, com os
   mesmos `key` usados no report.config.ts.
4. Coloque a logo em `public/assets/img/LogoCasp.png`.
5. `npm install` (uma vez, com internet) e `npm run build`.
6. Copie `dist/*` pro lugar publicado no Datasul.

## O que é genérico (não mexe) vs. específico (mexe)

- `src/core/` e `src/shared/` — genéricos.
- `src/report/` — o "motor" (filtro, ordenação, colunas arrastáveis,
  exportar Excel, cartão de destaque). Genérico.
- `src/report.config.ts` — o único arquivo específico de cada relatório.
- `src/App.tsx` — casca (bloqueio de iframe, loading, modal).

## Testado

Build com o config placeholder e com um config simulando um relatório
real (cartaoDestaque ativo + filtro range e texto) — os dois passaram
limpos, sem erro de tipo e sem URL externa no bundle final.

## Pendência conhecida

A tabela usa o índice do array como `key` do React (não tem como saber
de antemão o campo-chave de cada relatório). Funciona bem pro volume
desses relatórios; dá pra evoluir com um `chavePrimaria?: string`
opcional no RelatorioConfig depois, se precisar.
