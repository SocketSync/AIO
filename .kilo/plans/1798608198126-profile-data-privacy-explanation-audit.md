# Plan: Add Profile Data Privacy Explanation (AIO-239) — Read-Only Audit Report

**Ticket:** Add profile data privacy explanation (what data is stored, what is processed by AI, how account data is managed)
**Scope:** Flutter (Mobile) + HTML (Web/Desktop) — Dual-Platform Parity
**Mode:** Read-only Plan (no source edits, no git mutations)

---

## 1. Git 状态检查结果

| 检查项 | 结果 |
|---|---|
| 当前分支 | `aio-239-add-profile-data-privacy-explanation`（当前分支，带 `*` 标记）— 与 Ticket 对应的 Jira 分支 ✅ |
| 是否落后于 origin/main | 否。`git rev-list --left-right --count origin/main...HEAD` = `0	0`（不领先、不落后）→ 已与本地缓存的 origin/main 对齐 |
| 权限受限说明 | 环境拦截了 `git fetch origin`（`git *` 模式被拒），故 ahead/behind 反映的是**本地缓存的 origin/main**，并非全新抓取。建议 Act 阶段由实现 agent 先自行 `git fetch origin` 再核对，若落后则按需同步（不自动合并/变基） |
| 工作树 | 未修改任何文件（本阶段严格只读） |

---

## 2. 双端现状对照表

| 对照项 | Flutter (Mobile) | HTML (Web/Desktop) |
|---|---|---|
| **Profile 入口文件** | `lib/screens/profile_screen.dart`（“Profile & Account”，折叠面板分组） | `profile.html`（折叠面板分组） |
| **现有 Privacy Policy 入口** | 已有：`Navigator.pushNamed('/privacy-policy')` → `lib/screens/privacy_policy_screen.dart`（AIO-240，Last Updated 2026-12-29） | 已有：`<a href="privacy_policy.html">` → `privacy_policy.html`（及 `public/privacy_policy.html` 副本） |
| **UI 风格/惯例** | Light/Dark theme；折叠卡片 (`AccordionGroupCard`)；独立页面路由 `/privacy-policy`；删除确认用 Modal (`DangerZoneModal`)；独立登出按钮 | Light/Dark (`darkMode: class` tailwind)；折叠面板；独立 HTML 页面；删除确认用 Modal；独立登出按钮 |
| **Supabase 存储表** | `public.profiles`、`public.transactions`、`public.savings_goals`；Storage bucket `avatars`（`lib/services/database_service.dart`、`lib/providers/profile_provider.dart`） | `public.profiles`、`public.transactions`（含 `receipt_items` JSONB）；Supabase Auth `user_metadata`；前端同步到 Supabase |
| **本地缓存** | `SharedPreferences`：`profile_theme_preference`、`profile_ai_insights`、`profile_overspending_alerts`；头像 `avatarUrl`/`avatarBytes` | `localStorage`：`finwise_user_*`、`finwise_transactions_*`、`finwise_session`、`finwise_user_accounts`；`sessionStorage` |
| **实际存储字段** | id, email, displayName, username, bio, phone, occupation, avatarUrl, currency, monthlyBudget, themePreference, aiInsightsEnabled, overspendingAlertsEnabled | 同等：姓名、邮箱、电话、职业、货币、预算、储蓄目标、头像、提供者、会话 |
| **AI API 实际调用** | 非前端直连。`lib/services/ai_purchase_insights_service.dart` POST `{recentTransactions:[{amount,category,merchant,date}], currency}` → `/api/ai-purchase-insights` | `dashboard.html`/`transactions.html` fetch `/api/scan-receipt`（上传收据图片）；`insights.html` fetch `/api/ai-chat` |
| **AI 供应商与传输内容** | 经由后端 `api/`：Gemini (`generativelanguage.googleapis.com ... generateContent`) + OpenAI (`api.openai.com/v1/chat/completions`)。传输：近期交易明细（金额/类别/商家/日期）+ 货币；收据图片；聊天消息。**均为用户主动触发**（查看洞察/扫票/对话） | 同上，通过后端 API，非前端直连；`lib/`（Flutter）与 HTML profile 页面本身无 gemini/openai 直连 |
| **Edit Profile** | ✅ 已实现：`_save` → `auth.updateUserProfile` → `DatabaseService.updateFullUserProfile`（profiles 表 + SharedPreferences） | ✅ 已实现：`saveAllProfileChanges` → localStorage + Supabase `profiles` upsert + `auth.updateUser` |
| **JSON / CSV 导出** | JSON ✅（`ProfileExportService.downloadProfileData` → `file_saver` `.json`）。CSV ❌（无个人资料 CSV 导出） | JSON ✅（`exportUserData` → Blob `.json`）。CSV ❌（CSV 仅在 `summary.html` 交易报表，非个人资料导出） |
| **Sign Out** | ✅ 已实现：`AuthService.signOut` → supabase `auth.signOut` + 清缓存 → `/login` | ✅ 已实现：`confirmSignOut` → supabase `auth.signOut` + localStorage/sessionStorage 清除 → `login.html?logout=true` |
| **Delete Account** | ✅ **真删除**（非假按钮）：`AuthService.deleteAccount` → RPC `delete_user_account`；失败回退直接删除 `transactions`/`savings_goals`/`profiles`；删 `finwise_ai_insight_history_${id}` 偏好；再 `signOut`。Demo 账号受限 | ✅ **真删除**：`executePermanentProfileDeletion` → RPC + 回退直接 RLS 删除三表；清 localStorage + `sessionStorage.clear()` → `login.html?deleted=true`。需输入 `DELETE` 确认；Demo 受限 |

**双端不一致/尚未实现（文案不能承诺）：**
- CSV 个人资料导出：双端均未实现（仅 JSON 个人资料导出；CSV 只存在于 `summary.html` 交易报表）。
- 删除账号为真删除且不可逆，但 Demo 共享账号受限（编辑/删除被禁止）。
- 现有隐私政策未披露 AI 处理（Gemini/OpenAI），需补章节。

---

## 3. 文案风险与核对结论

**可以直接写入双端文案：**
- 存储的数据：账号信息（邮箱/姓名/用户名/电话/职业/头像）、财务记录（交易、金额、类别、币种、预算、储蓄目标）、偏好（主题、AI 洞察开关、超支提醒开关）、会话/技术数据（本地缓存的会话 Token 与偏好）。
- 存储位置：Supabase PostgreSQL（加密传输 HTTPS/TLS、行级安全 RLS）、Storage `avatars` 桶；本地 `SharedPreferences` / `localStorage` / `sessionStorage`。
- 不将个人数据或财务记录出售/出租/交易给广告商或第三方数据经纪。
- 账户管理：可编辑个人资料、导出 JSON、登出、真删除账号（连带云端数据与本地缓存，不可逆；Demo 账号受限）。

**必须调整 / 暂不写（防止虚假承诺）：**
- ❌ **不可写“不使用 AI”**：实确调用 Gemini 与 OpenAI（经由后端 `/api/`，非前端直连），处理收据图片、近期交易明细、聊天消息，均为用户主动触发。文案应在“AI 处理”一节如实说明。
- ❌ **不可承诺 CSV 个人资料导出**：双端仅实现 JSON 导出；CSV 仅存在于 `summary.html` 交易报表，不属个人资料导出。
- ⚠️ 删除账号为真删除且不可逆，但 Demo 共享账号受限，文案应注明。
- 现有 `privacy_policy_*` 已有第 4 条“第三方服务”（Supabase/Google Fonts/Google OAuth），建议新增 AI 供应商条目（Gemini/OpenAI），并与隐私说明互相衔接。

---

## 4. 最小改动 Plan 建议（Act 阶段）

**需修改的精确文件清单：**

Flutter：
- `lib/screens/profile_screen.dart` — 在 DATA & SECURITY 组或新增独立条目，增加“账户数据隐私说明”入口（跳转子页面）。
- `lib/screens/privacy_policy_screen.dart` — 新增 AI 处理章节（Gemini/OpenAI、用户主动触发、传输内容），并与隐私说明互相链接。
- （可选）新增 `lib/screens/data_privacy_screen.dart` 作为隐私说明子页面；或在 `lib/widgets/profile/data_privacy_section.dart` 追加说明条目。

HTML：
- `profile.html` — 在 Account Actions 组下增加“账户数据隐私说明”链接（指向 `privacy_policy.html` 的 AI 章节锚点，或新增子页面）。
- `privacy_policy.html` 及 `public/privacy_policy.html`（保持两份一致）— 新增 AI 处理章节。
- `css/finwise-theme.css` / 行内 `<style>` — 如需新增卡片样式。

**推荐 UI 形态：**
- Flutter：折叠卡片内新增一行“账户数据隐私说明”，点击跳转独立子页面 `DataPrivacyScreen`（与现有 Privacy Policy 页面风格一致）；Privacy Policy 页面新增 AI 章节并互相链接。
- HTML：在 profile.html Account Actions 组下新增一条“账户数据隐私说明”链接，指向 `privacy_policy.html#ai-processing` 锚点（以现有 Privacy Policy 作为文案单一真来源，避免双端重复维护）。

**完成后需跑的最小验证命令：**
- Flutter：`flutter analyze`（或 `dart analyze lib/`）；Web 端可用 `flutter build web` 做语法检查。
- Web（HTML）：浏览器 DevTools Console 检查 `profile.html` 隐私说明链接跳转、`privacy_policy.html` AI 章节渲染；确认本地存储读取无跨域/CSP 报错。

**Stop Gate 提醒：** 本阶段仅排查，未修改/创建/删除任何文件，未执行 `git commit`/`git push`/`git checkout -b`/`git switch -c`/`git merge`/`git rebase`。
