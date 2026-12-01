# Testing Guide

This repository already had validation notes spread across [README.md](README.md), [SKILL.md](SKILL.md), and [Agents.md](Agents.md), but it did not have one dedicated test workflow document.

This file is the canonical checklist for validating the renderer end to end.

## Local vs CI

Use 2 different standards for validation:

- local validation should aim to catch functional problems quickly, even if the checks are only partial
- CI validation only needs scripted renderer DSL logic checks; it does not need browser style correctness or DOM-structure correctness

Practical rule:

- local: run `calcit`, snapshot-based renderer checks, and partial browser smoke checks
- CI: run the snapshot-based renderer DSL script only

## Latest Verified Run

2026-12-01：Calcit / procs 0.53.0 本地候选，389 个定义、完整 strict、8 项 Calcit 测试、频道缓存与存档模型恢复回归及构建通过。隔离回环 Relay 使用合成频道执行混合布局与 MathML 的四阶段快照验收，浏览器显示 MathML 且无页面异常。本轮未验证 Library 持久化操作或真实用户数据。

2026-11-01：本地官方 Calcit / procs **0.32.1**，正常 strict Caps 安装 Alerts **0.11.0**、Reel **0.7.0**、UI **0.9.0**、Respo **0.17.1**、JS FFI **0.2.9**；不是本地候选模块图。

- 323/323 all-defs、112/112 公开定义、完整 strict diagnostics 为空、deprecated-call 0，JS/Vite 构建、immutable、toolchain 与原频道缓存/名义 hydration/workspace 回归通过；无断言或类型门禁豁免。Vite 原大 chunk 提示保留。
- 使用全新回环来源与专用合成频道；原 `test/ci-renderer-dsl.sh` 的四阶段 snapshot / MathML 和频道缓存回归通过，status / help components / skill workflow 协议正常。
- 实际页面显示 MathML、Markdown、图表 canvas、Mermaid SVG；History 能选择 patch 明细，Tips 打开关闭正常。
- Save 仅创建一条本轮合成报告；Library 显示 1 个报告与 current workspace，加载显示 loaded，切回显示 workspace 且报告数不增加。报告通过测试专用频道链接落在独立临时目录，不读取已有报告，不改 HOME 或 relay 服务代码。
- patch 标题后实际刷新仍恢复中文/emoji 标题与混合布局；replace 替换 Markdown 内容正常。浏览器本轮 warn/error 为空。不包含坏存档、剪贴板、真实数据或生产部署验收。
- 本地完整验收不代替精确 Linux PR CI，远端结果以 PR 为准；业务应用不合并或部署。

### Previous run (2026-10-23)

2026-10-23：正式 Calcit CLI / procs 0.30.1，PR #6 的源码提交 `51a29b7`。

- Linux CI `39925754212`：6 个正式模块、all-defs 319 项（failed/blocked/cascaded 均为 0）、公开定义 108/108、完整 strict passed 且 diagnostics 为空、deprecated-call 0，原 channel-cache smoke 及名义布局/频道/workspace 恢复通过。
- 同次 dist artifact `12489596349`，解压前核对 SHA256 `6c73c5863b829b5214d828db1c767cd6f270d5d83778a04d4278b919d61e1f44`。原 HTML 在 `127.0.0.1:14900` 运行，relay 仅监听 `127.0.0.1:19132`，专用合成频道 `formal031-edn-20261023-stage231`。
- 原 `test/snapshot-smoke.sh` 四阶段通过，使用已安装的 relay 并显式覆盖地址/频道。实际页面显示 MathML 公式、Markdown、Mermaid SVG 和图表；History 显示请求记录；patch 标题后刷新仍恢复更新后的混合布局，公式单独刷新也恢复。
- 此轮未执行 Save/Library 和坏存档验收，等待各自限定授权；不沿用其他项目权限，不将历史 alpha 验收计为本轮正式版证据。不运行本地 Caps 或用旧 CLI 编译正式依赖图；本轮不合并或部署。

### Previous run (2026-10-21)

2026-10-21（Asia/Shanghai；UTC 为 2026-10-20）：0.30.1-alpha.5 候选使用独立回环 preview/relay 和全新合成频道。

- 完整 strict、公开定义检查、原 DSL snapshot 与频道缓存回归通过；派生布局在 EDN 往返后必须从 DSL 重建名义 Enum，这一真实刷新故障已纳入原缓存脚本，覆盖 hydration、频道恢复和 workspace 恢复。
- 浏览器观察 Markdown、Mermaid SVG、图表和 MathML；实际 History、刷新恢复、patch 后再次刷新通过。Save 仅生成一条合成报告，Library 加载和切回 current workspace 成功，未访问已有业务频道或删除报告。
- 首次命令误用系统 Node 20；切换规定 Node 24 后原完整脚本通过，不将环境误用计为项目回归。旧故障日志曾在当前页保留，不宣称所有历史 console 日志为空。
- 原 Vite 大 chunk 提示保留。本地构建和回环验收不等同生产 COS 上传或部署；Linux CI 结果以 PR 为准。

### Previous run (2026-10-02)

2026-10-02：Calcit 0.27.0 迁移后，以本地 Vite 页面和 `ws://127.0.0.1:9117` relay 的专用测试频道验证。

- 五个项目 namespace 共 106 个定义通过严格公开检查，`calcit --check-only` 通过。
- 使用生产 `VITE_BASE_URL` 的 `yarn build` 通过，入口中的资源 URL 指向 COS；`js-out/`、`dist/` 不提交。
- 原有 `test/ci-renderer-dsl.sh` 通过：混合布局／MathML snapshot、子树 snapshot、频道缓存恢复。
- 浏览器验证 Mermaid SVG、MathML、图表 canvas，以及 Save、Library 加载、current workspace 恢复、patch／replace 更新。
- `status`、`help components`、`skill workflow` 返回正常。报告仅保存到专用测试频道，不使用已有业务频道。
- 仍有 ECharts 初始化尺寸警告和 Vite 大 chunk 提示；构建通过不等于零警告，也不代表已执行生产 COS 上传。

### Previous run (2026-05-30)

Validated against a local Vite page and a relay listening on `ws://127.0.0.1:9100`.

Observed results:

- `calcit` succeeded
- `edn-relay status/help/skill --channel genui` all returned expected payloads
- mixed dashboard case rendered markdown, Mermaid, and chart content successfully
- `:layout`, `:node`, `:patch`, and `:replace` all returned successful acks
- `Save` created `.cirru` files under `~/.config/ed-relay/genui/`
- `Library` showed persisted reports plus one local `current workspace` snapshot entry
- switching from a saved report back to `current workspace` restored the local preview state
- MathML block rendering succeeded for the quadratic-formula case

Known non-blocking observations from that run:

- ECharts logged one initial size warning before the container settled
- the active `genui` channel had more than one receiver, so relay logged duplicate-ack warnings
- browser tooling reported one accessibility issue about a form field without an id or name attribute

When validating newly added renderer request handlers, prefer a fresh page or a dedicated channel such as `snapshot-e2e`; older receiver tabs can keep stale HMR closures and reply with outdated request behavior.

## Scope

The validation flow is split into 3 layers:

1. Renderer build validation
2. Relay CLI capability validation
3. Browser UI and interaction validation

Run them in this order so failures stay easy to localize.

## 1. Prerequisites

Renderer workspace:

```bash
calcit
yarn vite --host 127.0.0.1 --port 3010
```

Relay workspace:

```bash
cd /Users/chenyong/repo/worktools/cirru_edn_relay
cargo run -- serve --bind 127.0.0.1:9100
```

Browser:

```bash
chrome-devtools status
chrome-devtools start --headless false
chrome-devtools new_page 'http://127.0.0.1:3010?channel=genui&server=ws://127.0.0.1:9100'
```

Expected readiness signals:

- `calcit` succeeds
- Vite serves the page on `127.0.0.1:3010`
- relay is listening on `127.0.0.1:9100`
- browser page shows channel `genui`
- browser console has no fatal initialization error

## 2. Renderer Build Validation

Use this as the narrowest pre-flight check after any Calcit change.

```bash
calcit
```

Use this before browser checks when dependencies or bundling-related code changed.

```bash
yarn build
```

Expected result:

- build succeeds
- generated `js-out/` files update cleanly and remain ignored by Git
- existing warnings may be recorded separately, but new failures must be treated as regressions

## 3. Relay CLI Validation

These checks verify that the renderer is reachable and that protocol-facing commands still work.

### 3.1 Status

```bash
cd /Users/chenyong/repo/worktools/cirru_edn_relay
cargo run -- status --server ws://127.0.0.1:9100 --channel genui
```

Expected result:

- returns renderer name `edn-renderer`
- includes page URL
- includes commands such as `send`, `help`, `skill`, `status`, `open`

### 3.2 Help and Skill

```bash
cd /Users/chenyong/repo/worktools/cirru_edn_relay
cargo run -- help --server ws://127.0.0.1:9100 --channel genui
cargo run -- help --server ws://127.0.0.1:9100 --channel genui components
cargo run -- skill --server ws://127.0.0.1:9100 --channel genui workflow
```

Expected result:

- `help` returns a short overview by default
- topic queries return narrowed content instead of the whole manual
- `skill workflow` returns the intended workflow summary

### 3.3 Send Layout Payloads

Simple smoke payload:

```bash
cd /Users/chenyong/repo/worktools/cirru_edn_relay
cargo run -- send --server ws://127.0.0.1:9100 --channel genui '
{}
  :type |card
  :text "|CLI Demo"
  :children $ []
    {} (:type |badge) (:text |preview)
    {} (:type |text) (:text "|Hello from CLI")
'
```

Expected result:

- relay prints an `ack` with `:status :ok`
- payload includes a `:layout_id`
- browser preview updates immediately

## 4. Browser UI Basic Validation

Once the page is open, validate the visible browser workflow.

This layer is intentionally functional rather than visual. The goal is to catch broken behavior, not to assert exact styling or DOM structure.

### 4.1 Top bar and preview

Check these items:

- channel badge shows the selected channel
- relay badge becomes `ready`
- preview area switches from waiting state to rendered layout after a send
- `History` count increases when frames arrive

### 4.2 History drawer

Check these items:

- clicking `History` opens the drawer
- left list shows recent relay frames
- selecting one entry updates the detail panel
- raw relay frame text is visible in the detail textarea

### 4.3 Library drawer

Check these items:

- `Save` is enabled when a valid layout is loaded
- clicking `Save` persists an entry for the current channel
- clicking `Library` opens the saved report list
- the drawer shows one local `current workspace` snapshot entry when a workspace layout exists
- clicking a saved report switches the preview to that saved layout
- clicking `current workspace` switches the preview back to the local workspace snapshot
- `current workspace` is only a local item and must not increase the saved report count

## 5. Layout Editing Validation

These checks verify the request-response editing flow after a non-trivial layout has already been loaded.

### 5.1 Summary tree

```bash
cd /Users/chenyong/repo/worktools/cirru_edn_relay
cargo run -- send --server ws://127.0.0.1:9100 --channel genui '
{}
  :op :layout
'
```

Expected result:

- returns `:kind :layout`
- includes `:summary`
- summary nodes contain `:path`, `:type`, and `:child-count`

### 5.1b Stable snapshot tree

Use this for most scripted CLI checks. It intentionally returns a trimmed tree rather than the full DSL.

```bash
cd /Users/chenyong/repo/worktools/cirru_edn_relay
cargo run -- send --server ws://127.0.0.1:9100 --channel genui '
{}
  :op :snapshot
'
```

Expected result:

- returns `:kind :snapshot`
- includes `:tree`
- tree only contains stable summary fields such as `:path`, `:type`, `:child-count`, and a small set of node-specific metadata
- scripts can grep this payload without depending on the full layout DSL or browser DOM

### 5.2 Read one node

```bash
cd /Users/chenyong/repo/worktools/cirru_edn_relay
cargo run -- send --server ws://127.0.0.1:9100 --channel genui '
{}
  :op :node
  :path |1
'
```

Expected result:

- returns `:kind :node`
- includes `:dsl`, `:source`, and `:summary`

### 5.3 Patch one node

```bash
cd /Users/chenyong/repo/worktools/cirru_edn_relay
cargo run -- send --server ws://127.0.0.1:9100 --channel genui '
{}
  :op :patch
  :path |1
  :changes $ {}
    :text |Updated title
'
```

Expected result:

- returns `:kind :patch`
- preview updates without resending the whole layout
- history records the patch request and ack

### 5.4 Replace one node

```bash
cd /Users/chenyong/repo/worktools/cirru_edn_relay
cargo run -- send --server ws://127.0.0.1:9100 --channel genui '
{}
  :op :replace
  :path |1.2
  :node $ {}
    :type |markdown
    :text "|## Replaced\n- alpha\n- beta"
'
```

Expected result:

- returns `:kind :replace`
- browser preview updates in place
- response includes the updated node summary

## 6. Complex Scenario Cases

Use these payloads when validating richer renderer capabilities after substantial changes.

### 6.1 Mixed dashboard case

```bash
cd /Users/chenyong/repo/worktools/cirru_edn_relay
cargo run -- send --server ws://127.0.0.1:9100 --channel genui '
{}
  :type |column
  :children $ []
    {} (:type |card) (:text "|Weekly Report")
      :children $ []
        {} (:type |text) (:text "|System health summary")
        {} (:type |badge) (:text |healthy)
        {} (:type |divider)
        {} (:type |markdown) (:text "|## Notes\n- renderer ok\n- relay ok\n> investigate warnings later")
    {} (:type |row)
      :children $ []
        {} (:type |chart) (:kind |line) (:title "|Traffic")
          :series $ []
            {} (:label |Mon) (:value 120)
            {} (:label |Tue) (:value 132)
            {} (:label |Wed) (:value 148)
        {} (:type |mermaid) (:text "|flowchart LR\n  CLI --> Relay\n  Relay --> Renderer\n  Renderer --> Browser")
'
```

Verify:

- markdown block renders headings, bullets, and quote text
- chart renders without console failures
- Mermaid block renders to SVG instead of staying on placeholder text

### 6.2 Math case

```bash
cd /Users/chenyong/repo/worktools/cirru_edn_relay
cargo run -- send --server ws://127.0.0.1:9100 --channel genui '
{}
  :type |math
  :display |block
  :expr $ [] |mfrac
    [] |mrow
      [] |mo |−
      [] |mi |b
      [] |mo |±
      [] |msqrt
        [] |mrow
          [] |msup
            [] |mi |b
            [] |mn |2
          [] |mo |−
          [] |mn |4
          [] |mi |a
          [] |mi |c
    [] |mrow
      [] |mn |2
      [] |mi |a
'
```

Verify:

- browser shows rendered MathML output
- no validation error banner appears
- relay ack stays successful

## 7. Failure Triage

Use this mapping when a validation step fails:

- `calcit` fails: fix renderer snapshot or Calcit syntax first
- `status/help/skill/send` fails before ack: inspect relay server and selected channel
- browser page stays in waiting state: inspect page URL channel and websocket target
- Mermaid or chart renders fail while ack succeeds: inspect browser console and DOM output
- library flow is wrong but send flow is correct: inspect `__relay_store__` request path and drawer state

## 8. Minimum Regression Set

For small changes, run at least this subset:

1. `calcit`
2. `cargo run -- status --server ws://127.0.0.1:9100 --channel genui`
3. one `send` smoke payload
4. one browser snapshot check

For state-management or drawer changes, also include:

1. `Save`
2. `Library`
3. workspace snapshot switching
4. one `:patch` request

## 9. Test Directory Layout

The repository keeps partial automation assets under [test/README.md](test/README.md).

- prefer renderer-side `:snapshot` checks for scripted CLI validation
- keep bash orchestration under `test/*.sh`
- keep reusable Cirru payloads under `test/cases/`
- keep browser automation partial and pragmatic; use `chrome-devtools` for stable checks such as page open, top-bar text, drawer text, and saved-report switching

## 10. Recommended Commands

Local functional smoke:

```bash
calcit
bash test/snapshot-smoke.sh
PAGE_URL='http://127.0.0.1:3013/?channel=genui&server=ws://127.0.0.1:9100' bash test/ui-basic-smoke.sh
PAGE_URL='http://127.0.0.1:3013/?channel=library-e2e&server=ws://127.0.0.1:9100' bash test/library-smoke.sh
```

CI renderer DSL validation:

```bash
calcit
bash test/ci-renderer-dsl.sh
```

That CI entrypoint currently covers:

- snapshot-based renderer DSL checks
- pure renderer-state regression for channel cache restore on switch-away and switch-back
