# CLAUDE.md

比特币行情收集机器人 + 实时操作建议 iOS 应用（Lens）

## 项目概述

iOS 17+ 本地运行的比特币行情工具：
- **实时价格**：Binance WebSocket (`btcusdt@ticker`)
- **历史 K 线**：CoinGecko API（1天/7天/30天）
- **技术分析**：RSI、MACD、EMA/SMA，纯本地计算
- **操作建议**：多指标加权投票引擎（买入/卖出/观望）
- **价格提醒**：本地通知（UNUserNotificationCenter）

## 在 Mac/Xcode 中运行

### 前置条件
- macOS 14+，Xcode 15+，iPhone 模拟器或真机（iOS 17+）

### 步骤
1. 克隆仓库后，在 Xcode 中打开 `Package.swift`
2. 新建 iOS App Target，命名 `Lens`，部署目标 iOS 17
3. 将 `Sources/Lens/` 下所有文件添加到 App Target
4. 在 App Target 的 `Info.plist` 中添加：
   - `NSAppTransportSecurity` → `NSAllowsArbitraryLoads: YES`（或仅允许 `stream.binance.com` 和 `api.coingecko.com`）
5. 在 `LensApp.swift` 顶部添加 `@main` 标注
6. 运行 (⌘R)

### 或者直接以 SPM 方式使用
```
File → Add Package Dependencies → 选择本地目录
```
然后在你的 iOS 项目中 `import LensCore`（模型+分析层）。

## 测试（纯逻辑层，可在 macOS 上运行）

```bash
swift test
```

测试覆盖：
- `TechnicalIndicatorsTests`：SMA/EMA/RSI/MACD 计算正确性
- `SignalEngineTests`：信号引擎规则逻辑

## 目录结构

```
Sources/
├── LensCore/          # 纯 Swift，跨平台可测试
│   ├── Models/        # BTCTicker, OHLCData, MarketStats, TradingSignal
│   └── Analysis/      # TechnicalIndicators, SignalEngine
└── Lens/              # iOS 平台层
    ├── LensApp.swift  # App 入口（Xcode 中加 @main）
    ├── Services/      # BinanceWebSocketService, CoinGeckoService, NotificationService
    ├── ViewModels/    # BitcoinViewModel
    └── Views/         # SwiftUI 界面（Dashboard, Chart, Signal, Alert）
Tests/
└── LensTests/         # 单元测试（依赖 LensCore）
```

## 技术分析信号规则

| 指标 | 权重 | 买入条件 | 卖出条件 |
|------|------|---------|---------|
| RSI(14) | 30% | < 30 超卖 | > 70 超买 |
| MACD 柱 | 30% | 由负转正（金叉） | 由正转负（死叉） |
| 均线趋势 | 25% | MA50 > MA200 | MA50 < MA200 |
| 价格/MA20 | 15% | 价格高于 MA20 | 价格低于 MA20 |

综合评分 ≥ 0.65 → 强烈买入；0.3–0.65 → 买入；-0.3–0.3 → 观望；以此类推。

## 免责声明

本工具仅供学习和参考，不构成投资建议。
