# RBAC API Token 与开放接口

PrismKey 的全部 `/api/admin/*` 接口均同时支持 **管理员 Cookie 会话** 与 **子账号 API Token (`Authorization: Bearer pk_live_...`)** 双模鉴权，并由自动化守卫测试强制保证 100% 路由覆盖。

## 签发带 IP 白名单的 API Token
1. 进入管理后台「RBAC 与令牌」。
2. 为 ERP / 监控 / 自动化脚本签发新 Token，配置：
   - **权限作用域（Scopes）**：例如仅授予 `overview:read, orders:read`（只读审计），或 `orders:read, orders:fulfill, inventory:write`（自动履约）。
   - **IP / CIDR 白名单**：支持精确 IP（`1.2.3.4`）、前缀通配（`192.168.1.*`）与 IPv4 CIDR（`10.50.0.0/24`）。
3. Token 明文采用 SHA-256 哈希落盘，签发后仅展示一次；支持随时**一键轮换**（旧令牌立即作废）或吊销。

## 调用示例

```bash
# 获取近 30 天毛利财务概览与 4 阶段转化漏斗
curl -H "Authorization: Bearer pk_live_YOUR_TOKEN" \
  https://shop.example.com/api/admin/overview?range=30d

# 查询待人工履约订单
curl -H "Authorization: Bearer pk_live_YOUR_TOKEN" \
  "https://shop.example.com/api/admin/orders?status=MANUAL_PENDING"

# 批量加密导入卡密并指定批次号
curl -X POST https://shop.example.com/api/admin/inventory \
  -H "Authorization: Bearer pk_live_YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"skuId":3,"batchNo":"BATCH-API-001","rawLines":"KEY-AAAA-1111\nKEY-BBBB-2222"}'
```
