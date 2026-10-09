# MultiPattern Pro — Indicador múltiple de patrones para MetaTrader 5

Indicador de **MetaTrader 5 (MQL5)** que muestra un **panel de botones** en el
gráfico. Al pulsar el botón de un patrón, el indicador **busca y dibuja** todas
las apariciones de ese patrón en la **temporalidad (timeframe) actual**.

Incluye dos familias de patrones:

* **Velas japonesas** (18 patrones): envolventes, martillos, dojis, estrellas,
  soldados/cuervos, haramis, marubozu, pin bars…
* **Figuras chartistas** (16 figuras): doble/triple techo y suelo,
  Hombro-Cabeza-Hombro, triángulos, cuñas, canales, rectángulos y banderas.

---

## 1. Aspecto del panel

```
┌───────────────────────────────────────────┐
│  MULTI PATTERN PRO                     [-] │   <- botón plegar/expandir
│  VELAS JAPONESAS                           │
│  [Env. Alcista] [Env. Bajista]             │
│  [Martillo]     [H. Colgado]               │
│  [Est. Fugaz]   [M. Invertido]             │
│  ...                                       │
│  FIGURAS CHARTISTAS                        │
│  [Doble Techo]  [Doble Suelo]              │
│  [Triple Techo] [Triple Suelo]             │
│  [HCH]          [HCH Inv.]                 │
│  ...                                       │
│  [MOSTRAR TODOS] [OCULTAR TODOS]           │
└───────────────────────────────────────────┘
```

* Botón **verde** = patrón activo (se está buscando y dibujando).
* Botón **gris** = patrón inactivo.
* **MOSTRAR TODOS / OCULTAR TODOS** activan o desactivan todo de golpe.
* El botón **[-] / [+]** pliega el panel a una sola línea.

---

## 2. Instalación

1. En MetaTrader 5: **Archivo → Abrir carpeta de datos**.
2. Copia la carpeta `MultiPatternPro` dentro de `MQL5\Indicators\`, de forma que
   quede:

   ```
   MQL5\Indicators\MultiPatternPro\MultiPatternPro.mq5
   MQL5\Indicators\MultiPatternPro\PatternTypes.mqh
   MQL5\Indicators\MultiPatternPro\Drawing.mqh
   MQL5\Indicators\MultiPatternPro\PivotEngine.mqh
   MQL5\Indicators\MultiPatternPro\CandlePatterns.mqh
   MQL5\Indicators\MultiPatternPro\ChartPatterns.mqh
   MQL5\Indicators\MultiPatternPro\PatternPanel.mqh
   ```

3. Abre `MultiPatternPro.mq5` en **MetaEditor** y pulsa **Compilar** (F7).
4. En el gráfico: **Insertar → Indicadores → Personalizados → MultiPatternPro**.

---

## 3. Uso rápido

1. Arrastra el indicador al gráfico (por ejemplo XAUUSD H1, como en la imagen).
2. Pulsa, por ejemplo, **[Doble Techo]**: el indicador buscará los dobles techos
   de ese timeframe y los dibujará con sus líneas de techo y cuello.
3. Pulsa **[Martillo]** y verás los martillos marcados con un rectángulo.
4. Vuelve a pulsar un botón activo para **apagarlo**.
5. Al **cambiar de temporalidad**, el indicador recalcula automáticamente en la
   nueva temporalidad.

---

## 4. Parámetros

| Entrada | Por defecto | Descripción |
|---|---|---|
| `InpShowPanel` | true | Mostrar el panel de botones. |
| `InpPanelX` / `InpPanelY` | 12 / 24 | Posición del panel en el gráfico. |
| `InpStartAllOn` | false | Arrancar con todos los patrones activos. |
| `InpMaxBars` | 1200 | Barras analizadas hacia atrás. |
| `InpMaxPerPattern` | 3 | Máximo de figuras dibujadas por patrón. |
| `InpZigZagDepth` | 6 | Profundidad del fractal para los pivotes. |
| `InpMinBarsPivot` | 3 | Separación mínima entre pivotes. |
| `InpFontSize` | 8 | Tamaño de las etiquetas. |
| `InpShowLabels` | true | Mostrar el nombre del patrón. |

---

## 5. Cómo funciona

* **Pivotes (ZigZag por fractales):** se detectan máximos y mínimos locales
  confirmados (`InpZigZagDepth` barras a cada lado) y se comprimen en una lista
  alterna alto/bajo. Sobre esa "columna vertebral" se reconocen las figuras.
* **Velas japonesas:** se evalúan reglas clásicas de cuerpo, sombras y rango,
  con umbrales en `CandleParams`.
* **Figuras chartistas:** se ajustan líneas de máximos y mínimos de las últimas
  ventanas de pivotes y se clasifican por pendiente (plana / sube / baja),
  convergencia (triángulo/cuña) y paralelismo (canal/rectángulo). Los patrones
  de reversión comparan la igualdad de picos/valles y la altura de la cabeza.
* Solo se analizan **barras cerradas**, para evitar que el patrón parpadee en la
  vela en formación.

---

## 6. Catálogo de patrones

### Velas japonesas

| Botón | Nombre | Sesgo |
|---|---|---|
| Env. Alcista | Envolvente alcista | Alcista |
| Env. Bajista | Envolvente bajista | Bajista |
| Martillo | Martillo | Alcista |
| H. Colgado | Hombre colgado | Bajista |
| Est. Fugaz | Estrella fugaz | Bajista |
| M. Invertido | Martillo invertido | Alcista |
| Doji | Doji | Neutro |
| D. Libelula | Doji libelula | Alcista |
| D. Lapida | Doji lapida | Bajista |
| E. Manana | Estrella de la manana | Alcista |
| E. Tarde | Estrella del atardecer | Bajista |
| 3 Soldados | Tres soldados blancos | Alcista |
| 3 Cuervos | Tres cuervos negros | Bajista |
| Harami Alc. | Harami alcista | Alcista |
| Harami Baj. | Harami bajista | Bajista |
| Marubozu | Marubozu | Neutro |
| Pin Alcista | Pin bar alcista | Alcista |
| Pin Bajista | Pin bar bajista | Bajista |

### Figuras chartistas

| Botón | Nombre | Sesgo |
|---|---|---|
| Doble Techo | Doble techo | Bajista |
| Doble Suelo | Doble suelo | Alcista |
| Triple Techo | Triple techo | Bajista |
| Triple Suelo | Triple suelo | Alcista |
| HCH | Hombro-Cabeza-Hombro | Bajista |
| HCH Inv. | HCH invertido | Alcista |
| Tri. Asc. | Triangulo ascendente | Alcista |
| Tri. Desc. | Triangulo descendente | Bajista |
| Tri. Sim. | Triangulo simetrico | Neutro |
| Cuna Asc. | Cuna ascendente | Bajista |
| Cuna Desc. | Cuna descendente | Alcista |
| Rectangulo | Rectangulo (rango) | Neutro |
| Canal Asc. | Canal ascendente | Alcista |
| Canal Desc. | Canal descendente | Bajista |
| Bandera Alc. | Bandera alcista | Alcista |
| Bandera Baj. | Bandera bajista | Bajista |

Los colores del dibujo siguen el sesgo: **verde** = alcista, **rojo** = bajista,
**dorado** = neutro.

---

## 7. Notas y ajustes

* Si ves **demasiadas** figuras: sube `InpZigZagDepth` (pivotes mas grandes),
  sube `InpMinBarsPivot` o baja `InpMaxPerPattern`.
* Si ves **pocas**: baja `InpZigZagDepth` e `InpMinBarsPivot`.
* En temporalidades muy bajas (M1/M5) conviene subir `InpZigZagDepth` (8-12)
  para filtrar ruido.
* Las tolerancias geometricas estan centralizadas en `DefaultChartParams()`
  (`flatFrac`, `convergeFrac`, `parallelFrac`, `eqFrac`, `hchHeadFrac`,
  `impulseFrac`) y las de velas en `DefaultCandleParams()`; se pueden afinar ahi.

> Aviso: el reconocimiento de figuras es una **ayuda visual**, no una senal de
> entrada. Confirma siempre con contexto de tendencia, volumen y gestion del
> riesgo.

