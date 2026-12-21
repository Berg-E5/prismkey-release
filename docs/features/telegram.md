# Telegram 售货机器人与消息群发

PrismKey 免费原生内置独立 Telegram 售货机器人，复用同一套原子下单与数字资产保险箱引擎。

## 支持的指令与交互
- `/start` — 展示欢迎语与自定义菜单（支持内联指令按钮及 **HTTPS Telegram Mini App 入口**）
- `/products` — 列出所有在售商品、价格、实时库存与一键购买内联按钮
- `/buy <规格ID> <邮箱>` — 原子锁库存创建订单并返回支付与资产保险箱链接
- `/order <订单号>` — 实时查询订单状态与已解锁资产数量

## 快速配置步骤
1. 在 Telegram 找 `@BotFather` 创建机器人并获取 `Bot Token`。
2. 打开 PrismKey 管理后台「Telegram 机器人」，填入 Token（AES-256-GCM 加密存储）、Bot 用户名与管理员通知 Chat ID（多个用逗号分隔）。
3. 勾选「启用远程 Bot API」与「新成交实时推送管理员」并保存。
4. 点击注册 Webhook，系统会自动绑定 `https://你的域名/api/webhooks/telegram` 并校验 `X-Telegram-Bot-Api-Secret-Token`。

## 内置模拟器与消息群发
- **免域名交互模拟器**：即使在本地开发或未配置公网 HTTPS 时，也能直接在后台输入 `/start`、`/products`、`/buy 1 test@mail.com` 实时预览机器人回复与内联按钮。
- **用户消息群发（Broadcast）**：支持向所有与机器人交互过的用户一键推送支持 HTML 格式的活动公告，并记录目标数与送达数。
