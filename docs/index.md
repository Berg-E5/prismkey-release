---
layout: home

hero:
  name: "PrismKey"
  text: "新一代数字商品电商与自动化履约平台"
  tagline: "v1.1.0 全新 Admin Console 2.0 · 原生 SSR/SEO · 成品号内置实时 2FA 取码 · 9 通道多号池容灾 · 免费自带 Telegram 机器人"
  actions:
    - theme: brand
      text: 10 分钟上手教程
      link: /guide/getting-started
    - theme: alt
      text: Admin 2.0 后台手册
      link: /guide/admin-console
    - theme: alt
      text: 30 秒一键部署
      link: /deploy/linux
    - theme: alt
      text: 下载 v1.1.0
      link: https://github.com/Berg-E5/prismkey-release/releases/latest

features:
  - icon: 🖥️
    title: Admin Console 2.0 专业级控制台
    details: 12 大业务模块全侧滑抽屉/模态框交互，含营收净利润双曲线、会员调账、多 SKU 与批发阶梯价编辑器、结构化支付表单与报文检查器。
  - icon: 🔐
    title: 5 合 1 交付引擎 + 2FA 保险库
    details: 支持静态卡密（批次导出防重卖）、成品号内置 30 秒实时 2FA 取码器、50MB 签名文件、人工代充自定义表单与 HMAC Webhook 发货。
  - icon: 💳
    title: 9 通道支付容灾与回调审计
    details: 支付宝、微信 V3、易支付、Stripe、PayPal、BEpusdt、TokenPay、钱包与沙盒；多号池按权重/日限额轮询，Webhook 原文审计一键重放补单。
  - icon: 🏪
    title: 分销独立子站 + 站对站供应链
    details: 支持 /s/[slug] 与独立/泛域名 Host 路由、自定义加价与 T+N 延迟结算；内置双向 HMAC 供货协议，可无缝对接上下游总仓。
  - icon: 🤖
    title: 免费内置 Telegram 机器人
    details: 零额外插件费，可视化配置自定义菜单与 Mini App 按钮、内置交互指令模拟器、实时订单/低库存告警与全量群发广播。
  - icon: ⚡
    title: 零外部依赖 · 银行级安全
    details: 单进程 Next.js + Node 原生 SQLite WAL 原子锁零超卖；AES-256-GCM 全密文落盘、细粒度 RBAC、IP 白名单 API Token、管理员 2FA 与秘密后台路径。
---
