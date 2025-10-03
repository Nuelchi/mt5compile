//+------------------------------------------------------------------+
//|                                                     SimpleEA.mq5 |
//|                               Copyright 2024, TrainFlow          |
//|                                    https://www.trainflow.dev     |
//+------------------------------------------------------------------+
#property copyright "Copyright 2024, TrainFlow"
#property link      "https://www.trainflow.dev"
#property version   "1.00"

#include <Trade\Trade.mqh>

// Input parameters
input double   LotSize       = 0.1;     // Position size
input int      RSI_Period    = 14;      // RSI period
input double   RSI_Oversold  = 30;      // RSI oversold level
input double   RSI_Overbought= 70;      // RSI overbought level
input int      StopLoss      = 50;      // Stop loss in points
input int      TakeProfit    = 100;     // Take profit in points

// Global variables
CTrade trade;
int rsi_handle;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
    // Initialize RSI indicator
    rsi_handle = iRSI(_Symbol, PERIOD_CURRENT, RSI_Period, PRICE_CLOSE);
    
    if(rsi_handle == INVALID_HANDLE)
    {
        Print("Failed to create RSI indicator handle");
        return INIT_FAILED;
    }
    
    Print("TrainFlow SimpleEA initialized successfully");
    return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    // Release indicator handle
    if(rsi_handle != INVALID_HANDLE)
        IndicatorRelease(rsi_handle);
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
    // Get RSI values
    double rsi[];
    ArraySetAsSeries(rsi, true);
    
    if(CopyBuffer(rsi_handle, 0, 0, 2, rsi) < 2)
        return;
    
    double current_rsi = rsi[0];
    
    // Check for open positions
    bool hasPosition = false;
    for(int i = 0; i < PositionsTotal(); i++)
    {
        if(PositionGetSymbol(i) == _Symbol)
        {
            hasPosition = true;
            break;
        }
    }
    
    // Trading logic
    if(!hasPosition)
    {
        // Buy signal: RSI oversold
        if(current_rsi < RSI_Oversold)
        {
            double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
            double sl = ask - StopLoss * _Point;
            double tp = ask + TakeProfit * _Point;
            
            trade.Buy(LotSize, _Symbol, ask, sl, tp, "TrainFlow RSI Buy");
        }
        
        // Sell signal: RSI overbought
        if(current_rsi > RSI_Overbought)
        {
            double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
            double sl = bid + StopLoss * _Point;
            double tp = bid - TakeProfit * _Point;
            
            trade.Sell(LotSize, _Symbol, bid, sl, tp, "TrainFlow RSI Sell");
        }
    }
}

//+------------------------------------------------------------------+
