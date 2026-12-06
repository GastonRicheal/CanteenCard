# B · 路由检查表 (Route check table)

范围：`web/app.py` 全部 15 个路由。这张表只是**读代码**的结论（Read · 嫌疑）。✗ 标的是嫌疑点，
要在 localhost 上亲手打成功以后，才能写进 `AUDIT.md`。

图例：✓ 有检查且正确 · ✗ 缺失或不对 · — 不适用

## 1. 总表

| # | 方法 + URL | 行号 | 身份从哪来 | 要求角色 | 归属检查（数据属于当前用户？） | 防 CSRF | 备注 |
|---|---|---|---|---|---|---|---|
| 1 | `GET /` | 135 | session | 无（只做跳转） | — | — | 无问题 |
| 2 | `GET/POST /login` | 147 | 无 | 无 | — | ✗ | **不限速**，失败次数没有任何限制；登录前不清空旧 session |
| 3 | `GET /logout` | 173 | session | 无 | — | ✗（用 GET 改状态） | 低危：别的站点能让用户被登出 |
| 4 | `GET /wallet` | 180 | session | student ✓ | ✓ 用 `session["user_id"]` | — | 页面上直接显示 API token |
| 5 | `POST /transfer` | 198 | session | student ✓ | ✓ 付款人取自 session | ✗ | **金额没有规则**（见 §3）；留言 XSS 归 A |
| 6 | `GET /search` | 224 | session | 任意登录用户 | — | — | SQL 注入归 A |
| 7 | `GET /api/receipt/<id>` | 243 | Bearer token **或** session | 任意登录用户 | **✗ 没有归属检查** | — | 只按 `id` 查，不看 `from_id`/`to_id` 是不是自己 |
| 8 | `GET /cashier` | 281 | session | cashier ✓ | —（收银员看全部充值，合理） | — | 无问题 |
| 9 | `POST /topup` | 294 | session | **✗ 只要求登录**：`login_required()` 没传角色 | — | ✗ | 和 #10 不一致；学生也能调 |
| 10 | `POST /api/topup` | 309 | Bearer token **或** session | cashier ✓ | — | 部分（需 JSON，见 §2） | 角色取自 token 里的声明，token 能不能伪造取决于 `JWT_SECRET` |
| 11 | `GET /admin` | 329 | session | admin ✓ | — | — | 无问题 |
| 12 | `POST /admin/users` | 336 | session | admin ✓ | — | ✗ | `role` 字段不校验取值；能删除任何 id（包括自己） |
| 13 | `POST /admin/export-info` | 351 | session | admin ✓ | — | ✗ | 命令注入归 A；没有 CSRF 时会更危险 |
| 14 | `POST /admin/log-count` | 365 | session | admin ✓ | — | ✗ | — |
| 15 | `GET /healthz` | 378 | 无 | 无 | — | — | 会把数据库错误原文返回（归 C） |

所有模板里都**没有 CSRF token**（`grep csrf web/templates` 没有结果），Flask 也没装 CSRF 扩展。

## 2. 两种身份来源各靠什么保证可信（`current_identity()`，第 107 行）

| 来源 | 保证可信靠的是 | 读代码发现的问题 |
|---|---|---|
| Flask session（cookie） | `app.secret_key = SECRET_KEY` 对 cookie 签名 | `SECRET_KEY` 是 `dev-session-key`，就写在 `docker-compose.yml` 里（这个密钥归 C，但它决定 `login_required()` 能不能被绕过） |
| Bearer JWT | `verify_jwt()`：只接受 HS256 ✓，用 `compare_digest` 比较签名 ✓ | ① `JWT_SECRET` 默认是 `supersecret`，compose 没有覆盖它 ② 令牌**没有过期时间**（`exp`），也没法吊销 ③ 角色直接相信 token 里写的，不回数据库核对，用户被删除或降级后旧 token 仍然有效 |

注意：`login_required()`（第 118 行）**只看 session**；`current_identity()` 会**先看 Bearer**。只有两个
`/api/...` 路由用的是后者。

`/api/topup` 的 CSRF：`request.get_json(silent=True)` 只在 `Content-Type: application/json` 时才解析。
跨站的普通表单设不了这个头，所以风险比普通表单低。这一点写报告时可以作为说明。

Cookie 的 `SameSite` 没有设置，浏览器各自的默认行为不同。验证 CSRF 时要说清楚用的是哪个浏览器。

## 3. `topup()` 和 `api_topup()` 对比（同一功能的两个入口）

| 检查项 | `POST /topup`（第 294 行） | `POST /api/topup`（第 309 行） |
|---|---|---|
| 必须登录 | ✓ | ✓ |
| 必须是 cashier | **✗** | ✓ |
| 金额 > 0 | ✓ | ✓ |
| 目标必须是学生卡 | ✓（`credit_card` 里查） | ✓（同一个函数） |
| 能不能给自己充 | 没有限制 | 没有限制（收银员本身不是 student，所以影响小） |

结论：两个入口检查不一致，`/topup` 少了角色检查。修复只要一行：`login_required("cashier")`。

## 4. `transfer()` 金额规则（第 198 行，"钱的规则"的起点）

代码只检查了：金额能被解析成数字、收款人存在且是学生、不是转给自己。

**没有**检查的：

- 金额 > 0
- 余额够不够（会不会变成负数）
- 金额上限 / 小数位（`NUMERIC(8,2)` 最大 999999.99，超出会报 500）
- 三条 SQL 不在同一个事务里（`autocommit = True`），中途出错会出现"扣了钱没到账"，并发请求也会互相干扰

## 5. 嫌疑清单（M2 发群用）

| 编号 | 文件 · 函数 · 行号 | 为什么可疑 | 预估严重度 |
|---|---|---|---|
| B1 | `app.py` · `topup()` · 296 | `login_required()` 没传角色，非收银员也能充值 | Critical |
| B2 | `app.py` · `transfer()` · 209–213 | 金额不检查正负，也不检查余额 | Critical / High |
| B3 | `app.py` · `api_receipt()` · 248 | 没有归属检查（IDOR），能读别人的收据和留言 | Medium |
| B4 | `app.py` · `verify_jwt()` / `JWT_SECRET` · 27, 92 | 默认密钥很弱，没有 `exp`；角色只信 token | Critical（和 C 一起定归属） |
| B5 | 所有 POST 表单 | 没有 CSRF token | Medium（admin 表单更高） |
| B6 | `app.py` · `login()` · 147 | 不限速，可以无限次猜密码；种子密码又是不加盐 MD5 | Medium |
| B7 | `app.py` · `transfer()` · 212–218 | 不是原子操作，可能出现竞态条件 | Medium（要讨论能不能稳定复现） |
| B8 | `app.py` · `admin_users()` · 340 | `role` 字段不校验取值 | Low |
| B9 | `app.py` · `logout()` · 173 | 用 GET 改状态 | Low（可以不写进表） |
