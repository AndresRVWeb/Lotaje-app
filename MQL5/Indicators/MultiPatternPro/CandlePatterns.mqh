//+------------------------------------------------------------------+
//|                                              CandlePatterns.mqh  |
//|  MultiPattern Pro - Deteccion de patrones de velas japonesas     |
//|  Todas las funciones reciben arrays NO serie (0 = mas antigua)   |
//|  e indexan la barra i = ultima vela del patron.                  |
//+------------------------------------------------------------------+
#ifndef __CANDLEPATTERNS_MQH__
#define __CANDLEPATTERNS_MQH__

//+------------------------------------------------------------------+
//| Umbrales configurables                                            |
//+------------------------------------------------------------------+
struct CandleParams
{
   double dojiBodyPct;    // cuerpo <= x% del rango  (doji)
   double hammerShadow;   // sombra >= x * cuerpo    (martillo/fugaz)
   double hammerTiny;     // sombra opuesta <= x * cuerpo
   double marubozuBody;   // cuerpo >= x% del rango  (marubozu)
   double pinWickPct;     // mecha >= x% del rango   (pin bar)
   double starSmall;      // cuerpo estrella <= x * cuerpo vela 1
};

void DefaultCandleParams(CandleParams &p)
{
   p.dojiBodyPct  = 0.10;
   p.hammerShadow = 2.0;
   p.hammerTiny   = 0.35;
   p.marubozuBody = 0.90;
   p.pinWickPct   = 0.60;
   p.starSmall    = 0.40;
}

//--- helpers -------------------------------------------------------
double CP_Body(const double o, const double c)  { return MathAbs(c - o); }
double CP_Range(const double h, const double l) { return MathMax(h - l, _Point); }
double CP_Upper(const double o,const double h,const double c){ return h - MathMax(o,c); }
double CP_Lower(const double o,const double l,const double c){ return MathMin(o,c) - l; }
bool   CP_Bull(const double o, const double c){ return c > o; }
bool   CP_Bear(const double o, const double c){ return c < o; }

//+------------------------------------------------------------------+
//| ENVOLVENTES                                                       |
//+------------------------------------------------------------------+
bool CP_BullEngulf(const double &o[],const double &c[],const int i)
{
   if(i < 1) return false;
   if(!CP_Bear(o[i-1],c[i-1]) || !CP_Bull(o[i],c[i])) return false;
   return (o[i] <= c[i-1] && c[i] >= o[i-1] && CP_Body(o[i],c[i]) > CP_Body(o[i-1],c[i-1]));
}
bool CP_BearEngulf(const double &o[],const double &c[],const int i)
{
   if(i < 1) return false;
   if(!CP_Bull(o[i-1],c[i-1]) || !CP_Bear(o[i],c[i])) return false;
   return (o[i] >= c[i-1] && c[i] <= o[i-1] && CP_Body(o[i],c[i]) > CP_Body(o[i-1],c[i-1]));
}

//+------------------------------------------------------------------+
//| MARTILLO / HOMBRE COLGADO  (misma forma, distinto contexto)       |
//+------------------------------------------------------------------+
bool CP_HammerShape(const double &o[],const double &h[],const double &l[],const double &c[],
                    const int i,const CandleParams &p)
{
   double body  = CP_Body(o[i],c[i]);
   double rng   = CP_Range(h[i],l[i]);
   double lower = CP_Lower(o[i],l[i],c[i]);
   double upper = CP_Upper(o[i],h[i],c[i]);
   if(body <= 0) return false;
   return (lower >= p.hammerShadow * body && upper <= p.hammerTiny * body && body <= 0.5 * rng);
}
bool CP_Hammer(const double &o[],const double &h[],const double &l[],const double &c[],
               const int i,const CandleParams &p)
{
   if(!CP_HammerShape(o,h,l,c,i,p)) return false;
   if(i < 4) return true;
   return (c[i-1] < c[i-4]);   // tras caida => martillo
}
bool CP_HangingMan(const double &o[],const double &h[],const double &l[],const double &c[],
                   const int i,const CandleParams &p)
{
   if(!CP_HammerShape(o,h,l,c,i,p)) return false;
   if(i < 4) return false;
   return (c[i-1] > c[i-4]);   // tras subida => hombre colgado
}

//+------------------------------------------------------------------+
//| ESTRELLA FUGAZ / MARTILLO INVERTIDO                               |
//+------------------------------------------------------------------+
bool CP_ShootingShape(const double &o[],const double &h[],const double &l[],const double &c[],
                      const int i,const CandleParams &p)
{
   double body  = CP_Body(o[i],c[i]);
   double rng   = CP_Range(h[i],l[i]);
   double lower = CP_Lower(o[i],l[i],c[i]);
   double upper = CP_Upper(o[i],h[i],c[i]);
   if(body <= 0) return false;
   return (upper >= p.hammerShadow * body && lower <= p.hammerTiny * body && body <= 0.5 * rng);
}
bool CP_ShootingStar(const double &o[],const double &h[],const double &l[],const double &c[],
                     const int i,const CandleParams &p)
{
   if(!CP_ShootingShape(o,h,l,c,i,p)) return false;
   if(i < 4) return true;
   return (c[i-1] > c[i-4]);   // tras subida => estrella fugaz
}
bool CP_InvHammer(const double &o[],const double &h[],const double &l[],const double &c[],
                  const int i,const CandleParams &p)
{
   if(!CP_ShootingShape(o,h,l,c,i,p)) return false;
   if(i < 4) return true;
   return (c[i-1] < c[i-4]);   // tras caida => martillo invertido
}

//+------------------------------------------------------------------+
//| DOJI (y sus variantes libelula / lapida)                          |
//+------------------------------------------------------------------+
bool CP_Doji(const double &o[],const double &h[],const double &l[],const double &c[],
             const int i,const CandleParams &p)
{
   double rng = CP_Range(h[i],l[i]);
   return (CP_Body(o[i],c[i]) <= p.dojiBodyPct * rng);
}
bool CP_Dragonfly(const double &o[],const double &h[],const double &l[],const double &c[],
                  const int i,const CandleParams &p)
{
   if(!CP_Doji(o,h,l,c,i,p)) return false;
   double rng   = CP_Range(h[i],l[i]);
   double body  = CP_Body(o[i],c[i]);
   double lower = CP_Lower(o[i],l[i],c[i]);
   double upper = CP_Upper(o[i],h[i],c[i]);
   return (lower >= 2.0 * MathMax(body,0.05*rng) && upper <= 0.25 * rng);
}
bool CP_Gravestone(const double &o[],const double &h[],const double &l[],const double &c[],
                   const int i,const CandleParams &p)
{
   if(!CP_Doji(o,h,l,c,i,p)) return false;
   double rng   = CP_Range(h[i],l[i]);
   double body  = CP_Body(o[i],c[i]);
   double lower = CP_Lower(o[i],l[i],c[i]);
   double upper = CP_Upper(o[i],h[i],c[i]);
   return (upper >= 2.0 * MathMax(body,0.05*rng) && lower <= 0.25 * rng);
}

//+------------------------------------------------------------------+
//| ESTRELLA DE LA MANANA / DEL ATARDECER  (3 velas)                  |
//+------------------------------------------------------------------+
bool CP_MorningStar(const double &o[],const double &h[],const double &l[],const double &c[],
                    const int i,const CandleParams &p)
{
   if(i < 2) return false;
   bool bigBear = CP_Bear(o[i-2],c[i-2]) && CP_Body(o[i-2],c[i-2]) > 0.5*CP_Range(h[i-2],l[i-2]);
   bool small   = CP_Body(o[i-1],c[i-1]) <= p.starSmall * CP_Body(o[i-2],c[i-2]);
   bool bull    = CP_Bull(o[i],c[i]);
   double mid   = (o[i-2] + c[i-2]) / 2.0;
   return (bigBear && small && bull && c[i] > mid);
}
bool CP_EveningStar(const double &o[],const double &h[],const double &l[],const double &c[],
                    const int i,const CandleParams &p)
{
   if(i < 2) return false;
   bool bigBull = CP_Bull(o[i-2],c[i-2]) && CP_Body(o[i-2],c[i-2]) > 0.5*CP_Range(h[i-2],l[i-2]);
   bool small   = CP_Body(o[i-1],c[i-1]) <= p.starSmall * CP_Body(o[i-2],c[i-2]);
   bool bear    = CP_Bear(o[i],c[i]);
   double mid   = (o[i-2] + c[i-2]) / 2.0;
   return (bigBull && small && bear && c[i] < mid);
}

//+------------------------------------------------------------------+
//| TRES SOLDADOS BLANCOS / TRES CUERVOS NEGROS                       |
//+------------------------------------------------------------------+
bool CP_ThreeWhiteSoldiers(const double &o[],const double &h[],const double &l[],const double &c[],
                           const int i,const CandleParams &p)
{
   if(i < 2) return false;
   for(int k=0;k<3;k++)
   {
      int j = i - k;
      if(!CP_Bull(o[j],c[j])) return false;
      if(CP_Body(o[j],c[j]) < 0.5 * CP_Range(h[j],l[j])) return false;
      if(CP_Upper(o[j],h[j],c[j]) > 0.3 * CP_Body(o[j],c[j])) return false;
   }
   return (c[i] > c[i-1] && c[i-1] > c[i-2] && o[i] > o[i-1] && o[i-1] > o[i-2]);
}
bool CP_ThreeBlackCrows(const double &o[],const double &h[],const double &l[],const double &c[],
                        const int i,const CandleParams &p)
{
   if(i < 2) return false;
   for(int k=0;k<3;k++)
   {
      int j = i - k;
      if(!CP_Bear(o[j],c[j])) return false;
      if(CP_Body(o[j],c[j]) < 0.5 * CP_Range(h[j],l[j])) return false;
      if(CP_Lower(o[j],l[j],c[j]) > 0.3 * CP_Body(o[j],c[j])) return false;
   }
   return (c[i] < c[i-1] && c[i-1] < c[i-2] && o[i] < o[i-1] && o[i-1] < o[i-2]);
}

//+------------------------------------------------------------------+
//| HARAMI                                                            |
//+------------------------------------------------------------------+
bool CP_BullHarami(const double &o[],const double &h[],const double &l[],const double &c[],const int i)
{
   if(i < 1) return false;
   bool   prevBear = CP_Bear(o[i-1],c[i-1]);
   bool   curBull  = CP_Bull(o[i],c[i]);
   double prevBody = CP_Body(o[i-1],c[i-1]);
   return (prevBear && curBull &&
           MathMin(o[i],c[i]) > MathMin(o[i-1],c[i-1]) &&
           MathMax(o[i],c[i]) < MathMax(o[i-1],c[i-1]) &&
           CP_Body(o[i],c[i]) < prevBody);
}
bool CP_BearHarami(const double &o[],const double &h[],const double &l[],const double &c[],const int i)
{
   if(i < 1) return false;
   bool   prevBull = CP_Bull(o[i-1],c[i-1]);
   bool   curBear  = CP_Bear(o[i],c[i]);
   double prevBody = CP_Body(o[i-1],c[i-1]);
   return (prevBull && curBear &&
           MathMin(o[i],c[i]) > MathMin(o[i-1],c[i-1]) &&
           MathMax(o[i],c[i]) < MathMax(o[i-1],c[i-1]) &&
           CP_Body(o[i],c[i]) < prevBody);
}

//+------------------------------------------------------------------+
//| MARUBOZU                                                          |
//+------------------------------------------------------------------+
bool CP_Marubozu(const double &o[],const double &h[],const double &l[],const double &c[],
                 const int i,const CandleParams &p)
{
   double rng  = CP_Range(h[i],l[i]);
   double body = CP_Body(o[i],c[i]);
   return (rng > 0 && body >= p.marubozuBody * rng);
}

//+------------------------------------------------------------------+
//| PIN BAR (vela de rechazo)                                         |
//+------------------------------------------------------------------+
bool CP_PinBull(const double &o[],const double &h[],const double &l[],const double &c[],
                const int i,const CandleParams &p)
{
   double rng   = CP_Range(h[i],l[i]);
   double lower = CP_Lower(o[i],l[i],c[i]);
   double body  = CP_Body(o[i],c[i]);
   return (lower >= p.pinWickPct * rng && body <= 0.35 * rng && CP_Upper(o[i],h[i],c[i]) <= 0.25 * rng);
}
bool CP_PinBear(const double &o[],const double &h[],const double &l[],const double &c[],
                const int i,const CandleParams &p)
{
   double rng   = CP_Range(h[i],l[i]);
   double upper = CP_Upper(o[i],h[i],c[i]);
   double body  = CP_Body(o[i],c[i]);
   return (upper >= p.pinWickPct * rng && body <= 0.35 * rng && CP_Lower(o[i],l[i],c[i]) <= 0.25 * rng);
}

#endif // __CANDLEPATTERNS_MQH__
