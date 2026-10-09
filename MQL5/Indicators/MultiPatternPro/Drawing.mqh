//+------------------------------------------------------------------+
//|                                                     Drawing.mqh  |
//|  MultiPattern Pro - Utilidades de dibujo (objetos graficos)      |
//+------------------------------------------------------------------+
#ifndef __DRAWING_MQH__
#define __DRAWING_MQH__

#include "PatternTypes.mqh"


//+------------------------------------------------------------------+
//| Crea/actualiza una linea de tendencia por tiempo/precio           |
//+------------------------------------------------------------------+
void DrawTrendLine(const string name,
                   const datetime t1, const double p1,
                   const datetime t2, const double p2,
                   const color clr, const int style, const int width,
                   const bool ray_right=false)
{
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_TREND, 0, t1, p1, t2, p2);
   else
   {
      ObjectMove(0, name, 0, t1, p1);
      ObjectMove(0, name, 1, t2, p2);
   }
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, ray_right);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
//| Crea/actualiza una linea horizontal                               |
//+------------------------------------------------------------------+
void DrawHLine(const string name, const datetime t1, const double p,
               const datetime t2, const color clr, const int style, const int width)
{
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_TREND, 0, t1, p, t2, p);
   else
   {
      ObjectMove(0, name, 0, t1, p);
      ObjectMove(0, name, 1, t2, p);
   }
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
//| Crea/actualiza una etiqueta de texto anclada a tiempo/precio      |
//+------------------------------------------------------------------+
void DrawText(const string name, const datetime t, const double p,
              const string text, const color clr, const int anchor=ANCHOR_LOWER,
              const int fontsize=8, const string font="Arial")
{
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_TEXT, 0, t, p);
   else
      ObjectMove(0, name, 0, t, p);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetString(0, name, OBJPROP_FONT, font);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, fontsize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
//| Crea/actualiza una flecha (marca de senal)                        |
//+------------------------------------------------------------------+
void DrawArrow(const string name, const datetime t, const double p,
               const int code, const color clr)
{
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_ARROW, 0, t, p);
   else
      ObjectMove(0, name, 0, t, p);
   ObjectSetInteger(0, name, OBJPROP_ARROWCODE, code);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
//| Crea/actualiza un rectangulo por tiempo/precio                    |
//+------------------------------------------------------------------+
void DrawRectangle(const string name,
                   const datetime t1, const double p1,
                   const datetime t2, const double p2,
                   const color clr, const bool fill, const int style=STYLE_SOLID)
{
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, p1, t2, p2);
   else
   {
      ObjectMove(0, name, 0, t1, p1);
      ObjectMove(0, name, 1, t2, p2);
   }
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_FILL, fill);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
//| Borra todos los objetos cuyo nombre empiece por 'prefix'          |
//+------------------------------------------------------------------+
void DeleteObjectsByPrefix(const string prefix)
{
   int total = ObjectsTotal(0, -1, -1);
   for(int i = total - 1; i >= 0; i--)
   {
      string nm = ObjectName(0, i, -1, -1);
      if(StringFind(nm, prefix) == 0)
         ObjectDelete(0, nm);
   }
}

//+------------------------------------------------------------------+
//| Color por sesgo del patron                                        |
//+------------------------------------------------------------------+
color BiasColor(const ENUM_PATTERN_BIAS bias)
{
   if(bias == BIAS_BULL) return clrLime;
   if(bias == BIAS_BEAR) return clrRed;
   return clrGold;
}

#endif // __DRAWING_MQH__
