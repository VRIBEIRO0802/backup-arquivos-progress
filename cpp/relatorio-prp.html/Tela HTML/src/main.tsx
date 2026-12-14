import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'

// Bootstrap (grid + ícones glyphicon) e a fonte Inter, empacotados via npm
// em vez de CDN — mesmo raciocínio do offline que usamos nos projetos Angular.
import 'bootstrap/dist/css/bootstrap.min.css'
import '@fontsource/inter/400.css'
import '@fontsource/inter/500.css'
import '@fontsource/inter/600.css'
import '@fontsource/inter/700.css'
import '@fontsource/inter/800.css'

import './index.css'
import App from './App.tsx'

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <App />
  </StrictMode>,
)
