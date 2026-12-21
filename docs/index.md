---
layout: home

hero:
  name: "PrismKey"
  text: "新一代数字商品电商与自动履约平台"
  tagline: "原生 SSR/SEO · 极速滑出结账 + SSE 秒发 · 成品号内置实时 2FA 动态取码 · 9 通道支付容灾 · 免费自带 Telegram 机器人"
  actions:
    - theme: brand
      text: 30 秒快速部署
      link: /deploy/linux
    - theme: alt
      text: 体验演示站
      link: /demo
    - theme: alt
      text: 下载 v1.0.0 成品包
      link: https://github.com/Berg-E5/prismkey-release/releases/latest

features:
  - icon: ⚡
    title: 极速滑出结账 + SSE 实时保险箱
    details: 告别多步跳页与轮询刷新。支持多商品合并购物车、批发阶梯价实时计算，支付确认毫秒级动画解锁加密数字资产保险箱。
  - icon: 🔐
    title: 5 合 1 数字交付引擎（含内置 2FA）
    details: 原生支持静态卡密、结构化成品号（内置实时 6 位 TOTP 动态取码器）、限次防盗链签名文件、人工定制表单与外部 Webhook 自动开通。
  - icon: 💳
    title: 9 通道支付 + 容灾池 + 回调审计台
    details: 内置支付宝、微信 v3、易支付、Stripe、PayPal、BEpusdt、TokenPay、站内钱包与 Sandbox 模拟器，支持多账号轮询容灾与一键补单。
  - icon: 🛡️
    title: 银行级安全与防恶意锁库风控
    details: 卡密与商户密钥全量 AES-256-GCM 落盘加密；SQLite WAL 原子行锁零超卖；单 IP 未支付配额、SSRF 拦截、登录爆破锁定与 RBAC API 令牌。
  - icon: 🏪
    title: 分销商独立子站 + 站对站供应链
    details: 支持 /s/[slug] 与独立/泛域名白标子站、T+N 延迟确认结算、订单退款自动冲销；双向 HMAC-SHA256 上下游目录同步与自动进货。
  - icon: 🤖
    title: 免费内置 Telegram 售货机器人
    details: 无需额外购买授权。支持 /products、/buy、/order、自定义 Mini App 菜单、实时成交推送、用户消息群发与后台免域名交互模拟器。
---
