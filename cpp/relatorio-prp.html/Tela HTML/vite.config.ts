import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// base: './' gera caminhos relativos nos assets (em vez de absolutos a
// partir da raiz do domínio) — combinado com o <base href> dinâmico do
// index.html, é o que permite publicar em qualquer subpasta do Datasul,
// mesmo truque que usamos no Angular.
export default defineConfig({
  plugins: [react()],
  base: './'
})
