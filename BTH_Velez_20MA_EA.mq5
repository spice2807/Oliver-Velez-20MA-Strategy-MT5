//+------------------------------------------------------------------+
//|                       BTH_Velez_20MA_EA.mq5                      |
//|                                              Backtest the Hype   |
//|  Oliver Velez - "I WISH I KNEW THIS EARLIER" (YouTube GJPeXM91sP8)|
//|  Viewers' Edition pre-test (23 Nov 2026).                        |
//|  HIS RULES: trade with the 20-period MA [0:08] · rising 20 = only |
//|   buys, falling 20 = only sells [0:33] · buy green bars that take |
//|   out red ("green removing red") [3:40] - mirror for sells [6:25] |
//|   · only from a NARROW state: price, 20 and 200 clustered [4:50]  |
//|   · risk = one bar ("one-bar loss rule") [6:45][11:13]            |
//|   · take profits when price goes WIDE from the 20 [9:53][25:27].  |
//|  OUR CALLS: 5-min chart · flat 20 = moved < 0.1 ATR over 3 bars ->|
//|   no trade · narrow = |20-200| <= 1 ATR and |close-20| <= 1 ATR · |
//|   "green removes red" = previous bar red, signal bar green and    |
//|   closes above the red bar's high · enter at the next tick after  |
//|   the close · stop = other side of the signal bar · entries 9:30- |
//|   15:55 NY, flat at 16:00 NY · one trade at a time.               |
//|  TEST VERSION: V1 his exit (close when price closes >= 2 ATR from |
//|   the 20 = "wide") · V2 1R · V3 2R · V4 3R.                       |
//+------------------------------------------------------------------+
#property copyright "Backtest the Hype"
#property version   "1.00"
#property description "Oliver Velez 20-MA 'green removes red'. Coded by Backtest the Hype."

input group "TEST VERSION - change only this"
input int InpVersion = 1;            // Test version 1-4 (see header)

#include "BTH_W16_Common.mqh"

input group "Strategy (optional)"
input int    InpFast      = 20;      // Fast MA (his 20)
input int    InpSlow      = 200;     // Slow MA (his 200)
input int    InpAtr       = 14;      // ATR period (our yardstick for narrow / wide)
input int    InpEntry     = 1;       // Entry: 1 = the moment price breaks the red bar (his words), 0 = wait for the candle close
input double InpFlatAtr   = 0.10;    // 20 counts as flat if it moved less than this x ATR over 3 bars
input double InpNarrowAtr = 1.0;     // Narrow state: 20-200 gap and price-20 gap <= this x ATR
input double InpWideAtr   = 2.0;     // V1 exit: price closes this x ATR away from the 20
input int    InpStartNY   = 570;     // First entry (NY minutes, 9:30)
input int    InpLastNY    = 955;     // Last entry (NY minutes, 15:55)
input int    InpFlatNY    = 960;     // Close everything (NY minutes, 16:00)

int hFast = INVALID_HANDLE, hSlow = INVALID_HANDLE, hAtr = INVALID_HANDLE;
datetime lastBar = 0;
int armDir = 0; double armLvl = 0; datetime armBar = 0; string armInfo = "";

double RR() { return InpVersion == 2 ? 1.0 : InpVersion == 3 ? 2.0 : InpVersion == 4 ? 3.0 : 0.0; }

bool Buf(const int h, const int n, double &a[])
  {
   ArraySetAsSeries(a, true);
   return CopyBuffer(h, 0, 1, n, a) == n;       // a[0] = last CLOSED bar
  }

void OnBar()
  {
   MqlRates r[]; ArraySetAsSeries(r, true);
   if(CopyRates(_Symbol, (ENUM_TIMEFRAMES)_Period, 1, 2, r) != 2) return;    // r[0] = signal bar, r[1] = bar before
   double f[], s[], a[];
   if(!Buf(hFast, 4, f) || !Buf(hSlow, 1, s) || !Buf(hAtr, 1, a)) return;
   double atr = a[0]; if(atr <= 0) return;
   int m = NYMin(r[0].time + PeriodSeconds());                          // NY time at the bar's close

   // flat at the end of the session
   if(HasPos() && m >= InpFlatNY) { W_Close("16:00 flat"); return; }
   // V1: his exit - price has gone WIDE from the 20
   if(HasPos() && InpVersion == 1 && c_dir * (r[0].close - f[0]) >= InpWideAtr * atr) { W_Close("wide from the 20"); return; }
   if(HasPos() || m < InpStartNY || m > InpLastNY) return;

   double slope = f[0] - f[3];
   int bias = slope > InpFlatAtr * atr ? 1 : slope < -InpFlatAtr * atr ? -1 : 0;
   if(bias == 0) return;
   bool narrow = MathAbs(f[0] - s[0]) <= InpNarrowAtr * atr && MathAbs(r[0].close - f[0]) <= InpNarrowAtr * atr;

   if(InpEntry == 1)
     {
      // his entry: green trades ABOVE the red bar (sell: red trades BELOW the green bar) -> arm a break of that bar for the next bar
      bool redBar = r[0].close < r[0].open, grnBar = r[0].close > r[0].open;
      int ad = bias > 0 && redBar ? 1 : bias < 0 && grnBar ? -1 : 0;
      if(ad == 0) return;
      s_setups++;
      if(!narrow) { s_skipped++; return; }
      armDir = ad; armLvl = ad > 0 ? r[0].high + TickSz() : r[0].low - TickSz(); armBar = r[0].time + PeriodSeconds();
      armInfo = StringFormat("\"why\":\"%s\",\"atr\":%s,\"ma20\":%s,\"ma200\":%s", ad > 0 ? "green breaks red" : "red breaks green",
                             DoubleToString(atr, _Digits), DoubleToString(f[0], _Digits), DoubleToString(s[0], _Digits));
      return;
     }
   bool longSig  = bias > 0 && r[1].close < r[1].open && r[0].close > r[0].open && r[0].close > r[1].high;
   bool shortSig = bias < 0 && r[1].close > r[1].open && r[0].close < r[0].open && r[0].close < r[1].low;
   if(!longSig && !shortSig) return;
   s_setups++;
   if(!narrow) { s_skipped++; return; }
   int d = longSig ? 1 : -1;
   double st = d > 0 ? r[0].low - TickSz() : r[0].high + TickSz();
   string info = StringFormat("\"why\":\"%s\",\"atr\":%s,\"ma20\":%s,\"ma200\":%s", d > 0 ? "green removes red" : "red removes green",
                              DoubleToString(atr, _Digits), DoubleToString(f[0], _Digits), DoubleToString(s[0], _Digits));
   W_Market(d, st, 0, RR(), 1, info, r[0].time);
  }

int OnInit()
  {
   if(InpVersion < 1 || InpVersion > 4) { Print("Velez: version 1-4"); return INIT_PARAMETERS_INCORRECT; }
   hFast = iMA(_Symbol, (ENUM_TIMEFRAMES)_Period, InpFast, 0, MODE_SMA, PRICE_CLOSE);
   hSlow = iMA(_Symbol, (ENUM_TIMEFRAMES)_Period, InpSlow, 0, MODE_SMA, PRICE_CLOSE);
   hAtr  = iATR(_Symbol, (ENUM_TIMEFRAMES)_Period, InpAtr);
   if(hFast == INVALID_HANDLE || hSlow == INVALID_HANDLE || hAtr == INVALID_HANDLE) return INIT_FAILED;
   W_Init("Velez", InpVersion == 1 ? "20MA, exit when wide (2 ATR)" : "20MA, " + DoubleToString(RR(), 0) + "R", (ENUM_TIMEFRAMES)_Period);
   return INIT_SUCCEEDED;
  }
void OnDeinit(const int reason) { W_Deinit(); }
double OnTester() { return s_sumR; }

void OnTick()
  {
   W_OnTick();
   datetime t = iTime(_Symbol, (ENUM_TIMEFRAMES)_Period, 0);
   if(t != lastBar) { armDir = 0; if(lastBar != 0) { OnBar(); W_Panel(); } lastBar = t; }
   // impulse entry: only during the bar right after the setup bar
   if(armDir != 0 && t == armBar && !HasPos())
     {
      double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      if((armDir > 0 && bid >= armLvl) || (armDir < 0 && bid <= armLvl))
        {
         double st = armDir > 0 ? iLow(_Symbol, (ENUM_TIMEFRAMES)_Period, 0) - TickSz() : iHigh(_Symbol, (ENUM_TIMEFRAMES)_Period, 0) + TickSz();   // risk = this one bar
         if((armDir > 0 && st < bid) || (armDir < 0 && st > bid)) W_Market(armDir, st, 0, RR(), 1, armInfo, armBar);
         armDir = 0;
        }
     }
  }
//+------------------------------------------------------------------+
