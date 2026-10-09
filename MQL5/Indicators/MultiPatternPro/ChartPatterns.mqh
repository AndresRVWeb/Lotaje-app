//+------------------------------------------------------------------+
//|                                               ChartPatterns.mqh  |
//|  MultiPattern Pro - Deteccion de figuras chartistas               |
//|  Trabaja sobre la lista de Pivotes del CPivotEngine.              |
//+------------------------------------------------------------------+
#ifndef __CHARTPATTERNS_MQH__
#define __CHARTPATTERNS_MQH__

#include "PivotEngine.mqh"
#include "PatternTypes.mqh"

//+------------------------------------------------------------------+
//| Parametros de reconocimiento de figuras                           |
//+------------------------------------------------------------------+
struct ChartParams
{
   double flatFrac;       // pendiente "plana" (< x * altura)
   double convergeFrac;   // convergencia del hueco (gapEnd < gapStart*(1-x))
   double parallelFrac;   // hueco ~ constante (paralelo) (+-x)
   double eqFrac;         // igualdad de picos/valles (< x * altura)
   double hchHeadFrac;    // la cabeza sobresale x * altura sobre hombros
   double impulseFrac;    // impulso minimo de la bandera (x * altura consolidacion)
   int    minBarsPivot;   // separacion minima entre pivotes del patron
};

void DefaultChartParams(ChartParams &p)
{
   p.flatFrac      = 0.18;
   p.convergeFrac  = 0.25;
   p.parallelFrac  = 0.35;
   p.eqFrac        = 0.06;
   p.hchHeadFrac   = 0.15;
   p.impulseFrac   = 1.5;
   p.minBarsPivot  = 2;
}

//+------------------------------------------------------------------+
//| Resultado de una figura detectada                                 |
//+------------------------------------------------------------------+
struct ChartMatch
{
   ENUM_PATTERN_ID id;
   //--- linea superior (maximos)
   datetime hiT1, hiT2;
   double   hiP1, hiP2;
   //--- linea inferior (minimos)
   datetime loT1, loT2;
   double   loP1, loP2;
   //--- cuello (patrones de reversion)
   bool     haveNeck;
   datetime neckT1, neckT2;
   double   neckP;
   //--- etiqueta
   datetime labelT;
   double   labelP;
   int      anchorBar;    // barra del pivote mas reciente (para dedup)
};

//--- utilidades ----------------------------------------------------
double AbsD(const double x) { return (x < 0 ? -x : x); }

//+------------------------------------------------------------------+
//| Extrae, de la ventana [s..s+cnt-1], las lineas de maximos y       |
//| minimos (primera y ultima ocurrencia de cada tipo)                |
//+------------------------------------------------------------------+
bool WindowLines(const CPivotEngine &eng, const int s, const int cnt,
                 Pivot &hiFirst, Pivot &hiLast, Pivot &loFirst, Pivot &loLast,
                 double &height)
{
   bool haveHi=false, haveLo=false;
   hiFirst.bar=0; hiLast.bar=0; loFirst.bar=0; loLast.bar=0;
   double mx=-DBL_MAX, mn=DBL_MAX;
   for(int k=0;k<cnt;k++)
   {
      Pivot p = eng.Get(s+k);
      if(p.price>mx) mx=p.price;
      if(p.price<mn) mn=p.price;
      if(p.isHigh)
      {
         if(!haveHi){ hiFirst=p; hiLast=p; haveHi=true; }
         else hiLast=p;
      }
      else
      {
         if(!haveLo){ loFirst=p; loLast=p; haveLo=true; }
         else loLast=p;
      }
   }
   height = mx - mn;
   return (haveHi && haveLo && hiFirst.bar!=hiLast.bar && loFirst.bar!=loLast.bar);
}

//+------------------------------------------------------------------+
//| Patrones de reversion de 3 pivotes: doble techo / doble suelo     |
//+------------------------------------------------------------------+
bool DetectDouble(const CPivotEngine &eng, const int s, const ChartParams &cp, ChartMatch &m)
{
   Pivot p0 = eng.Get(s), p1 = eng.Get(s+1), p2 = eng.Get(s+2);
   if(p2.bar - p0.bar < cp.minBarsPivot * 2) return false;

   if(p0.isHigh && p2.isHigh && !p1.isHigh)             // techo
   {
      double height = MathMax(p0.price, p2.price) - p1.price;
      if(height <= 0) return false;
      if(AbsD(p0.price - p2.price) > cp.eqFrac * height) return false;
      m.id       = PAT_DOUBLE_TOP;
      m.hiT1=p0.time; m.hiP1=p0.price;
      m.hiT2=p2.time; m.hiP2=p2.price;
      m.loT1=p0.time; m.loP1=p1.price;
      m.loT2=p2.time; m.loP2=p1.price;
      m.haveNeck=true; m.neckT1=p0.time; m.neckT2=p2.time; m.neckP=p1.price;
      m.labelT = p2.time;
      m.labelP = MathMax(p0.price, p2.price);
      m.anchorBar = p2.bar;
      return true;
   }
   if(!p0.isHigh && !p2.isHigh && p1.isHigh)            // suelo
   {
      double height = p1.price - MathMin(p0.price, p2.price);
      if(height <= 0) return false;
      if(AbsD(p0.price - p2.price) > cp.eqFrac * height) return false;
      m.id       = PAT_DOUBLE_BOTTOM;
      m.hiT1=p0.time; m.hiP1=p1.price;
      m.hiT2=p2.time; m.hiP2=p1.price;
      m.loT1=p0.time; m.loP1=p0.price;
      m.loT2=p2.time; m.loP2=p2.price;
      m.haveNeck=true; m.neckT1=p0.time; m.neckT2=p2.time; m.neckP=p1.price;
      m.labelT = p2.time;
      m.labelP = MathMin(p0.price, p2.price);
      m.anchorBar = p2.bar;
      return true;
   }
   return false;
}

//+------------------------------------------------------------------+
//| Patrones de reversion de 5 pivotes:                              |
//| triple techo/suelo y Hombro-Cabeza-Hombro (y su invertido)        |
//+------------------------------------------------------------------+
bool DetectReversal5(const CPivotEngine &eng, const int s, const ChartParams &cp, ChartMatch &m)
{
   Pivot p0=eng.Get(s), p1=eng.Get(s+1), p2=eng.Get(s+2), p3=eng.Get(s+3), p4=eng.Get(s+4);
   if(p4.bar - p0.bar < cp.minBarsPivot * 4) return false;

   //---------------- TECHO: H L H L H ----------------------------
   if(p0.isHigh && p2.isHigh && p4.isHigh && !p1.isHigh && !p3.isHigh)
   {
      double top   = MathMax(MathMax(p0.price, p2.price), p4.price);
      double bot   = MathMin(p1.price, p3.price);
      double height = top - bot;
      if(height <= 0) return false;
      bool threeEq = (AbsD(p0.price-p2.price) <= cp.eqFrac*height &&
                      AbsD(p2.price-p4.price) <= cp.eqFrac*height &&
                      AbsD(p0.price-p4.price) <= cp.eqFrac*height);
      bool headUp  = (p2.price - MathMax(p0.price,p4.price)) >= cp.hchHeadFrac*height;
      bool shEq    = (AbsD(p0.price - p4.price) <= cp.eqFrac*2.0*height + _Point);
      double lvl   = (p0.price + p4.price) / 2.0;

      if(headUp && shEq)
      {
         m.id = PAT_HSH;
         m.hiT1=p0.time; m.hiP1=p0.price;
         m.hiT2=p4.time; m.hiP2=p4.price;
      }
      else if(threeEq)
      {
         m.id = PAT_TRIPLE_TOP;
         m.hiT1=p0.time; m.hiP1=lvl;
         m.hiT2=p4.time; m.hiP2=lvl;
      }
      else return false;

      m.loT1=p1.time; m.loP1=p1.price;
      m.loT2=p3.time; m.loP2=p3.price;
      m.haveNeck=true; m.neckT1=p1.time; m.neckT2=p3.time; m.neckP=(p1.price+p3.price)/2.0;
      m.labelT=p4.time; m.labelP=top;
      m.anchorBar=p4.bar;
      return true;
   }
   //---------------- SUELO: L H L H L ----------------------------
   if(!p0.isHigh && !p2.isHigh && !p4.isHigh && p1.isHigh && p3.isHigh)
   {
      double bot   = MathMin(MathMin(p0.price, p2.price), p4.price);
      double top   = MathMax(p1.price, p3.price);
      double height = top - bot;
      if(height <= 0) return false;
      bool threeEq = (AbsD(p0.price-p2.price) <= cp.eqFrac*height &&
                      AbsD(p2.price-p4.price) <= cp.eqFrac*height &&
                      AbsD(p0.price-p4.price) <= cp.eqFrac*height);
      bool headDn  = (MathMin(p0.price,p4.price) - p2.price) >= cp.hchHeadFrac*height;
      bool shEq    = (AbsD(p0.price - p4.price) <= cp.eqFrac*2.0*height + _Point);
      double lvl   = (p0.price + p4.price) / 2.0;

      if(headDn && shEq)
      {
         m.id = PAT_HSH_INV;
         m.loT1=p0.time; m.loP1=p0.price;
         m.loT2=p4.time; m.loP2=p4.price;
      }
      else if(threeEq)
      {
         m.id = PAT_TRIPLE_BOTTOM;
         m.loT1=p0.time; m.loP1=lvl;
         m.loT2=p4.time; m.loP2=lvl;
      }
      else return false;

      m.hiT1=p1.time; m.hiP1=p1.price;
      m.hiT2=p3.time; m.hiP2=p3.price;
      m.haveNeck=true; m.neckT1=p1.time; m.neckT2=p3.time; m.neckP=(p1.price+p3.price)/2.0;
      m.labelT=p4.time; m.labelP=bot;
      m.anchorBar=p4.bar;
      return true;
   }
   return false;
}

//+------------------------------------------------------------------+
//| Figuras geometricas sobre una ventana de 6 pivotes:              |
//| triangulos, cunas, canales y rectangulos                          |
//+------------------------------------------------------------------+
bool DetectFigure(const CPivotEngine &eng, const int s, const ChartParams &cp, ChartMatch &m)
{
   Pivot hiF, hiL, loF, loL; double height;
   if(!WindowLines(eng, s, 6, hiF, hiL, loF, loL, height)) return false;
   if(height <= 0) return false;

   int span = eng.Get(s + 5).bar - eng.Get(s).bar;
   if(span < cp.minBarsPivot * 4) return false;

   double riseH = hiL.price - hiF.price;
   double riseL = loL.price - loF.price;
   double thr   = cp.flatFrac * height;

   bool flatH = (AbsD(riseH) <= thr);
   bool flatL = (AbsD(riseL) <= thr);
   bool upH   = (riseH >  thr);
   bool dnH   = (riseH < -thr);
   bool upL   = (riseL >  thr);
   bool dnL   = (riseL < -thr);

   double gapStart = hiF.price - loF.price;
   double gapEnd   = hiL.price - loL.price;
   if(gapStart <= 0) return false;
   bool converging = (gapEnd < gapStart * (1.0 - cp.convergeFrac));

   ENUM_PATTERN_ID id;
   if(flatH && flatL)                     id = PAT_RECTANGLE;
   else if(flatH && upL)                  id = PAT_TRIANGLE_ASC;
   else if(flatL && dnH)                  id = PAT_TRIANGLE_DESC;
   else if(upH && upL)                    id = converging ? PAT_WEDGE_RISING  : PAT_CHANNEL_UP;
   else if(dnH && dnL)                    id = converging ? PAT_WEDGE_FALLING : PAT_CHANNEL_DOWN;
   else if(dnH && upL)                    id = PAT_TRIANGLE_SYM;
   else return false;

   m.id    = id;
   m.hiT1=hiF.time; m.hiP1=hiF.price;
   m.hiT2=hiL.time; m.hiP2=hiL.price;
   m.loT1=loF.time; m.loP1=loF.price;
   m.loT2=loL.time; m.loP2=loL.price;
   m.haveNeck = false;
   m.labelT = eng.Get(s + 5).time;
   m.labelP = MathMax(hiF.price, hiL.price);
   m.anchorBar = eng.Get(s + 5).bar;
   return true;
}

//+------------------------------------------------------------------+
//| Bandera: impulso fuerte seguido de una consolidacion estrecha     |
//| (canal corto) en sentido contrario. Necesita el pivote anterior.  |
//+------------------------------------------------------------------+
bool DetectFlag(const CPivotEngine &eng, const int s, const ChartParams &cp, ChartMatch &m)
{
   if(s < 1) return false;
   if(s + 5 >= eng.Count()) return false;

   Pivot hiF, hiL, loF, loL; double height;
   if(!WindowLines(eng, s, 6, hiF, hiL, loF, loL, height)) return false;
   if(height <= 0) return false;

   Pivot prev = eng.Get(s - 1);
   Pivot first = eng.Get(s);
   double impulse = AbsD(first.price - prev.price);
   if(impulse < cp.impulseFrac * height) return false;

   // la consolidacion debe ser estrecha respecto al impulso
   if(height > impulse * 0.8) return false;

   bool bull = (first.price > prev.price);   // impulso alcista
   m.id = bull ? PAT_FLAG_BULL : PAT_FLAG_BEAR;
   m.hiT1=hiF.time; m.hiP1=hiF.price;
   m.hiT2=hiL.time; m.hiP2=hiL.price;
   m.loT1=loF.time; m.loP1=loF.price;
   m.loT2=loL.time; m.loP2=loL.price;
   m.haveNeck = false;
   m.labelT = eng.Get(s + 5).time;
   m.labelP = bull ? hiF.price : loF.price;
   m.anchorBar = eng.Get(s + 5).bar;
   return true;
}

//+------------------------------------------------------------------+
//| Anade una coincidencia aplicando deduplicado y tope por patron    |
//+------------------------------------------------------------------+
void PushMatch(ChartMatch &out[], int &counts[], int &lastStart[],
               const ChartMatch &m, const int maxPerPattern,
               const int startIdx, const int minGap)
{
   if(m.id < 0 || m.id >= PAT_COUNT) return;
   if(counts[m.id] >= maxPerPattern) return;
   if(lastStart[m.id] > -1000 && AbsD((double)(startIdx - lastStart[m.id])) < (double)minGap) return;

   int k = ArraySize(out);
   ArrayResize(out, k + 1);
   out[k] = m;
   counts[m.id]++;
   lastStart[m.id] = startIdx;
}

//+------------------------------------------------------------------+
//| Escanea TODAS las figuras en la lista de pivotes                  |
//| Recorre de lo mas reciente a lo mas antiguo y limita por patron   |
//+------------------------------------------------------------------+
void ScanChartPatterns(const CPivotEngine &eng, const ChartParams &cp,
                       ChartMatch &out[], const int maxPerPattern)
{
   ArrayResize(out, 0);
   int n = eng.Count();
   if(n < 4) return;

   int lastStart[PAT_COUNT];
   int counts[PAT_COUNT];
   ArrayInitialize(lastStart, -1000);
   ArrayInitialize(counts, 0);

   ChartMatch m;

   //--- Reversion de 3 pivotes: doble techo / doble suelo ----------
   for(int s = n - 3; s >= 0; s--)
      if(DetectDouble(eng, s, cp, m))
         PushMatch(out, counts, lastStart, m, maxPerPattern, s, 3);

   //--- Reversion de 5 pivotes: triple y HCH ----------------------
   for(int s = n - 5; s >= 0; s--)
      if(DetectReversal5(eng, s, cp, m))
         PushMatch(out, counts, lastStart, m, maxPerPattern, s, 3);

   //--- Figuras geometricas: triangulos, cunas, canales, rectangulo
   for(int s = n - 6; s >= 0; s--)
      if(DetectFigure(eng, s, cp, m))
         PushMatch(out, counts, lastStart, m, maxPerPattern, s, 3);

   //--- Banderas ---------------------------------------------------
   for(int s = n - 6; s >= 0; s--)
      if(DetectFlag(eng, s, cp, m))
         PushMatch(out, counts, lastStart, m, maxPerPattern, s, 3);
}

#endif // __CHARTPATTERNS_MQH__
