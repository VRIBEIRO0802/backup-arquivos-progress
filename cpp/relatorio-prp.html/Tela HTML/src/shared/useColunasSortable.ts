import { useEffect, useRef } from 'react';
import Sortable from 'sortablejs';

/**
 * Substitui a diretiva colunasSortable (AngularJS) / ColunasSortableDirective
 * (Angular). Em React, a forma idiomática de embrulhar uma lib de DOM
 * imperativa como o SortableJS é um hook: devolve um `ref` pra você colocar
 * no elemento container, e chama `onReorder` quando o usuário solta a coluna.
 *
 * Uso: const colunasRef = useColunasSortable(onReorder);
 *      <div ref={colunasRef}>...</div>
 */
export function useColunasSortable(onReorder: (de: number, para: number) => void) {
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
  }, []);

  return containerRef;
}
