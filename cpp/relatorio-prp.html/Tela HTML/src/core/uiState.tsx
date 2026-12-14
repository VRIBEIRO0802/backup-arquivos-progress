import { createContext, useContext, useState, useCallback } from 'react';
import type { ReactNode } from 'react';

interface UiState {
  carregando: boolean;
  textoCarregando: string;
  modalVisivel: boolean;
  modalTexto: string;
  modalIsErro: boolean;
  mostrarLoading: (texto?: string) => void;
  ocultarLoading: () => void;
  mostrarModal: (texto: string, isErro?: boolean) => void;
  fecharModal: () => void;
}

const UiStateContext = createContext<UiState | null>(null);

/**
 * Substitui o UiStateService (Angular) / UtilsService.showLoading/showModal
 * (AngularJS). Em vez de injeção de dependência, React usa Context: o
 * <UiStateProvider> guarda o estado, e qualquer componente descendente
 * lê/aciona via useUiState() — sem precisar passar props manualmente
 * por cada nível da árvore.
 */
export function UiStateProvider({ children }: { children: ReactNode }) {
  const [carregando, setCarregando] = useState(false);
  const [textoCarregando, setTextoCarregando] = useState('Processando...');
  const [modalVisivel, setModalVisivel] = useState(false);
  const [modalTexto, setModalTexto] = useState('');
  const [modalIsErro, setModalIsErro] = useState(false);

  const mostrarLoading = useCallback((texto?: string) => {
    setTextoCarregando(texto || 'Processando...');
    setCarregando(true);
  }, []);

  const ocultarLoading = useCallback(() => setCarregando(false), []);

  const mostrarModal = useCallback((texto: string, isErro = false) => {
    setModalTexto(texto);
    setModalIsErro(isErro);
    setModalVisivel(true);
  }, []);

  const fecharModal = useCallback(() => setModalVisivel(false), []);

  const value: UiState = {
    carregando, textoCarregando, modalVisivel, modalTexto, modalIsErro,
    mostrarLoading, ocultarLoading, mostrarModal, fecharModal
  };

  return <UiStateContext.Provider value={value}>{children}</UiStateContext.Provider>;
}

export function useUiState(): UiState {
  const ctx = useContext(UiStateContext);
  if (!ctx) throw new Error('useUiState precisa estar dentro de um <UiStateProvider>');
  return ctx;
}
