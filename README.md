# my-router

基于 Foundry 的 **EVM DEX 聚合 Router** 脚手架（可升级）。

目标：做一个类似 GMGN SwapX 思路的自有聚合入口——用户打到 Router，按 `Route[]` 多跳路由到 Pancake V2/V3、Uniswap V3/V4、Flap 等协议，并抽成。

## 当前状态（重要）

**暂时不写成交逻辑。**

本仓库目前只有：

- 目录与空函数架子
- Transparent Proxy 可升级结构
- 最小部署 / 升级脚本与测试

**等 Golang 全栈项目处理完后，再继续研究并实现本聚合路由。**

现在所有核心交易路径均为 `revert NotImplemented()` / `TODO`。

---

## 技术选型

| 项 | 选择 |
|----|------|
| 框架 | Foundry |
| Solidity | **0.8.30**（不要用 0.9.0） |
| 可升级 | OpenZeppelin TransparentUpgradeableProxy |
| 参考对象 | BSC 上 GMGN SwapX（研究用，非 fork） |

---

## 目录说明

```text
my-router/
├── src/
│   ├── Router.sol                 # 主入口（可升级实现合约）
│   ├── libraries/
│   │   └── RouteLib.sol           # Route / RouteKind 定义
│   ├── interfaces/
│   │   ├── IRouter.sol            # 对外接口
│   │   ├── IUniswapV2Pair.sol     # V2 池最小接口
│   │   ├── IUniswapV3Pool.sol     # V3 池最小接口
│   │   └── IFlapPortal.sol        # Flap Portal 占位接口
│   ├── adapters/
│   │   ├── IAdapter.sol           # 单跳适配器接口
│   │   ├── V2Adapter.sol          # Pancake/Uni V2（空）
│   │   ├── V3Adapter.sol          # Pancake/Uni V3（空）
│   │   ├── V4Adapter.sol          # Uniswap V4（空）
│   │   └── LaunchpadAdapter.sol   # Flap 等发射台（空）
│   └── callbacks/
│       └── SwapCallbacks.sol      # V3/V4 回调空函数
├── script/
│   ├── Deploy.s.sol               # 部署 implementation + proxy
│   └── Upgrade.s.sol              # ProxyAdmin 升级
├── test/
│   └── Router.t.sol               # 初始化 / pause / 空 swap 测试
├── foundry.toml                   # 固定 solc = 0.8.30
└── .vscode/settings.json          # IDE 也固定 0.8.30
```

### 各目录在做什么

| 路径 | 作用 |
|------|------|
| `Router.sol` | 用户入口；收手续费配置；按 `kind` 分发到 adapter（逻辑待写） |
| `libraries/` | 路由数据结构，全项目共用 |
| `interfaces/` | 对外 ABI + 外部协议最小接口，方便以后联调 |
| `adapters/` | 每种 DEX/发射台单独适配，Router 不写死协议细节 |
| `callbacks/` | 池子回调入口（V3 `*SwapCallback`、V4 `unlockCallback`） |
| `script/` | 部署与升级，不掺业务 |
| `test/` | 先保证「能部署、能升级结构、空函数行为符合预期」 |

---

## 核心数据：`Route` / `RouteKind`

```solidity
enum RouteKind { V2, V3, V4, Flap, Unknown }

struct Route {
    RouteKind kind;
    address tokenIn;
    address tokenOut;
    address pool;
    uint24 fee;
    int24 tickSpacing;
    address hooks;
    bytes hookData;
    address poolManager;
    bytes32 poolId;
}
```

| kind | 计划对接 |
|------|----------|
| `V2` | PancakeSwap V2 等 |
| `V3` | Pancake V3 / Uniswap V3 |
| `V4` | Uniswap V4 |
| `Flap` | Flap Portal 内盘 bonding |

---

## 函数说明（简要）

### `Router.sol`（主合约）

| 函数 | 做什么 |
|------|--------|
| `initialize(...)` | 代理初始化：owner、feeCollector、费率 |
| `swap(routes, recipient, amountIn, amountOutMin, deadline)` | **主交易入口**；多跳聚合（暂未实现） |
| `_dispatch(route, amountIn)` | 按 `kind` 分发到对应 adapter（暂未实现） |
| `feeCollector()` / `feeRate()` / `feeDenominator()` | 手续费配置只读 |
| `setFeeCollector` / `setFeeRate` | owner 改收费地址/费率 |
| `pause` / `unpause` | 紧急暂停交易 |
| `receive()` | 接收原生币 |

### `IAdapter` / 各 Adapter

| 函数 | 做什么 |
|------|--------|
| `swapHop(route, amountIn)` | 执行**单跳**成交，返回 `amountOut`（均为 TODO） |

### `SwapCallbacks.sol`

| 函数 | 做什么 |
|------|--------|
| `uniswapV3SwapCallback` | Uni V3 池回调扣款（TODO） |
| `pancakeV3SwapCallback` | Pancake V3 池回调扣款（TODO） |
| `unlockCallback` | Uniswap V4 unlock 回调（TODO） |

### 脚本

| 脚本 | 做什么 |
|------|--------|
| `Deploy.s.sol` | 部署 Router 实现 + Transparent Proxy 并 `initialize` |
| `Upgrade.s.sol` | 用 ProxyAdmin 指向新实现 |

---

## 常用命令

```bash
forge build
forge test

# 部署（示例）
forge script script/Deploy.s.sol --rpc-url <RPC> --broadcast

# 升级（需要 PROXY / PROXY_ADMIN）
PROXY=0x... PROXY_ADMIN=0x... forge script script/Upgrade.s.sol --rpc-url <RPC> --broadcast
```

---

## 编译器版本问题（0.9.0 报错）

若 IDE 出现：

```text
Source file requires different compiler version
(current compiler is 0.9.0+commit....)
```

**原因：** 编辑器用了 Solidity **0.9.0**，本项目与 OpenZeppelin 依赖需要 **0.8.x**。

**已固定：**

1. `foundry.toml` → `solc = "0.8.30"`
2. `.vscode/settings.json` → `solidity.compileUsingRemoteVersion = v0.8.30+...`

**请你本地再确认：**

1. Command Palette → `Developer: Reload Window`
2. Solidity 扩展编译器选 **0.8.30**（不要 0.9.0 / nightly）
3. 以 `forge build` 为准；通过即合约侧无问题

> 当前不要升级到 0.9.0：OZ 依赖尚未按 0.9 适配。

---

## 后续计划（暂停中）

1. 完成 Golang 全栈项目  
2. 回来实现：`swap` 编排、手续费、V2 → V3 → Flap → V4  
3. 补 BSC fork 测试与真实池联调  
4. 再考虑存储布局优化 / 更多 adapter

---

## Foundry 文档

https://book.getfoundry.sh/
