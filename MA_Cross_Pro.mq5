//+------------------------------------------------------------------+
#include <Trade/Trade.mqh>
CTrade trade;

// === INPUT ===
input double Lot = 0.01;
input int FastMA = 20;
input int SlowMA = 50;
input int StopLoss = 2000;
input int TakeProfit = 6000;
input int MaxSpread = 300;
input int Slippage = 20;

// === GLOBAL ===
int fastHandle;
int slowHandle;
datetime lastBarTime = 0;

//+------------------------------------------------------------------+
int OnInit()
{
   fastHandle = iMA(_Symbol,_Period,FastMA,0,MODE_EMA,PRICE_CLOSE);
   slowHandle = iMA(_Symbol,_Period,SlowMA,0,MODE_EMA,PRICE_CLOSE);

   if(fastHandle == INVALID_HANDLE || slowHandle == INVALID_HANDLE)
   {
      Print("Failed to create MA handles");
      return(INIT_FAILED);
   }

   return(INIT_SUCCEEDED);
}
//+------------------------------------------------------------------+
void OnTick()
{
   datetime currentBar = iTime(_Symbol,_Period,0);
   if(currentBar == lastBarTime)
      return;

   lastBarTime = currentBar;

   double ask = SymbolInfoDouble(_Symbol,SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol,SYMBOL_BID);

   double spread = (ask-bid)/_Point;
   if(spread > MaxSpread)
      return;

   if(PositionSelect(_Symbol))
      return;

   // --- ambil data MA
   double fastBuffer[2];
   double slowBuffer[2];

   if(CopyBuffer(fastHandle,0,0,2,fastBuffer) <= 0) return;
   if(CopyBuffer(slowHandle,0,0,2,slowBuffer) <= 0) return;

   double fast_now  = fastBuffer[0];
   double fast_prev = fastBuffer[1];

   double slow_now  = slowBuffer[0];
   double slow_prev = slowBuffer[1];

   double sl_buy  = ask - StopLoss * _Point;
   double tp_buy  = ask + TakeProfit * _Point;

   double sl_sell = bid + StopLoss * _Point;
   double tp_sell = bid - TakeProfit * _Point;

   trade.SetDeviationInPoints(Slippage);

   // BUY CROSS
   if(fast_prev < slow_prev && fast_now > slow_now)
   {
      Print("BUY Signal");
      trade.Buy(Lot,_Symbol,ask,sl_buy,tp_buy);
   }

   // SELL CROSS
   if(fast_prev > slow_prev && fast_now < slow_now)
   {
      Print("SELL Signal");
      trade.Sell(Lot,_Symbol,bid,sl_sell,tp_sell);
   }
}
//+------------------------------------------------------------------+