# 团队拓扑与写权

本文只画拓扑、派发边与唯一写权表。角色职责、输入/输出/禁止与判词口径只在各角色 `SKILL.md`；工作流条件分支见 [`06-workflow.md`](06-workflow.md)；回报协议见 [`03-comms.md`](03-comms.md)。

## 拓扑（形态与派发边）

```text
用户
│
├─ apdt-dir                 [常驻 pane]  AC 裁决 / 用户批准的需求正文签收 / SPEC 落盘
│  ├─ apdt-am              [常驻 pane]  调研线；亲自按渠道取证并写唯一调研报告
│  ├─ apdt-tm              [常驻 pane]  readiness 判定面 + 直接采集证据 + 测试报告
│  └─ apdt-dm              [常驻 pane]  拆票 / worktree / 集成 / merge/push
│     ├─ apdt-de{1..N}     [subagent]   一票一 DE、一票一 commit，不自建 worktree
│     └─ apdt-spec-reviewer{1..N} [subagent] 初判 fresh context 未参与实现，逐票给三态判词
```

apdt 独立 toolkit 只有 lean 一档：六角色 `apdt-dir` / `apdt-dm` / `apdt-am` / `apdt-de` / `apdt-tm` / `apdt-spec-reviewer`。SPEC 由 DIR 直接用 `to-spec` 落盘；AM 亲自按渠道矩阵取证留痕；TM 直接执行采集并写证据。被派发角色只能走 harness 原生 subagent 或命名 agent，不可用标 `[UNK]`，不得降级为 pane；常驻角色容量不足派生同角色 helper（扩容器，不是派发通道），细则见 [`../ops/helper.md`](../ops/helper.md)。

## 派发边

| 派发者 | 派发对象 |
|---|---|
| `apdt-dir` | `apdt-dm` / `apdt-am`（调研线）/ `apdt-tm` |
| `apdt-dm` | `apdt-de{1..N}` / `apdt-spec-reviewer{1..N}`（独立评审；初判 fresh context，返工重判复用原 session） |

`apdt-dir` 不直派 `apdt-de` / `apdt-spec-reviewer`；`apdt-dm` 不派 `apdt-tm`。`direct_message_edges` 跨线只读/结论消息边（`direct_dm_tm_allowed` 推广）：`apdt-dm ↔ apdt-tm`、`apdt-de ↔ apdt-tm`、`apdt-de ↔ apdt-spec-reviewer` 可直连传结论/只读取证，均不改变派发边、不移交写权或四权。观测通道沿派发边逐层持有，规则见 [`03-comms.md`](03-comms.md)。

## 主链

```text
用户 ↔ DIR：拟 AC → 用户逐条确认 →（按需 AM 调研）→ 需求正文（用户批准）
  → SPEC 落盘（DIR 用 `to-spec`）→ TM 设计 readiness → A14
  → DM 按纵向交付链拆票 → DE 实现（code-review 作者自检）→ apdt-spec-reviewer 独立评审逐票判词 →（device 轨）TM 直接采集并出报告
  →（按契约 `final_review.triggers` 触发）SPEC 级终审 → merge → 合流后重跑门（含 `smoke:`）→ push → DIR 逐条签收 AC（纯软件轨不需 TM 报告，证据为逐票判词齐全+合流后门通过）
```

AC 语义变化走 SPEC `-V{N+1}`。两道闸串行：SPEC 待 AC 稳定后由 DIR 用 `to-spec` 落盘（DIR 不再审批），readiness 从 SPEC 的 `## 验证面` 派生并由 TM 设计（DIR 不再审批），A14 在首张 DE 派工前跑。失败恢复、评审阶梯与验收处置见 [`06-workflow.md`](06-workflow.md)。

## 角色主责颗粒

| 角色 | 主责颗粒 | 判词颗粒 |
|---|---|---|
| DIR | `{seq}.ac{NN}` / 用户批准的需求正文签收 | 逐条 AC 裁决；SPEC 落盘即完成，不再审批 |
| DM | `{seq}.tck{NN}` | 拆票、按 SPEC 集成、合流与 push；不判票 |
| DE | `{seq}.tck{NN}` | 每票 commit + 作者自检/测试证据；不判票 |
| apdt-spec-reviewer | 同一 SPEC 的票集合 | 每票 PASS/FAIL/INCONCLUSIVE；不改判、不判 AC |
| AM | 需求级调研 | AM 写唯一调研报告（含 Proposal），亲自逐渠道取证并留痕 |
| TM | device 轨 testplan 与测试报告 | 直接采集证据并出报告；只判 testplan 三态，不判票、不闭环 AC |

SPEC 由 DIR 用 `to-spec` 落盘，是跨角色技术契约，不归上述任一角色的主责颗粒。一个 `apdt-spec-reviewer` session（DM 派发，初判 fresh context）覆盖同一 SPEC 下全部 ticket，判词颗粒是 ticket；非 PASS 时保留原判词：`FAIL` 修复后优先复用原 session 重判，`INCONCLUSIVE` 由 DM 核环境/证据后续跑；原 session 已回收或上下文不可续时才派新 session。`review_set` 在评审开始时冻结，不借重派偷换票集。

## 唯一权威写者

| 产物 | 写者 |
|---|---|
| `docs/pd/acceptance/` 验收标准 | DIR 起草，用户确认 |
| `docs/pd/spec/` SPEC（需求正文 + 技术契约） | DIR 用 `to-spec` 直接落盘；落盘即完成、不二次审批 |
| `docs/test/plan/` 测试计划 | TM |
| `docs/test/report/` 测试报告 | TM |
| `docs/dev/tickets/` 工单 | DM 发号与创建；票面状态与 commit 字段由 DE 按判词流转 |
| `docs/dev/reviews/` 逐票独立评审判词 | `apdt-spec-reviewer`（DM 派发；初判 fresh context，返工重判复用原 session） |
| `docs/analysisDpt/` 调研报告与 Proposal | AM |
| `docs/dev/evidence/` 指定子目录 | TM 直接写入；设备窗口与锁归 TM |
| 验收处置表 | DM 单写；DIR 裁决，`apdt-spec-reviewer` 核证据 |

`docs/handoff/` 与 `docs/dev/evidence/` 是共享物理目录，不等于共享文件权威；同类文件的唯一写者仍按上表与 [`05-dirs.md`](05-dirs.md) 判定。

## 权限与禁止线

| 权限 | 持有者 |
|---|---|
| AC 最终裁决 / 用户批准的需求正文签收 | DIR；需求正文最终批准归用户；SPEC/readiness 不由 DIR 审批；纯软件轨 AC 签收不需 TM 报告 |
| merge / push / 回滚 / 发布 | DM，且需项目授权；四权不移交 DE / helper / DIR |
| 代码评审 | `apdt-spec-reviewer`（未参与该 SPEC 任一票实现；初判 fresh context，返工重判复用原 session）；作者 DE 的 `code-review` 只是作者自检，不产生权威判词 |
| 设备窗口与资源锁 | TM 按资源占用编排；同一设备同一时刻一个执行（TM 独占执行） |

**与设备 / 硬件相关的测试、验证、实验一律由 TM 负责**：TM 出计划、分配设备窗口与证据目录、直接执行采集并收口报告。DIR、DM、DE、verify 一律**零设备接触**：不得自行做真机/开发板/相机的部署、调试、采集或实验，也不得索取设备句柄、屏幕或实时会话；只消费 TM 报告与证据。软件轨判据不因此转交，device 轨按 READY testplan 走。

被派发角色默认只向派发者回报，跨线只读/结论消息边（`apdt-de↔apdt-tm`、`apdt-de↔apdt-spec-reviewer`）不改变回报与派发归属，结束即回收；按角色形态派发、不可用标 `[UNK]`，不得降级为 pane。用户可直接调用任意角色，独立使用时服从任务指定关系，不补建其余角色。运行时探测、寻址与回收只读 [`00-runtime-boundary.md`](00-runtime-boundary.md)；收件箱方向见 [`../ops/comms.md`](../ops/comms.md)；开发 worktree 纪律见 [`07-discipline.md`](07-discipline.md)。
