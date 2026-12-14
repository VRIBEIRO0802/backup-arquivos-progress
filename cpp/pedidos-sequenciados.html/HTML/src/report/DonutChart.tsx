import { useEffect, useState } from 'react';

export interface DonutChartSegment {
  label: string;
  value: number;
  color: string;
}

interface DonutChartProps {
  data: DonutChartSegment[];
  size?: number;
  strokeWidth?: number;
  centerContent?: React.ReactNode;
  /** Label do segmento em destaque — controlado de fora pra sincronizar
   *  o hover do gráfico com o hover da legenda (ver ModalIndicadores). */
  hoveredLabel?: string | null;
  onHoverChange?: (label: string | null) => void;
  onSegmentClick?: (label: string) => void;
}

/**
 * Donut em SVG puro (sem lib de gráfico) com traço arredondado, animação de
 * entrada (o arco "desenha" do zero até o tamanho final ao montar) e
 * destaque (glow + leve zoom) no segmento sob o mouse.
 */
export function DonutChart({
  data, size = 200, strokeWidth = 22, centerContent, hoveredLabel, onHoverChange, onSegmentClick
}: DonutChartProps) {
  // Monta com o traço zerado e, um frame depois, aplica o tamanho real —
  // a transição CSS em stroke-dasharray/offset faz o arco "desenhar".
  const [animado, setAnimado] = useState(false);
  useEffect(() => {
    const raf = requestAnimationFrame(() => setAnimado(true));
    return () => cancelAnimationFrame(raf);
  }, []);

  const total = data.reduce((soma, s) => soma + s.value, 0) || 1;
  const radius = size / 2 - strokeWidth / 2;
  const circunferencia = 2 * Math.PI * radius;
  const centroDiametro = size - strokeWidth * 2.2;
  // Com algo em hover, apaga um pouco os outros segmentos pra guiar o olho
  // pro que está sendo apontado (no gráfico ou na legenda) — evita que o
  // donut vire um bloco de cor só, sem hierarquia visual.
  const algumEmHover = hoveredLabel != null;

  let acumulado = 0;

  return (
    <div
      className="donut-chart-wrap"
      style={{ width: size, height: size }}
      onMouseLeave={() => onHoverChange?.(null)}
    >
      <svg width={size} height={size} viewBox={`0 0 ${size} ${size}`} className="donut-chart-svg">
        <circle
          cx={size / 2} cy={size / 2} r={radius}
          fill="transparent" stroke="var(--color-border)" strokeWidth={strokeWidth}
        />
        {data.map((seg, idx) => {
          if (seg.value <= 0) return null;
          const percentual = (seg.value / total) * 100;
          const comprimento = (percentual / 100) * circunferencia;
          const offset = (acumulado / 100) * circunferencia;
          acumulado += percentual;
          const ativo = hoveredLabel === seg.label;
          return (
            <circle
              key={seg.label}
              cx={size / 2} cy={size / 2} r={radius}
              fill="transparent"
              stroke={seg.color}
              strokeWidth={strokeWidth}
              strokeLinecap="round"
              strokeDasharray={animado ? `${comprimento} ${circunferencia}` : `0 ${circunferencia}`}
              strokeDashoffset={-offset}
              className={`donut-chart-segmento${ativo ? ' ativo' : ''}`}
              style={{
                transitionDelay: `${idx * 60}ms`,
                filter: ativo ? `drop-shadow(0 0 6px ${seg.color})` : 'none',
                opacity: algumEmHover && !ativo ? 0.35 : 1
              }}
              onMouseEnter={() => onHoverChange?.(seg.label)}
              onClick={() => onSegmentClick?.(seg.label)}
            />
          );
        })}
      </svg>
      {centerContent && (
        <div className="donut-chart-centro" style={{ width: centroDiametro, height: centroDiametro }}>
          {centerContent}
        </div>
      )}
    </div>
  );
}
