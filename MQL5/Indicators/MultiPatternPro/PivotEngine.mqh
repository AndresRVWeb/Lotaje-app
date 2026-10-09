//+------------------------------------------------------------------+
//|                                                 PivotEngine.mqh  |
//|  MultiPattern Pro - Deteccion de pivotes (ZigZag por fractales)  |
//|  Los pivotes son los "esqueletos" sobre los que se reconocen las |
//|  figuras chartistas (dobles techos, HCH, triangulos, cunas...).  |
//+------------------------------------------------------------------+
#ifndef __PIVOTENGINE_MQH__
#define __PIVOTENGINE_MQH__

//+------------------------------------------------------------------+
//| Un pivote (maximo o minimo local confirmado)                      |
//+------------------------------------------------------------------+
struct Pivot
{
   int      bar;     // indice en las series (0 = barra mas antigua)
   datetime time;    // hora del pivote
   double   price;   // precio del pivote
   bool     isHigh;  // true = maximo, false = minimo
};

//+------------------------------------------------------------------+
//| Motor de pivotes                                                  |
//+------------------------------------------------------------------+
class CPivotEngine
{
private:
   int    m_depth;       // barras a cada lado para confirmar el fractal
   int    m_minBars;     // separacion minima entre pivotes
   Pivot  m_piv[];       // pivotes finales (oldest -> newest)

public:
   //--- Configuracion --------------------------------------------
   void SetDepth(const int d)   { m_depth   = (d < 1 ? 1 : d); }
   void SetMinBars(const int m) { m_minBars = (m < 1 ? 1 : m); }
   int  Depth()   const { return m_depth; }
   int  Count()   const { return ArraySize(m_piv); }
   Pivot Get(const int i) const { return m_piv[i]; }

   //--- Detecta los pivotes sobre las series indicadas -------------
   void Detect(const double &high[], const double &low[],
               const datetime &time[], const int rates_total,
               const int maxBars)
   {
      ArrayResize(m_piv, 0);
      int d = m_depth;
      if(rates_total < 2 * d + 3)
         return;

      int from = d;
      int to   = rates_total - d - 1;
      if(maxBars > 0 && rates_total - maxBars > from)
         from = rates_total - maxBars;

      //--- 1) Recolecta fractales (oldest -> newest) --------------
      Pivot raw[];
      ArrayResize(raw, 0);
      for(int i = from; i <= to; i++)
      {
         bool isHigh = true, isLow = true;
         for(int k = 1; k <= d; k++)
         {
            if(high[i] < high[i - k] || high[i] <= high[i + k]) isHigh = false;
            if(low[i]  > low[i - k]  || low[i]  >= low[i + k])  isLow  = false;
            if(!isHigh && !isLow) break;
         }
         if(isHigh || isLow)
         {
            Pivot p;
            p.bar    = i;
            p.time   = time[i];
            p.price  = (isHigh ? high[i] : low[i]);
            p.isHigh = isHigh;
            int n = ArraySize(raw);
            ArrayResize(raw, n + 1);
            raw[n] = p;
         }
      }

      //--- 2) Comprime alternando altos/bajos ---------------------
      for(int i = 0; i < ArraySize(raw); i++)
      {
         int n = ArraySize(m_piv);
         if(n == 0)
         {
            ArrayResize(m_piv, 1);
            m_piv[0] = raw[i];
            continue;
         }
         Pivot last = m_piv[n - 1];
         if(raw[i].isHigh == last.isHigh)
         {
            // mismo tipo: conserva el mas extremo
            bool replace = (raw[i].isHigh ? (raw[i].price > last.price)
                                          : (raw[i].price < last.price));
            if(replace) m_piv[n - 1] = raw[i];
         }
         else
         {
            // alterna: exige separacion minima
            if(raw[i].bar - last.bar < m_minBars)
            {
               // demasiado cerca: conserva el mas extremo y evita ruido
               // (solo si el nuevo extremo supera al ultimo del mismo tipo anterior)
               continue;
            }
            ArrayResize(m_piv, n + 1);
            m_piv[n] = raw[i];
         }
      }
   }
};

#endif // __PIVOTENGINE_MQH__
