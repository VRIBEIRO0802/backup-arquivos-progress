import { useEffect, useRef } from 'react';
import Sortable from 'sortablejs';

/**
 * Substitui a diretiva colunasSortable (AngularJS) / ColunasSortableDirective
 * (Angular). Em React, a forma idiomática de embrulhar uma lib de DOM
 * imperativa como o SortableJS é um hook: devolve um `ref` pra você colocar
 * no elemento container, e chama `onReorder` quando o usuário solta a coluna.
 *
 * Uso: const colunasRef = useColunasSortable(onReorder, colunasAberto);
 *      <div ref={colunasRef}>...</div>
 *
 * O container só existe no DOM quando o painel de colunas está aberto
 * (`colunasAberto && <div ref={colunasRef}>`). Por isso o `ativo` precisa
 * entrar nas dependências do efeito: sem ele, o efeito rodaria uma única
 * vez na montagem do componente pai — antes do painel existir — e o
 * Sortable nunca seria criado de verdade (containerRef.current ficava null).
 */
export function useColunasSortable(onReorder: (de: number, para: number) => void, ativo: boolean) {
  const containerRef = useRef<HTMLDivElement>(null);
  // Guarda a versão mais recente do callback sem precisar recriar o
  // Sortable a cada render (evita destruir/recriar a instância à toa).
  const onReorderRef = useRef(onReorder);
  onReorderRef.current = onReorder;

  useEffect(() => {
    const el = containerRef.current;
    if (!el) return;

    const instancia = Sortable.create(el, {
      animation: 150,
      handle: '.coluna-drag-handle',
      onEnd: (evt) => {
        if (evt.oldIndex === undefined || evt.newIndex === undefined) return;
        onReorderRef.current(evt.oldIndex, evt.newIndex);
      }
    });

    return () => instancia.destroy();
  }, [ativo]);

  return containerRef;
}
