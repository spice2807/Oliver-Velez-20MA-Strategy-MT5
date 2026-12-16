# Oliver Velez's 20 MA Strategy, Coded for MT5

**Free MetaTrader 5 Expert Advisor by [Backtest the Hype](https://www.youtube.com/@backtestthehype).**

Oliver Velez's 20 MA rules: trade with the 20, only from a narrow state (price, 20 and 200 close together), buy when a green bar takes out a red bar, risk one bar. This is the code from our Viewers' Edition video.

▶️ **Watch the video for the results:** https://youtu.be/wSF9XsznGak

| File | Market and chart | Versions |
|---|---|---|
| `BTH_Velez_20MA_EA.mq5` | Nasdaq, S&P 500, US30; M5 | V1 his exit (price goes wide from the 20) · V2 1R · V3 2R · V4 3R |

It needs `BTH_W16_Common.mqh` and `BTH_Swing.mqh` in the same folder.

## How to use

1. Download every file in this repo into one folder: `MQL5/Experts/BTH/` in your MetaTrader 5 data folder.
2. Open the `.mq5` file in MetaEditor and press Compile.
3. In the Strategy Tester, use "Every tick based on real ticks" and the chart named at the top of the file.
4. Pick the version with `InpVersion` (each version is explained at the top of the file).
5. Risk is a fixed amount per trade: `InpRiskUSD`, default $1,000 (1% of a $100K account).
6. Every session time is New York time. Set `InpServerMinusNY` to your broker's server time minus New York time, in hours (7 for most GMT+2/+3 brokers).

> The strategy idea belongs to the trader named. The code and the exact definitions are by Backtest the Hype: this is our mechanical reading of the video, not the trader's official rules. Where the video didn't say something, we made the call, and every call is written at the top of the file. For education only, not financial advice.

---

**Want strategies that already passed our tests?** They're on the [Backtest the Hype marketplace](https://backtestthehype.com/marketplace).
