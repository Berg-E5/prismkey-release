# 9 通道支付、多账号容灾池与回调审计台

## 内置支付适配器

| 通道 Provider | 说明 | 验签/加密机制 |
| --- | --- | --- |
| `sandbox` | 内置模拟收银台（一键测试成功/失败） | HMAC-SHA256 |
| `wallet` | 站内钱包余额支付（支持混合抵扣） | 事务内原子扣款 |
| `alipay` | 支付宝当面付 / 电脑网页支付 | RSA2 (SHA256withRSA) |
| `wechatpay` | 微信支付 v3 Native / H5 | WECHATPAY2-SHA256-RSA2048 + AES-256-GCM 回调解密 |
| `epay` | 彩虹易支付通用聚合协议 | 排序参数 MD5 验签 |
| `stripe` | Stripe Checkout（信用卡 / Apple Pay） | `Stripe-Signature` HMAC-SHA256 |
| `paypal` | PayPal REST v2 Checkout Orders | OAuth2 + Webhook 校验 |
| `bepusdt` | BEpusdt / Epusdt USDT-TRC20/ERC20 | MD5 签名校验 |
| `tokenpay` | TokenPay 多链（USDT/TRX/ETH/TON） | MD5 签名校验 |

所有通道的回调地址统一为：
```text
https://你的域名/api/webhooks/pay/<provider>/<channelId>
```

## 多账号容灾池（Pool Failover）
- 同一支付类型可配置多个商户账号并设置相同的 `pool_group`（例如 `alipay_pool`）。
- 支持独立配置**轮询权重 (`weight`)** 与 **日收款限额 (`daily_limit_cents`)**。
- 当某个商户号达到日限额或接口报错时，系统自动将其标记熔断并**无缝切换到池内下一个健康账号**，保障 24 小时不断单。

## Webhook 回调审计与一键补单台
- 后台「支付池与回调」记录每一笔入站支付回调的原始报文、验签状态（`PASS`/`FAIL`）、耗时与处理结果。
- 遇到第三方回调异常或线下转账，支持在回调台一键「重放补单」，或在订单列表中填入外部流水号 / 链上 TxHash 执行「人工确认收款并补单」。
