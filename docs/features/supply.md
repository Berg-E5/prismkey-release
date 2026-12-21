# 站对站双向供应链对接

PrismKey 同时内置了**下游采购客户端**与**上游供货服务端**，采用统一的 **HMAC-SHA256 防重放签名协议**。

## 作为下游：一键拉取上游目录 & 自动进货
1. 在后台「站对站供应链」添加上游站点（填写 Base URL、API Key、HMAC Secret 与默认加价比例，例如 `+20%`）。
2. 点击「一键同步上游商品目录」，系统自动导入商品与规格、按加价比例生成本地零售价、保留上游 `UNLIMITED` 无限库存标记并记录 UTC 增量同步游标。
3. 当本地买家购买并支付上游商品时，交付引擎自动发起 HMAC-SHA256 采购请求并把上游返回的卡密/账号直接推送至买家保险箱，全程无需人工囤货。

## 作为上游：对外暴露 HMAC 批发 API
在后台「站对站供应链 → 下游合作站 API 凭证」签发 `X-Supply-Key` 与 `HMAC Secret` 并为下游充值批发预存款后，下游站点即可调用：

### 签名算法
请求头需携带：
- `X-Supply-Key`: 下游 API Key
- `X-Supply-Timestamp`: 当前 Unix 秒级时间戳（允许 ±300 秒窗口防重放）
- `X-Supply-Signature`: `HMAC_SHA256(secret, "${timestamp}\n${METHOD}\n${pathWithQuery}\n${rawBody}")`（小写 hex）

### 1. 查询上游目录
```http
GET /api/supply/v1/catalog?category=ai-cloud
```
返回带批发折扣价与实时库存的商品目录及 `cursorUtc`。

### 2. 发起自动化批发采购
```http
POST /api/supply/v1/orders
Content-Type: application/json

{
  "downstreamOrderNo": "DOWN-20260001",
  "skuId": 3,
  "quantity": 2
}
```
扣减下游预存款并返回 `upstreamOrderNo`、`costCents` 与即时分配的 `items` 列表。
