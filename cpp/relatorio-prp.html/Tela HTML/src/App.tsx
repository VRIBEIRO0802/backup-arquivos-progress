import { useEffect, useState } from 'react';
import { UiStateProvider, useUiState } from './core/uiState';
import { SaldoReposicao } from './saldo-reposicao/SaldoReposicao';
import './App.css';

function AppShell() {
  const ui = useUiState();
  // Substitui o app.run(['$window', ...]) do AngularJS antigo
  const [acessoBloqueado, setAcessoBloqueado] = useState(false);

  useEffect(() => {
    if (window.self === window.top) setAcessoBloqueado(true);
  }, []);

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
        <SaldoReposicao />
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
