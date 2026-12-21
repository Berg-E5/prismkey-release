# 体验演示站与一键部署 Demo

PrismKey 开箱自带完整的演示种子数据（涵盖 5 种数字交付形态、2FA 成品号、Sandbox 模拟收银台、分销子站、Mock 上游货源与 Telegram 机器人模拟器）。

## 一键部署你自己的在线演示站（免源码）

### 方式 A：Render / Railway / Koyeb / Zeabur 免费云容器一键拉起
公开仓库已内置免源码演示镜像配置 `Dockerfile.demo` 与 `render.yaml`：
- 在 [Render.com](https://render.com) → **New → Blueprint** 选择 `https://github.com/Berg-E5/prismkey-release`，即可在 2 分钟内自动拉起一个带 HTTPS 公网域名的免费 PrismKey 演示站（全程零源码编译，直接拉取 Release 成品包）。

### 方式 B：自有 VPS 一键拉起「每日自动重置」公网演示站
如果你有一台 Linux VPS（例如绑定 `demo.yourdomain.com`），运行专用演示站脚本，自动配置 HTTPS + **每日凌晨 04:00 自动清空并重置演示数据库**（防止访客改乱数据）：

```bash
curl -fsSL https://raw.githubusercontent.com/Berg-E5/prismkey-release/main/deploy-demo.sh -o /tmp/deploy-demo.sh
sudo bash /tmp/deploy-demo.sh
```

---

## 演示站默认体验凭证与测试玩法

| 入口 | 默认凭证 / 测试码 | 推荐体验路径 |
| --- | --- | --- |
| **管理控制台** (`/admin`) | `admin@prismkey.local` / `Admin@123456` | 毛利转化漏斗、批量导卡与导出出库、Webhook 审计、一键同步上游、Telegram 模拟器、RBAC Token |
| **演示会员 & 分销商** (`/account` · `/reseller`) | `demo@prismkey.local` / `Demo@123456` | 自带 ¥200 钱包余额、白银 3% 折扣、AFF 码 `PRISM88` 与独立分销子站 `/s/nova-store` |
| **优惠券测试** | `PRISM10`（9 折） / `WELCOME20`（满 ¥50 减 ¥20） | 在极速结账抽屉或合并购物车输入验证实时试算 |
| **余额礼品卡测试** | `PKGC-DEMO-2026-8888`（¥50） | 登录会员中心一键兑换至站内钱包 |
| **批发阶梯价测试** | `DevSuite Ultimate 全家桶` 买 3 件 | 加购后数量调到 3 件，自动由 `¥89.00` 降为 `¥75.00` |
| **内置 2FA + 一键售后换新** | 购买 `AI Workspace Pro 成品号` | Sandbox 模拟支付 → SSE 秒出实时 6 位 2FA 码 + 私密使用指南 → 发起售后 → 后台一键补发新号 |
