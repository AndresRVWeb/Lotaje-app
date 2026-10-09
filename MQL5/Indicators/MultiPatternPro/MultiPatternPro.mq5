//+------------------------------------------------------------------+
//|                                               MultiPatternPro.mq5|
//|         Indicador multiple de patrones con panel de botones      |
//|         Velas japonesas + figuras chartistas (MQL5 / MT5)        |
//+------------------------------------------------------------------+
#property copyright "MultiPattern Pro"
#property version   "1.00"
#property description "Indicador multiple de patrones: panel de botones para"
#property description "elegir que patron ver y dibujo de los encontrados en la"
#property description "temporalidad actual (velas japonesas y figuras chartistas)."
#property indicator_chart_window
#property indicator_plots 0

#include "PatternTypes.mqh"
#include "Drawing.mqh"
#include "PivotEngine.mqh"
#include "CandlePatterns.mqh"
#include "ChartPatterns.mqh"
#include "PatternPanel.mqh"

//+------------------------------------------------------------------+
//| Entradas                                                          |
//+------------------------------------------------------------------+
input group "===== Panel ====="
input bool   InpShowPanel     = true;    // Mostrar panel de botones
input int    InpPanelX        = 12;      // Posicion X del panel
input int    InpPanelY        = 24;      // Posicion Y del panel
input bool   InpStartAllOn    = false;   // Arrancar con todos los patrones activos

input group "===== Deteccion ====="
input int    InpMaxBars       = 1200;    // Barras a analizar
input int    InpMaxPerPattern = 3;       // Maximo de figuras por patron
input int    InpZigZagDepth   = 6;       // Profundidad de pivotes (fractal)
input int    InpMinBarsPivot  = 3;       // Separacion minima entre pivotes

input group "===== Estilo ====="
input int    InpFontSize      = 8;       // Tamano de fuente de etiquetas
input bool   InpShowLabels    = true;    // Mostrar nombre del patron

//+------------------------------------------------------------------+
//| Prefijos de objetos                                               |
//+------------------------------------------------------------------+
#define PFX_PANEL "MPPpanel_"
#define PFX_PAT   "MPPpat_"

//+------------------------------------------------------------------+
//| Estado global                                                     |
//+------------------------------------------------------------------+
PatternInfo   g_reg[];
bool          g_enabled[PAT_COUNT];
CandleParams  g_cp;
ChartParams   g_hp;
CPivotEngine  g_piv;
CPatternPanel g_panel;

datetime      g_lastBarTime = 0;
bool          g_dirty       = true;

//+------------------------------------------------------------------+
//| Devuelve cuantas barras ocupa un patron de velas                  |
//+------------------------------------------------------------------+
int SpanCandle(const ENUM_PATTERN_ID id)
{
   switch(id)
   {
      case PAT_BULL_ENGULF:
      case PAT_BEAR_ENGULF:
      case PAT_BULL_HARAMI:
      case PAT_BEAR_HARAMI:            return 2;
      case PAT_MORNING_STAR:
      case PAT_EVENING_STAR:
      case PAT_THREE_WHITE_SOLDIERS:
      case PAT_THREE_BLACK_CROWS:      return 3;
      default:                         return 1;
   }
}

//+------------------------------------------------------------------+
//| Evaluador unico de patrones de velas                              |
//+------------------------------------------------------------------+
bool TestCandle(const ENUM_PATTERN_ID id,
                const double &o[], const double &h[],
                const double &l[], const double &c[], const int i)
{
   switch(id)
   {
      case PAT_BULL_ENGULF:         return CP_BullEngulf(o,c,i);
      case PAT_BEAR_ENGULF:         return CP_BearEngulf(o,c,i);
      case PAT_HAMMER:              return CP_Hammer(o,h,l,c,i,g_cp);
      case PAT_HANGING_MAN:         return CP_HangingMan(o,h,l,c,i,g_cp);
      case PAT_SHOOTING_STAR:       return CP_ShootingStar(o,h,l,c,i,g_cp);
      case PAT_INV_HAMMER:          return CP_InvHammer(o,h,l,c,i,g_cp);
      case PAT_DOJI:                return CP_Doji(o,h,l,c,i,g_cp);
      case PAT_DRAGONFLY:           return CP_Dragonfly(o,h,l,c,i,g_cp);
      case PAT_GRAVESTONE:          return CP_Gravestone(o,h,l,c,i,g_cp);
      case PAT_MORNING_STAR:        return CP_MorningStar(o,h,l,c,i,g_cp);
      case PAT_EVENING_STAR:        return CP_EveningStar(o,h,l,c,i,g_cp);
      case PAT_THREE_WHITE_SOLDIERS:return CP_ThreeWhiteSoldiers(o,h,l,c,i,g_cp);
      case PAT_THREE_BLACK_CROWS:   return CP_ThreeBlackCrows(o,h,l,c,i,g_cp);
      case PAT_BULL_HARAMI:         return CP_BullHarami(o,h,l,c,i);
      case PAT_BEAR_HARAMI:         return CP_BearHarami(o,h,l,c,i);
      case PAT_MARUBOZU:            return CP_Marubozu(o,h,l,c,i,g_cp);
      case PAT_PINBAR_BULL:         return CP_PinBull(o,h,l,c,i,g_cp);
      case PAT_PINBAR_BEAR:         return CP_PinBear(o,h,l,c,i,g_cp);
   }
   return false;
}
//+------------------------------------------------------------------+
//| Dibuja un patron de velas (rectangulo + etiqueta)                 |
//+------------------------------------------------------------------+
void DrawCandlePattern(const ENUM_PATTERN_ID id, const int i, const int span,
                       const datetime &time[], const double &h[], const double &l[])
{
   int s = i - span + 1;
   if(s < 0) return;

   double top = h[s], bot = l[s];
   for(int k = s; k <= i; k++)
   {
      if(h[k] > top) top = h[k];
      if(l[k] < bot) bot = l[k];
   }
   double pad = (top - bot) * 0.15 + 2 * _Point;
   color  clr = BiasColor(g_reg[id].bias);

   string   base = PFX_PAT + "c" + IntegerToString((int)id) + "_" + IntegerToString(i);
   datetime t1   = time[s];
   datetime t2   = time[i] + PeriodSeconds() / 2;

   DrawRectangle(base, t1, top + pad, t2, bot - pad, clr, false);
   if(InpShowLabels)
      DrawText(base + "t", time[i], top + pad, g_reg[id].name, clr,
               ANCHOR_LEFT_LOWER, InpFontSize);
}

//+------------------------------------------------------------------+
//| Dibuja una figura chartista (lineas + etiqueta)                   |
//+------------------------------------------------------------------+
void DrawChartPattern(const ChartMatch &m)
{
   color  clr  = BiasColor(g_reg[m.id].bias);
   string base = PFX_PAT + "h" + IntegerToString((int)m.id) + "_" + IntegerToString(m.anchorBar);

   DrawTrendLine(base + "u", m.hiT1, m.hiP1, m.hiT2, m.hiP2, clr, STYLE_SOLID, 1);
   DrawTrendLine(base + "l", m.loT1, m.loP1, m.loT2, m.loP2, clr, STYLE_SOLID, 1);
   if(m.haveNeck)
      DrawTrendLine(base + "n", m.neckT1, m.neckP, m.neckT2, m.neckP, clr, STYLE_DOT, 1);
   if(InpShowLabels)
      DrawText(base + "t", m.labelT, m.labelP, g_reg[m.id].name, clr,
               ANCHOR_LEFT_LOWER, InpFontSize);
}

//+------------------------------------------------------------------+
//| Recalcula y redibuja todos los patrones activos                   |
//+------------------------------------------------------------------+
void Rebuild()
{
   DeleteObjectsByPrefix(PFX_PAT);

   MqlRates r[];
   int n = CopyRates(_Symbol, PERIOD_CURRENT, 0, InpMaxBars, r);
   if(n < 12) return;

   double   o[];
   double   h[];
   double   l[];
   double   c[];
   datetime t[];
   ArrayResize(o, n); ArrayResize(h, n);
   ArrayResize(l, n); ArrayResize(c, n); ArrayResize(t, n);
   for(int i = 0; i < n; i++)
   {
      o[i] = r[i].open;  h[i] = r[i].high;
      l[i] = r[i].low;   c[i] = r[i].close;
      t[i] = r[i].time;
   }

   int last = n - 2;                 // solo barras cerradas
   if(last < 4) return;

   int cnt[PAT_COUNT];
   ArrayInitialize(cnt, 0);

   //--- 1) Patrones de velas japonesas ---------------------------
   for(int i = last; i >= 4; i--)
   {
      for(int p = 0; p < PAT_COUNT; p++)
      {
         if(g_reg[p].cat != CAT_CANDLE) continue;
         if(!g_enabled[p])              continue;
         if(cnt[p] >= InpMaxPerPattern) continue;
         if(TestCandle(g_reg[p].id, o, h, l, c, i))
         {
            DrawCandlePattern(g_reg[p].id, i, SpanCandle(g_reg[p].id), t, h, l);
            cnt[p]++;
         }
      }
   }

   //--- 2) Figuras chartistas ------------------------------------
   g_piv.SetDepth(InpZigZagDepth);
   g_piv.SetMinBars(InpMinBarsPivot);
   g_piv.Detect(h, l, t, n, 0);

   ChartMatch matches[];
   ScanChartPatterns(g_piv, g_hp, matches, InpMaxPerPattern);
   for(int k = 0; k < ArraySize(matches); k++)
   {
      int id = (int)matches[k].id;
      if(id < 0 || id >= PAT_COUNT) continue;
      if(!g_enabled[id]) continue;
      DrawChartPattern(matches[k]);
   }
}

//+------------------------------------------------------------------+
//| OnInit                                                            |
//+------------------------------------------------------------------+
int OnInit()
{
   BuildPatternRegistry(g_reg);
   DefaultCandleParams(g_cp);
   DefaultChartParams(g_hp);

   for(int i = 0; i < PAT_COUNT; i++)
      g_enabled[i] = InpStartAllOn;

   if(InpShowPanel)
   {
      if(!g_panel.Create(ChartID(), InpPanelX, InpPanelY, g_reg, PFX_PANEL))
         Print("MultiPatternPro: no se pudo crear el panel");
      else
         g_panel.Refresh(g_enabled, g_reg);
   }

   g_lastBarTime = 0;
   g_dirty       = true;
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| OnDeinit                                                          |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   g_panel.Destroy();
   DeleteObjectsByPrefix(PFX_PAT);
   ChartRedraw();
}

//+------------------------------------------------------------------+
//| OnCalculate                                                       |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   if(rates_total < 12) return(rates_total);

   datetime cur = time[rates_total - 1];
   if(cur != g_lastBarTime)
   {
      g_lastBarTime = cur;
      g_dirty       = true;         // nueva barra -> recalcular
   }
   if(g_dirty)
   {
      Rebuild();
      g_dirty = false;
   }
   return(rates_total);
}

//+------------------------------------------------------------------+
//| OnChartEvent - pulsaciones del panel                              |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam,
                  const double &dparam, const string &sparam)
{
   if(id != CHARTEVENT_OBJECT_CLICK) return;
   if(!InpShowPanel) return;

   ENUM_PATTERN_ID pid = (ENUM_PATTERN_ID)0;
   int cls = g_panel.Classify(sparam, pid);
   if(cls < 0) return;

   if(cls == 0)                          // boton de patron
   {
      g_enabled[pid] = !g_enabled[pid];
   }
   else if(cls == 1)                     // MOSTRAR TODOS
   {
      for(int i = 0; i < PAT_COUNT; i++) g_enabled[i] = true;
   }
   else if(cls == 2)                     // OCULTAR TODOS
   {
      for(int i = 0; i < PAT_COUNT; i++) g_enabled[i] = false;
   }
   else if(cls == 3)                     // plegar / expandir
   {
      g_panel.ToggleCollapsed(ChartID());
      ObjectSetInteger(ChartID(), sparam, OBJPROP_STATE, false);
      ChartRedraw();
      return;
   }

   ObjectSetInteger(ChartID(), sparam, OBJPROP_STATE, false);
   g_panel.Refresh(g_enabled, g_reg);
   Rebuild();
   ChartRedraw();
}
//+------------------------------------------------------------------+

