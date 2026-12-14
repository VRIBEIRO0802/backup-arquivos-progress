import { useState } from 'react';
import { UiStateProvider, useUiState } from './core/uiState';
import { ReportShell } from './report/ReportShell';
import { REPORT_CONFIG } from './report.config';
import './App.css';

function AppShell() {
  const ui = useUiState();
  // Calculado de forma síncrona (não em useEffect) para o ReportShell nunca
  // chegar a montar - e disparar a consulta "listar" - quando o acesso é
  // restrito. Em useEffect o ReportShell monta no primeiro render antes do
  // bloqueio ser aplicado, e a chamada já sai (visível no F12).
  const [acessoBloqueado] = useState(() => /*window.self === window.top*/ false);

  return (
    <>
      {acessoBloqueado ? (
        <div className="tela-bloqueio">
          <div className="tela-bloqueio-card">
            <h2>Acesso Restrito</h2>
            <hr />
            <p>Esta aplicação só pode ser acessada por dentro<br />do Menu Oficial do TOTVS Datasul.</p>
          </div>
        </div>
      ) : (
        <ReportShell config={REPORT_CONFIG} />
      )}

      {ui.carregando && (
        <div className="loading-overlay">
          <div className="spinner" />
          <h3 className="loading-text">{ui.textoCarregando}</h3>
        </div>
      )}

      {ui.modalVisivel && (
        <div className="modal-backdrop-custom">
          <div className={`modal-box${ui.modalIsErro ? ' erro' : ''}`}>
            <div className="modal-box-body">{ui.modalTexto}</div>
            <button type="button" className="btn btn-default btn-lg btn-block" onClick={ui.fecharModal}>Entendi</button>
          </div>
        </div>
      )}
    </>
  );
}

export default function App() {
  return (
    <UiStateProvider>
      <AppShell />
    </UiStateProvider>
  );
}
