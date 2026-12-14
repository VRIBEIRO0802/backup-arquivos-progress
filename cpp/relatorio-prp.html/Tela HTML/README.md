# Saldo de Estoque e Reposição (PRP) — React + Vite

Mesma tela, agora em React (era Angular antes disso, AngularJS 1.x
originalmente). Backend ABL não muda.

## Rodando localmente

```bash
npm install
npm run dev     # localhost:5173, com hot-reload
```

## Build de produção (offline)

```bash
npm run build
```

Gera `dist/` — HTML/JS/CSS estáticos, sem chamada externa em tempo de
execução (testei com grep no bundle final, só sobram strings internas do
SheetJS e comentários de licença, nada de rede de verdade).

## Deploy no Datasul

Copie o conteúdo de `dist/` pro lugar publicado, junto com a logo em
`public/assets/img/LogoCasp.png` (crie essa pasta antes do build). O
`<base href>` dinâmico no `index.html` cuida de funcionar numa subpasta,
igual no projeto Angular.

## Diferenças de arquitetura em relação à versão Angular

- `signal`/`computed()` → `useState`/`useMemo`
- `UiStateService` (injeção de dependência) → Context + hook (`useUiState`)
- Diretiva do SortableJS → hook (`useColunasSortable`)
- Pipe `numberBr` → função pura
- `HttpClient` → `fetch` nativo
