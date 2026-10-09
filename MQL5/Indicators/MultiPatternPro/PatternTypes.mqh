//+------------------------------------------------------------------+
//|                                                 PatternTypes.mqh |
//|  MultiPattern Pro - Tipos, enums y registro de patrones          |
//|  Indicador multiple de patrones (velas + chartistas) para MT5    |
//+------------------------------------------------------------------+
#ifndef __PATTERNTYPES_MQH__
#define __PATTERNTYPES_MQH__

//+------------------------------------------------------------------+
//| Categoria del patron                                              |
//+------------------------------------------------------------------+
enum ENUM_PATTERN_CAT
{
   CAT_CANDLE = 0,   // Patron de velas japonesas
   CAT_CHART  = 1    // Patron chartista (figura)
};

//+------------------------------------------------------------------+
//| Identificadores unicos de cada patron                             |
//+------------------------------------------------------------------+
enum ENUM_PATTERN_ID
{
   //--- Velas japonesas -------------------------------------------
   PAT_BULL_ENGULF = 0,      // Envolvente alcista
   PAT_BEAR_ENGULF,          // Envolvente bajista
   PAT_HAMMER,               // Martillo
   PAT_HANGING_MAN,          // Hombre colgado
   PAT_SHOOTING_STAR,        // Estrella fugaz
   PAT_INV_HAMMER,           // Martillo invertido
   PAT_DOJI,                 // Doji
   PAT_DRAGONFLY,            // Doji libelula
   PAT_GRAVESTONE,           // Doji lapida
   PAT_MORNING_STAR,         // Estrella de la manana
   PAT_EVENING_STAR,         // Estrella del atardecer
   PAT_THREE_WHITE_SOLDIERS, // Tres soldados blancos
   PAT_THREE_BLACK_CROWS,    // Tres cuervos negros
   PAT_BULL_HARAMI,          // Harami alcista
   PAT_BEAR_HARAMI,          // Harami bajista
   PAT_MARUBOZU,             // Marubozu
   PAT_PINBAR_BULL,          // Pin bar alcista
   PAT_PINBAR_BEAR,          // Pin bar bajista
   //--- Patrones chartistas ---------------------------------------
   PAT_DOUBLE_TOP,           // Doble techo
   PAT_DOUBLE_BOTTOM,        // Doble suelo
   PAT_TRIPLE_TOP,           // Triple techo
   PAT_TRIPLE_BOTTOM,        // Triple suelo
   PAT_HSH,                  // Hombro-Cabeza-Hombro
   PAT_HSH_INV,              // Hombro-Cabeza-Hombro invertido
   PAT_TRIANGLE_ASC,         // Triangulo ascendente
   PAT_TRIANGLE_DESC,        // Triangulo descendente
   PAT_TRIANGLE_SYM,         // Triangulo simetrico
   PAT_WEDGE_RISING,         // Cuna ascendente
   PAT_WEDGE_FALLING,        // Cuna descendente
   PAT_RECTANGLE,            // Rectangulo (rango)
   PAT_CHANNEL_UP,           // Canal ascendente
   PAT_CHANNEL_DOWN,         // Canal descendente
   PAT_FLAG_BULL,            // Bandera alcista
   PAT_FLAG_BEAR,            // Bandera bajista
   PAT_COUNT                 // (centinela - numero total)
};

//+------------------------------------------------------------------+
//| Direccion / sesgo del patron (info para el usuario)               |
//+------------------------------------------------------------------+
enum ENUM_PATTERN_BIAS
{
   BIAS_NEUTRAL = 0,   // Neutro
   BIAS_BULL,          // Alcista
   BIAS_BEAR           // Bajista
};

//+------------------------------------------------------------------+
//| Ficha descriptiva de un patron                                    |
//+------------------------------------------------------------------+
struct PatternInfo
{
   ENUM_PATTERN_ID id;      // Identificador
   string          name;    // Nombre largo (etiqueta en el grafico)
   string          abbr;    // Etiqueta corta (boton del panel)
   ENUM_PATTERN_CAT cat;    // Categoria
   ENUM_PATTERN_BIAS bias;  // Sesgo
};

//+------------------------------------------------------------------+
//| Construye el registro de patrones.                                |
//| El orden DEBE coincidir con el enum ENUM_PATTERN_ID.              |
//+------------------------------------------------------------------+
void BuildPatternRegistry(PatternInfo &reg[])
{
   ArrayResize(reg, PAT_COUNT);

   int i = 0;
   //--- Velas japonesas -------------------------------------------
   reg[i].id=PAT_BULL_ENGULF;   reg[i].name="Envolvente alcista";      reg[i].abbr="Env. Alcista";  reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_BEAR_ENGULF;   reg[i].name="Envolvente bajista";     reg[i].abbr="Env. Bajista";  reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BEAR; i++;
   reg[i].id=PAT_HAMMER;        reg[i].name="Martillo";               reg[i].abbr="Martillo";      reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_HANGING_MAN;   reg[i].name="Hombre colgado";         reg[i].abbr="H. Colgado";    reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BEAR; i++;
   reg[i].id=PAT_SHOOTING_STAR; reg[i].name="Estrella fugaz";         reg[i].abbr="Est. Fugaz";    reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BEAR; i++;
   reg[i].id=PAT_INV_HAMMER;    reg[i].name="Martillo invertido";     reg[i].abbr="M. Invertido";  reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_DOJI;          reg[i].name="Doji";                   reg[i].abbr="Doji";          reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_NEUTRAL; i++;
   reg[i].id=PAT_DRAGONFLY;     reg[i].name="Doji libelula";          reg[i].abbr="D. Libelula";   reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_GRAVESTONE;    reg[i].name="Doji lapida";            reg[i].abbr="D. Lapida";     reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BEAR; i++;
   reg[i].id=PAT_MORNING_STAR;  reg[i].name="Estrella de la manana";  reg[i].abbr="E. Manana";     reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_EVENING_STAR;  reg[i].name="Estrella del atardecer"; reg[i].abbr="E. Tarde";      reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BEAR; i++;
   reg[i].id=PAT_THREE_WHITE_SOLDIERS; reg[i].name="Tres soldados blancos"; reg[i].abbr="3 Soldados"; reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_THREE_BLACK_CROWS;    reg[i].name="Tres cuervos negros";   reg[i].abbr="3 Cuervos";  reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BEAR; i++;
   reg[i].id=PAT_BULL_HARAMI;   reg[i].name="Harami alcista";         reg[i].abbr="Harami Alc.";   reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_BEAR_HARAMI;   reg[i].name="Harami bajista";         reg[i].abbr="Harami Baj.";   reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BEAR; i++;
   reg[i].id=PAT_MARUBOZU;      reg[i].name="Marubozu";               reg[i].abbr="Marubozu";      reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_NEUTRAL; i++;
   reg[i].id=PAT_PINBAR_BULL;   reg[i].name="Pin bar alcista";        reg[i].abbr="Pin Alcista";   reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_PINBAR_BEAR;   reg[i].name="Pin bar bajista";        reg[i].abbr="Pin Bajista";   reg[i].cat=CAT_CANDLE; reg[i].bias=BIAS_BEAR; i++;
   //--- Chartistas -------------------------------------------------
   reg[i].id=PAT_DOUBLE_TOP;    reg[i].name="Doble techo";            reg[i].abbr="Doble Techo";   reg[i].cat=CAT_CHART; reg[i].bias=BIAS_BEAR; i++;
   reg[i].id=PAT_DOUBLE_BOTTOM; reg[i].name="Doble suelo";            reg[i].abbr="Doble Suelo";   reg[i].cat=CAT_CHART; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_TRIPLE_TOP;    reg[i].name="Triple techo";           reg[i].abbr="Triple Techo";  reg[i].cat=CAT_CHART; reg[i].bias=BIAS_BEAR; i++;
   reg[i].id=PAT_TRIPLE_BOTTOM; reg[i].name="Triple suelo";           reg[i].abbr="Triple Suelo";  reg[i].cat=CAT_CHART; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_HSH;           reg[i].name="Hombro-Cabeza-Hombro";   reg[i].abbr="HCH";           reg[i].cat=CAT_CHART; reg[i].bias=BIAS_BEAR; i++;
   reg[i].id=PAT_HSH_INV;       reg[i].name="HCH invertido";          reg[i].abbr="HCH Inv.";      reg[i].cat=CAT_CHART; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_TRIANGLE_ASC;  reg[i].name="Triangulo ascendente";   reg[i].abbr="Tri. Asc.";     reg[i].cat=CAT_CHART; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_TRIANGLE_DESC; reg[i].name="Triangulo descendente";  reg[i].abbr="Tri. Desc.";    reg[i].cat=CAT_CHART; reg[i].bias=BIAS_BEAR; i++;
   reg[i].id=PAT_TRIANGLE_SYM;  reg[i].name="Triangulo simetrico";    reg[i].abbr="Tri. Sim.";     reg[i].cat=CAT_CHART; reg[i].bias=BIAS_NEUTRAL; i++;
   reg[i].id=PAT_WEDGE_RISING;  reg[i].name="Cuna ascendente";        reg[i].abbr="Cuna Asc.";     reg[i].cat=CAT_CHART; reg[i].bias=BIAS_BEAR; i++;
   reg[i].id=PAT_WEDGE_FALLING; reg[i].name="Cuna descendente";       reg[i].abbr="Cuna Desc.";    reg[i].cat=CAT_CHART; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_RECTANGLE;     reg[i].name="Rectangulo (rango)";     reg[i].abbr="Rectangulo";    reg[i].cat=CAT_CHART; reg[i].bias=BIAS_NEUTRAL; i++;
   reg[i].id=PAT_CHANNEL_UP;    reg[i].name="Canal ascendente";       reg[i].abbr="Canal Asc.";    reg[i].cat=CAT_CHART; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_CHANNEL_DOWN;  reg[i].name="Canal descendente";      reg[i].abbr="Canal Desc.";   reg[i].cat=CAT_CHART; reg[i].bias=BIAS_BEAR; i++;
   reg[i].id=PAT_FLAG_BULL;     reg[i].name="Bandera alcista";        reg[i].abbr="Bandera Alc.";  reg[i].cat=CAT_CHART; reg[i].bias=BIAS_BULL; i++;
   reg[i].id=PAT_FLAG_BEAR;     reg[i].name="Bandera bajista";        reg[i].abbr="Bandera Baj.";  reg[i].cat=CAT_CHART; reg[i].bias=BIAS_BEAR; i++;
}

#endif // __PATTERNTYPES_MQH__
