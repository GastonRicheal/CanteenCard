# A · bandit 逐条结论 + 模板审查 (bandit triage & template review)

范围：A（我的输入去了哪里 — SQL、系统命令、页面输出）。
工具只是起点：下面每一条都标出它是**真漏洞 / 误报 / 只是提醒**，真漏洞再看是不是 A 的范围。

## 1. 怎么跑

```
python3 -m venv venv && . venv/bin/activate
pip install bandit pip-audit
bandit -r web
```

在老师发布的原始版本（`git switch --detach baseline`，标签 `baseline` = 849614f）上跑。
结果和上课那张幻灯片一致：**Total issues: 8 · High 3 · Medium 2 · Low 3**。

## 2. 八条告警逐条结论

| # | 行(baseline) | 测试号 | 等级 | bandit 说什么 | 我的结论 | 范围 |
|---|---|---|---|---|---|---|
| 1 | app.py:12 | B404 | Low | 导入了 subprocess | **只是提醒**。导入本身不是漏洞，要看怎么用。 | — |
| 2 | app.py:68 | B324 | High | 用 MD5 做哈希 | **真漏洞**。密码用不加盐 MD5 存。 | C（S5） |
| 3 | app.py:232 | B608 | Medium | 字符串拼接 SQL | **真漏洞 = A1**。`search()` 把 `q` 拼进 SQL。已打通 UNION 注入，拖出全部密码哈希。 | **A** |
| 4 | app.py:359 | B602 | High | `shell=True` | **真漏洞 = A2**。`admin_export_info()` 命令注入。已打通，拿到容器 root + 数据库密码。 | **A** |
| 5 | app.py:371 | B607 | Low | 用部分路径起进程（`grep`） | **误报**。`admin_log_count()` 用的是列表写法 `["grep","-c","--",word,LOG_FILE]`，不过 shell，注入不了。 | A（判为安全） |
| 6 | app.py:371 | B603 | Low | subprocess 未用 shell=True | **误报**。同一行，和 #5 是同一处安全代码被报两次（“一处安全代码，两声 beep”）。 | A（判为安全） |
| 7 | app.py:388 | B201 | High | Flask `debug=True` | **只是提醒 / 配置问题**。启动方式。 | C |
| 8 | app.py:388 | B104 | Medium | 绑定 0.0.0.0 | **只是提醒**。监听所有网卡。 | C |

对应幻灯片的三类：
- **真漏洞 3**：#2 MD5(S5)、#3 SQL 拼接(S9)、#4 shell=True(S9)。
- **误报 2**：#5 + #6，同一行 `admin_log_count()` 的安全列表写法被报两次。
- **提醒 3**：#1 import、#7 debug、#8 0.0.0.0。

A 的范围里命中 2 个真漏洞（#3、#4），加上要说明的 2 个误报（#5、#6）。

## 3. 工具会对“自己的修复”乱叫（class 14 的点）

修完 A2 以后，在修复版上再跑 `bandit -r web`：
- B602（shell=True）消失了 —— 真漏洞修好了。
- B608（SQL 拼接）也消失了。
- 但 bandit 现在改为对我 A2 的列表写法 `["ls","-l",...]` 报 **B603 / B607**（app.py:365）。

也就是说，它现在报的两处（我修好的 `export-info` + 本来就安全的 `log-count`）**都是安全的**，但工具照样 beep。
结论写进报告：**bandit 分不清 `shell=True` 的危险拼接和安全的列表写法，两种都报；真正判断要靠人。**

## 4. pip-audit（C 负责，附在这里备查）

```
pip-audit -r web/requirements.txt
```
会报 `Flask 3.0.3` / `psycopg2-binary 2.9.9` 有已知漏洞。这是“读库不读代码”的第二个工具，归 C。

## 5. 模板审查：用户可控内容输出到页面的每一处

命令：`grep -rnE "\{\{" web/templates/`，逐个看是不是转义。Jinja2 默认开启自动转义，只有 `|safe` 会关掉。

| 模板 | 输出点 | 数据来源 | 是否转义 | 结论 |
|---|---|---|---|---|
| wallet.html:31 | `{{ t.message\|safe }}` | 用户转账留言（可控） | **✗ 被 `\|safe` 关掉** | **A3 存储型 XSS**。已修：去掉 `\|safe`。 |
| wallet.html | `{{ balance }}` `{{ t.sender }}` `{{ t.receiver }}` `{{ t.amount }}` `{{ token }}` | DB / 自己 | ✓ 默认转义 | 安全（注意：token 明文显示在页面上，是 XSS 的窃取目标，但显示本身不是注入点） |
| search.html | `{{ q }}`（回显搜索词）、`{{ u.username }}` | 用户输入 / DB | ✓ 默认转义 | 安全。反射的 `q` 会被转义，不是反射型 XSS |
| admin.html | `{{ tool_output }}` | 系统命令输出 | ✓ 默认转义 | 安全（命令输出按文本显示；真正的问题是命令注入 A2，不是这里的输出） |
| admin.html | `{{ u.username }}` `{{ u.role }}` `{{ u.balance }}` | DB | ✓ 默认转义 | 安全 |
| base.html | `{{ session.get('username') }}` `{{ session.get('role') }}` `{{ message }}`(flash) | 会话 / flash | ✓ 默认转义 | 安全 |
| login.html | `{{ error }}` | 固定文案 | ✓ 默认转义 | 安全 |
| cashier.html | `{{ t.cashier }}` `{{ t.card }}` `{{ t.amount }}` | DB | ✓ 默认转义 | 安全 |

结论：全站只有 wallet.html 第 31 行一处 `|safe`，就是唯一的 XSS 输出点（A3）。其余模板都靠 Jinja2 默认转义，安全。
