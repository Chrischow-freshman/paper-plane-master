# Paper Plane Master  纸飞机飞行大师

> 组装你的专属纸飞机，在蓝天白云间飞得更远，征服每一个关卡！
>
> SwiftUI + SpriteKit   ·   iOS 16.0+   ·   纯原生体验

---

## 快速开始（在 Mac 上）

### 1. 用 Xcode 打开项目

```bash
# 在终端中执行
cd paper_plane_master
open Package.swift
```

Xcode 会自动解析 Swift Package 并准备好工程。如果遇到提示 "Trust and Open"，点击信任即可。

### 2. 选择运行目标

1. 在 Xcode 顶部 Scheme 下拉菜单中选择 **PaperPlaneMaster**
2. 目标设备选择 **iPhone 16 Pro**（或任意 iOS 16.0+ 的模拟器）

### 3. 运行

按 `Cmd+R` 编译并运行。模拟器将启动并进入纸飞机主菜单。

---

## 项目结构

```
PaperPlaneMaster/
├── App/
│   ├── PaperPlaneMasterApp.swift    # @main 入口 + 路由导航
│   └── AppDelegate.swift            # UIKit 代理
│
├── Models/
│   ├── Part.swift                   # 15 种部件 + 稀有度枚举
│   ├── PaperPlane.swift             # 飞机配置（机身/机翼/尾翼）
│   ├── Level.swift                  # 50 关 + 5 章节 + 星级评定
│   ├── PlayerData.swift             # 玩家存档 + 经济/能量系统
│   └── PhysicsConfig.swift          # 物理常量配置
│
├── ViewModels/
│   ├── GameViewModel.swift          # 核心游戏状态 + 全局路由
│   ├── BuilderViewModel.swift       # 飞机组装逻辑 + 属性评级
│   ├── LevelViewModel.swift         # 关卡进度
│   └── StoreViewModel.swift         # 商店购买
│
├── Views/
│   ├── MainMenuView.swift           # 主菜单 + GameCenter + 设置
│   ├── LevelSelectView.swift        # 章节选择 + 关卡网格
│   ├── BuilderView.swift            # 飞机 DIY 组装界面
│   ├── LaunchView.swift             # 发射角度/力度 + SpriteKit
│   ├── ResultView.swift             # 结算动画 + 星级展示
│   └── StoreView.swift              # 商店 + 部件收藏
│
├── Scenes/
│   ├── PhysicsSystem.swift          # 物理引擎（重力/升力/阻力/风）
│   ├── FlightScene.swift            # SpriteKit 飞行场景
│   ├── BackgroundLayer.swift        # 5 种主题背景
│   └── ParticleEffects.swift        # 粒子特效
│
├── Services/
│   ├── GameDataService.swift        # UserDefaults 持久化
│   ├── AdService.swift              # AdMob 广告管理
│   ├── AudioService.swift           # 音效/BGM 播放
│   └── HapticService.swift          # 系统触觉反馈
│
└── Extensions/
    └── CGVector+Physics.swift       # 向量数学扩展
```

---

## 技术架构

| 层级 | 技术 | 职责 |
|------|------|------|
| **UI 层** | SwiftUI | 菜单、HUD、关卡选择、商店、结算 |
| **游戏层** | SpriteKit | 飞行场景渲染、物理仿真、粒子特效 |
| **状态管理** | Combine / @Published | MVVM 数据流绑定 |
| **存储** | UserDefaults (Codable) | 玩家数据持久化 |
| **社交** | GameKit | 排行榜 + 成就系统 |
| **变现** | Google AdMob | 激励视频 + 插屏广告（预留） |

---

## 物理引擎

模拟真实纸飞机飞行的四项核心力：

| 力 | 公式 | 说明 |
|----|------|------|
| 重力 | `F = m × 9.8` | 恒定向下 |
| 升力 | `F = ½ρv²Cl` | 垂直于速度方向向上 |
| 阻力 | `F = ½ρv²Cd` | 与速度方向相反 |
| 推力 | 玩家发射力度 | 初始冲量 |

飞行分为四个阶段：爬升 → 过渡 → 滑翔 → 失速坠落。

---

## 部件系统

- ⚪ **普通** × 6 种 — 初始解锁
- 🔵 **稀有** × 5 种 — 中期关卡解锁
- 🟣 **史诗** × 3 种 — 特殊效果
- 🟡 **传说** × 1 种 — 成就解锁

**15 种部件 × 3 槽位 = 125 种组合**，每种组合飞行手感各不相同。

---

## 关卡设计

| 章节 | 关卡 | 目标距离 | 主题 |
|------|------|---------|------|
| 城市公园 | 1-10 | 10m → 50m | 蓝天绿树 |
| 海边沙滩 | 11-20 | 55m → 100m | 碧海金沙 |
| 山谷丘陵 | 21-30 | 105m → 160m | 山岚彩虹 |
| 雪峰高原 | 31-40 | 165m → 220m | 冰川极光 |
| 云端之上 | 41-50 | 225m → 300m | 星空银河 |

---

## 上架前检查清单

- [ ] 在 Xcode 中配置 Team (Signing & Capabilities)
- [ ] 替换 AdMob `GADApplicationIdentifier`（如有广告）
- [ ] 添加 1024×1024 App Icon
- [ ] 编写 App Store 描述和截图
- [ ] TestFlight 内测
- [ ] `Product → Archive` → App Store Connect 提交

---

## License

MIT
