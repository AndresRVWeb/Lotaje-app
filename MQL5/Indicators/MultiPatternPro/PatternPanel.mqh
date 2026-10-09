//+------------------------------------------------------------------+
//|                                                PatternPanel.mqh  |
//|  MultiPattern Pro - Panel de botones en el grafico                |
//|  Panel ligero construido con objetos nativos (sin librerias).     |
//+------------------------------------------------------------------+
#ifndef __PATTERNPANEL_MQH__
#define __PATTERNPANEL_MQH__

#include "PatternTypes.mqh"

//--- colores del panel --------------------------------------------
#define MPP_BG          C'30,34,42'
#define MPP_BG2         C'44,50,60'
#define MPP_TXT         clrWhiteSmoke
#define MPP_BTN_OFF     C'70,78,90'
#define MPP_BTN_ON      C'38,120,70'
#define MPP_BTN_TXT_OFF C'210,214,220'
#define MPP_BTN_TXT_ON  clrWhite
#define MPP_ACCENT      C'70,130,200'

//+------------------------------------------------------------------+
//| Crea/actualiza un boton                                           |
//+------------------------------------------------------------------+
void MPP_MakeButton(const long chart, const string name,
                    const int x, const int y, const int w, const int h,
                    const string text, const color bg, const color fg,
                    const int fontsize)
{
   if(ObjectFind(chart, name) < 0)
      ObjectCreate(chart, name, OBJ_BUTTON, 0, 0, 0);
   ObjectSetInteger(chart, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(chart, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(chart, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(chart, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(chart, name, OBJPROP_YSIZE, h);
   ObjectSetString (chart, name, OBJPROP_TEXT, text);
   ObjectSetInteger(chart, name, OBJPROP_FONTSIZE, fontsize);
   ObjectSetInteger(chart, name, OBJPROP_COLOR, fg);
   ObjectSetInteger(chart, name, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(chart, name, OBJPROP_BORDER_COLOR, C'20,24,30');
   ObjectSetInteger(chart, name, OBJPROP_STATE, false);
   ObjectSetInteger(chart, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(chart, name, OBJPROP_HIDDEN, true);
   ObjectSetInteger(chart, name, OBJPROP_ZORDER, 20);
}

//+------------------------------------------------------------------+
//| Crea/actualiza una etiqueta                                       |
//+------------------------------------------------------------------+
void MPP_MakeLabel(const long chart, const string name,
                   const int x, const int y, const string text,
                   const color clr, const int fontsize)
{
   if(ObjectFind(chart, name) < 0)
      ObjectCreate(chart, name, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(chart, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(chart, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(chart, name, OBJPROP_YDISTANCE, y);
   ObjectSetString (chart, name, OBJPROP_TEXT, text);
   ObjectSetInteger(chart, name, OBJPROP_FONTSIZE, fontsize);
   ObjectSetInteger(chart, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(chart, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(chart, name, OBJPROP_HIDDEN, true);
   ObjectSetInteger(chart, name, OBJPROP_ZORDER, 20);
}

//+------------------------------------------------------------------+
//| Panel de botones                                                  |
//+------------------------------------------------------------------+
class CPatternPanel
{
private:
   long   m_chart;
   string m_prefix;
   string m_btn[];        // nombre del boton por ENUM_PATTERN_ID
   string m_body[];       // objetos que se ocultan al plegar
   int    m_bodyY[];      // su Y original
   int    m_x, m_y, m_w, m_h;
   bool   m_collapsed;

public:
   bool Create(const long chart, const int x, const int y,
               const PatternInfo &reg[], const string prefix);
   void Destroy();
   void Refresh(const bool enabled[], const PatternInfo &reg[]);
   int  Classify(const string name, ENUM_PATTERN_ID &id);
   bool ToggleCollapsed(const long chart);
   string BtnName(const int id) const { return m_btn[id]; }
};

//+------------------------------------------------------------------+
//| Crea el panel completo                                            |
//+------------------------------------------------------------------+
bool CPatternPanel::Create(const long chart, const int x, const int y,
                           const PatternInfo &reg[], const string prefix)
{
   m_chart     = chart;
   m_prefix    = prefix;
   m_x = x; m_y = y;
   m_collapsed = false;

   int n = ArraySize(reg);
   if(n <= 0) return false;
   ArrayResize(m_btn, n);
   ArrayResize(m_body, 0);
   ArrayResize(m_bodyY, 0);

   int nC = 0, nH = 0;
   for(int i = 0; i < n; i++)
   {
      if(reg[i].cat == CAT_CANDLE) nC++; else nH++;
   }
   int rowsC = (nC + 1) / 2;
   int rowsH = (nH + 1) / 2;

   int margin=8, colW=100, gap=4, rowH=20, hdrH=18, titleH=26, sepH=6, footH=28;
   int panelW = margin*2 + colW*2 + gap;

   int cy     = y + margin;
   int titleY = cy;  cy += titleH;
   int hdrCY  = cy;  cy += hdrH;
   int btnCY  = cy;  cy += rowsC * rowH;
   int sepY   = cy;  cy += sepH;
   int hdrHY  = cy;  cy += hdrH;
   int btnHY  = cy;  cy += rowsH * rowH;
   int sep2Y  = cy;  cy += sepH;
   int footY  = cy;  cy += footH;
   int panelH = (cy + margin) - y;

   m_w = panelW;
   m_h = panelH;

   //--- fondo -----------------------------------------------------
   string bg = m_prefix + "bg";
   if(ObjectFind(chart, bg) < 0)
      ObjectCreate(chart, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(chart, bg, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(chart, bg, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(chart, bg, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(chart, bg, OBJPROP_XSIZE, panelW);
   ObjectSetInteger(chart, bg, OBJPROP_YSIZE, panelH);
   ObjectSetInteger(chart, bg, OBJPROP_BGCOLOR, MPP_BG);
   ObjectSetInteger(chart, bg, OBJPROP_BORDER_COLOR, MPP_ACCENT);
   ObjectSetInteger(chart, bg, OBJPROP_COLOR, MPP_ACCENT);
   ObjectSetInteger(chart, bg, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(chart, bg, OBJPROP_HIDDEN, true);
   ObjectSetInteger(chart, bg, OBJPROP_ZORDER, 5);

   //--- titulo + plegar ------------------------------------------
   MPP_MakeLabel(chart, m_prefix+"title", x+margin, titleY+6,
                 "MULTI PATTERN PRO", MPP_TXT, 11);
   MPP_MakeButton(chart, m_prefix+"tgl", x+panelW-margin-24, titleY+4,
                  24, 18, "-", MPP_BG2, MPP_TXT, 10);

   //--- cabeceras -------------------------------------------------
   MPP_MakeLabel(chart, m_prefix+"hC", x+margin, hdrCY+2,
                 "VELAS JAPONESAS", MPP_ACCENT, 9);
   MPP_MakeLabel(chart, m_prefix+"hH", x+margin, hdrHY+2,
                 "FIGURAS CHARTISTAS", MPP_ACCENT, 9);

   int m1 = ArraySize(m_body);
   ArrayResize(m_body, m1+2); ArrayResize(m_bodyY, m1+2);
   m_body[m1]=m_prefix+"hC"; m_bodyY[m1]=hdrCY+2;
   m_body[m1+1]=m_prefix+"hH"; m_bodyY[m1+1]=hdrHY+2;

   //--- botones de patron ----------------------------------------
   int kC = 0, kH = 0;
   for(int i = 0; i < n; i++)
   {
      int col, by;
      if(reg[i].cat == CAT_CANDLE){ col = kC % 2; by = btnCY + (kC/2)*rowH; kC++; }
      else                        { col = kH % 2; by = btnHY + (kH/2)*rowH; kH++; }
      int bx = x + margin + col*(colW + gap);
      string nm = m_prefix + "btn" + IntegerToString(i);
      m_btn[i] = nm;
      MPP_MakeButton(chart, nm, bx, by, colW, rowH-3,
                     reg[i].abbr, MPP_BTN_OFF, MPP_BTN_TXT_OFF, 9);
      int mb = ArraySize(m_body);
      ArrayResize(m_body, mb+1); ArrayResize(m_bodyY, mb+1);
      m_body[mb]=nm; m_bodyY[mb]=by;
   }

   //--- pie: todos / ninguno -------------------------------------
   MPP_MakeButton(chart, m_prefix+"all", x+margin, footY, colW, footH-6,
                  "MOSTRAR TODOS", MPP_ACCENT, MPP_TXT, 9);
   MPP_MakeButton(chart, m_prefix+"none", x+margin+colW+gap, footY, colW, footH-6,
                  "OCULTAR TODOS", MPP_BG2, MPP_TXT, 9);
   int mf = ArraySize(m_body);
   ArrayResize(m_body, mf+2); ArrayResize(m_bodyY, mf+2);
   m_body[mf]=m_prefix+"all";  m_bodyY[mf]=footY;
   m_body[mf+1]=m_prefix+"none"; m_bodyY[mf+1]=footY;

   return true;
}

//+------------------------------------------------------------------+
//| Clasifica el objeto pulsado                                       |
//|   -1 = no es del panel | 0 = patron | 1 = todos | 2 = ninguno     |
//|   3 = plegar/expandir                                             |
//+------------------------------------------------------------------+
int CPatternPanel::Classify(const string name, ENUM_PATTERN_ID &id)
{
   if(name == m_prefix+"all")  return 1;
   if(name == m_prefix+"none") return 2;
   if(name == m_prefix+"tgl")  return 3;
   for(int i = 0; i < ArraySize(m_btn); i++)
      if(m_btn[i] == name){ id = (ENUM_PATTERN_ID)i; return 0; }
   return -1;
}

//+------------------------------------------------------------------+
//| Actualiza el estado visual de los botones                         |
//+------------------------------------------------------------------+
void CPatternPanel::Refresh(const bool enabled[], const PatternInfo &reg[])
{
   for(int i = 0; i < ArraySize(m_btn); i++)
   {
      color bg = enabled[i] ? MPP_BTN_ON     : MPP_BTN_OFF;
      color fg = enabled[i] ? MPP_BTN_TXT_ON : MPP_BTN_TXT_OFF;
      ObjectSetInteger(m_chart, m_btn[i], OBJPROP_BGCOLOR, bg);
      ObjectSetInteger(m_chart, m_btn[i], OBJPROP_COLOR, fg);
      ObjectSetInteger(m_chart, m_btn[i], OBJPROP_STATE, false);
   }
}

//+------------------------------------------------------------------+
//| Pliega / expande el panel                                         |
//+------------------------------------------------------------------+
bool CPatternPanel::ToggleCollapsed(const long chart)
{
   m_collapsed = !m_collapsed;
   for(int i = 0; i < ArraySize(m_body); i++)
   {
      int yy = m_collapsed ? -1000 : m_bodyY[i];
      ObjectSetInteger(chart, m_body[i], OBJPROP_YDISTANCE, yy);
   }
   ObjectSetString (chart, m_prefix+"tgl", OBJPROP_TEXT, m_collapsed ? "+" : "-");
   ObjectSetInteger(chart, m_prefix+"bg", OBJPROP_YSIZE, m_collapsed ? 30 : m_h);
   return m_collapsed;
}

//+------------------------------------------------------------------+
//| Borra el panel                                                    |
//+------------------------------------------------------------------+
void CPatternPanel::Destroy()
{
   int total = ObjectsTotal(m_chart, -1, -1);
   for(int i = total - 1; i >= 0; i--)
   {
      string nm = ObjectName(m_chart, i, -1, -1);
      if(StringFind(nm, m_prefix) == 0)
         ObjectDelete(m_chart, nm);
   }
}

#endif // __PATTERNPANEL_MQH__
