import { defineConfig } from 'vitepress';

export default defineConfig({
  title: 'PrismKey',
  description: '新一代全栈数字商品电商与自动化履约平台官方文档（v1.1.0）',
  lang: 'zh-CN',
  base: '/prismkey-release/',
  lastUpdated: true,
  cleanUrls: true,
  head: [
    ['meta', { name: 'theme-color', content: '#4f46e5' }],
  ],
  themeConfig: {
    siteTitle: 'PrismKey 文档',
    search: {
      provider: 'local',
    },
    nav: [
      { text: '10 分钟上手', link: '/guide/getting-started' },
      { text: '后台 2.0 手册', link: '/guide/admin-console' },
      { text: '部署运维', link: '/deploy/' },
      { text: '功能手册', link: '/features/delivery' },
      { text: '开放 API', link: '/api/' },
      { text: '下载 v1.1.0', link: 'https://github.com/Berg-E5/prismkey-release/releases/latest' },
    ],
    sidebar: [
      {
        text: '快速上手与简介',
        items: [
          { text: '关于 PrismKey', link: '/guide/about' },
          { text: '首次上线 10 分钟使用教程', link: '/guide/getting-started' },
          { text: 'Admin Console 2.0 后台手册', link: '/guide/admin-console' },
          { text: '架构与安全设计', link: '/guide/architecture' },
          { text: '体验演示站与一键部署 Demo', link: '/demo' },
        ],
      },
      {
        text: '部署与运维',
        items: [
          { text: '部署总览与环境要求', link: '/deploy/' },
          { text: 'Linux 一键部署脚本（推荐）', link: '/deploy/linux' },
          { text: 'Docker Compose 部署', link: '/deploy/docker' },
          { text: '环境变量、升级备份与 FAQ', link: '/deploy/faq' },
        ],
      },
      {
        text: '核心功能手册',
        items: [
          { text: '5 合 1 数字交付引擎与 2FA 保险箱', link: '/features/delivery' },
          { text: '9 通道支付、容灾池与回调审计台', link: '/features/payments' },
          { text: '营销、VIP 专属价与批发阶梯价', link: '/features/marketing' },
          { text: '分销商独立子站与 T+N 结算', link: '/features/reseller' },
          { text: '站对站双向供应链对接', link: '/features/supply' },
          { text: 'Telegram 售货机器人与消息群发', link: '/features/telegram' },
        ],
      },
      {
        text: 'API 与集成',
        items: [
          { text: 'RBAC API Token 与开放接口', link: '/api/' },
        ],
      },
    ],
    socialLinks: [
      { icon: 'github', link: 'https://github.com/Berg-E5/prismkey-release' },
    ],
    footer: {
      message: 'PrismKey v1.1.0 — Next-Generation Digital Commerce & Automated Vault Platform',
      copyright: 'Copyright © 2026 PrismKey',
    },
    outline: {
      label: '本页目录',
      level: [2, 3],
    },
    docFooter: {
      prev: '上一页',
      next: '下一页',
    },
  },
});
