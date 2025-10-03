//+------------------------------------------------------------------+
//|                                               TestIndicator.mq5 |
//|                               Copyright 2024, TrainFlow          |
//|                                    https://www.trainflow.dev     |
//+------------------------------------------------------------------+
#property copyright "Copyright 2024, TrainFlow"
#property link      "https://www.trainflow.dev"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2

//--- plot settings
#property indicator_label1  "Fast EMA"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrBlue
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

#property indicator_label2  "Slow EMA"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrRed
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

// Input parameters
input int FastPeriod = 12;    // Fast EMA period
input int SlowPeriod = 26;    // Slow EMA period

// Indicator buffers
double FastEMABuffer[];
double SlowEMABuffer[];

// Indicator handles
int fast_ema_handle;
int slow_ema_handle;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
    // Set indicator buffers
    SetIndexBuffer(0, FastEMABuffer, INDICATOR_DATA);
    SetIndexBuffer(1, SlowEMABuffer, INDICATOR_DATA);
    
    // Set indicator names
    PlotIndexSetString(0, PLOT_LABEL, "Fast EMA(" + IntegerToString(FastPeriod) + ")");
    PlotIndexSetString(1, PLOT_LABEL, "Slow EMA(" + IntegerToString(SlowPeriod) + ")");
    
    // Create EMA handles
    fast_ema_handle = iMA(_Symbol, PERIOD_CURRENT, FastPeriod, 0, MODE_EMA, PRICE_CLOSE);
    slow_ema_handle = iMA(_Symbol, PERIOD_CURRENT, SlowPeriod, 0, MODE_EMA, PRICE_CLOSE);
    
    if(fast_ema_handle == INVALID_HANDLE || slow_ema_handle == INVALID_HANDLE)
    {
        Print("Failed to create EMA handles");
        return INIT_FAILED;
    }
    
    // Set indicator precision
    IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
    
    return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    // Release handles
    if(fast_ema_handle != INVALID_HANDLE)
        IndicatorRelease(fast_ema_handle);
    if(slow_ema_handle != INVALID_HANDLE)
        IndicatorRelease(slow_ema_handle);
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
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
    // Calculate start position
    int start = prev_calculated;
    if(start == 0)
        start = 1;
    
    // Calculate EMA values
    if(CopyBuffer(fast_ema_handle, 0, 0, rates_total, FastEMABuffer) <= 0)
        return 0;
    
    if(CopyBuffer(slow_ema_handle, 0, 0, rates_total, SlowEMABuffer) <= 0)
        return 0;
    
    return rates_total;
}

//+------------------------------------------------------------------+
