# apdt 快速上手

单档 Lean 薄路径（6 角色：DIR / DM / AM / DE / TM / apdt-spec-reviewer）：定义 → 实施 → 评审交付。SPEC 由 DIR 用 `to-spec` 直接落盘；调研由 AM 亲自按渠道矩阵取证；TM 直接执行采集并出报告。调研、issue、handoff、board 按需启用。档位见 [`README.md`](README.md)；工作流正典见 [`apdt-dir/team/06-workflow.md`](apdt-dir/team/06-workflow.md)。

## 1. 装

```bash
npm install -g billion-context --prefix=~/.local
bash apdt-dir/scripts/init-project.sh <项目根>                  # 建骨架并装 6 角色技能
bash apdt-dir/scripts/install-skills.sh <项目根>                # 只装 6 角色技能到项目
bash apdt-dir/scripts/init-project.sh <项目根> --skip-skills    # 只建目录，稍后再装
bash apdt-dir/scripts/install-skills.sh --user --harness all    # 可选：用户级发现根
bash apdt-dir/scripts/init-project.sh <项目根> --with-comms     # 可选：收件箱/locks（默认不建）
```

apdt 独立 toolkit 只有 lean 一档：`--profile lean` 等价默认，传 lite/standard/full 或 `--with` 会报错（rc=2，不静默忽略）。`--copy` 可把默认软链改成副本。

## 2. 跑

1. **定义**：DIR 确认目标、范围外与 AC；小改动把 AC 写进 ticket，完整需求先落 `docs/pd/acceptance/` 交用户确认；SPEC 由 DIR 用 `to-spec` 直接落盘。
2. **实施**：DM 用 `to-tickets` 拆票、建 worktree；DE 一票一 commit，`code-review` 仅作作者自检；同一 SPEC 下全部票构成评审集合。
3. **评审与交付**：DM 派未参与实现的 `apdt-spec-reviewer`（初判 fresh context；返工重判优先复用原 session，判词另存不覆盖）逐票独立判词；全票 PASS 后执行 merge → 合流后重跑门（`apdt verify --full`，消费仓无项目脚本时只跑全部门）→ push。命中契约 `final_review.triggers` 时，在 merge 前条件增加一次 SPEC 级终审。

## 3. 查

```bash
bash apdt-dir/bin/apdt verify .             # 全部门（默认；改契约/矩阵/脚本时跑）
bash apdt-dir/bin/apdt verify --runtime .   # 只跑开工门（日常快循环）
bash apdt-dir/bin/apdt verify --full .      # 全部门 + 单测 + 负控（合流前；消费仓跑 .apdt/project-verify.sh）
bash apdt-dir/scripts/check-apdt.sh .       # 兼容入口（等价 apdt verify）；apdt help 看其余子命令
```

## 4. 档位说明

apdt 独立 toolkit 只保留 lean 一档，6 角色常驻/子代理分工：

| 角色 | 形态 | 主责 |
|---|---|---|
| apdt-dir | pane | 授权、AC、用 `to-spec` 落 SPEC、最终签收 |
| apdt-dm | pane | 拆票、worktree、集成、merge/push |
| apdt-am | pane（按需） | 亲自按渠道矩阵调研并留痕 |
| apdt-de | subagent | 一票一 commit 实现与作者自检 |
| apdt-tm | pane（按需） | 测试计划、直接采集证据与测试报告 |
| apdt-spec-reviewer | subagent | 逐票独立判词 |

角色职责与判词只在各 `SKILL.md` 与 [`apdt-dir/team/01-org.md`](apdt-dir/team/01-org.md)。

## 5. 读什么

- 协作与回报协议：[`apdt-dir/team.md`](apdt-dir/team.md) · [`apdt-dir/team/03-comms.md`](apdt-dir/team/03-comms.md)
- 派单模板与平台适配：[`apdt-dir/team/07b-dispatch.md`](apdt-dir/team/07b-dispatch.md)
- 命名与契约：[`apdt-dir/team/04-naming.md`](apdt-dir/team/04-naming.md) · [`apdt-dir/apdt_contract.yaml`](apdt-dir/apdt_contract.yaml)
