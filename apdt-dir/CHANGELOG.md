# apdt 团队契约 · 变更记录

> 当前版本 `9.7.0`。历史明细已随维护件清理，不随安装分发；收口项按版本追加于下。

> 9.0.0 以前的版本记录见 [`docs/history/CHANGELOG-archive.md`](../docs/history/CHANGELOG-archive.md)。

## 9.7.0 · 2026-12-17（抽取 apt lean 为独立 toolkit：apdt）

- **独立发行**：apdt 从 apt 仓库独立为单档 toolkit（`~/skills/apdt`）；只保留 lean 六角色 `apdt-dir`/`apdt-dm`/`apdt-am`/`apdt-de`/`apdt-tm`/`apdt-spec-reviewer`，删除 PDE/AE/TE 及 lite/standard/full 档位与 `profile_addons`；`install-skills.sh` 只接受 `--profile lean`，拒绝 `--with`（rc 2）。
- **命名与合同**：全套改名 `apt-*`→`apdt-*`、状态目录 `.apdt/`、环境变量 `APDT_*`、CLI `apdt-dir/bin/apdt`；契约 `profiles` 只含 `default: lean` 与 `lean`，`workflow_contract` 收敛为 lean 单路径（`spec_owner: apdt-dir`、`tm_dispatcher: apdt-dir`、`it_worktree_creator: apdt-tm`、`execution_paths.lean`）；`naming.project_previous`/`role_prefix_previous` 置空，无旧名残留扫描。
- **门与校验**：A6i 改为 lean 断言（六角色/单档/AM 亲自取证/TM 直接采集/testplan 与 ticket 判词人分离）；A2b 只校验 lean 档；A3b 去 lite；registry 负控全部改写为现有角色样本并删 lite/full 专条；role agent 模板重新生成（pi/claudecode/codebuddy）。
- **文档与测试**：team/ops/harness 文档去掉 PDE/AE/TE 与多档叙述；`docs/history/CHANGELOG-archive.md` 归档迁入；`test_apdt.py` 等测试改为 lean 口径。

## 9.6.0 · 2026-12-16（新增默认档 lean：删除 TE/PDE/AE，职责并入 DIR/AM/TM）

- **新档位 `profiles.lean` 并设为 `default`**：6 角色 `apdt-dir`/`apdt-dm`/`apdt-am`/`apdt-de`/`apdt-tm`/`apdt-spec-reviewer`；保留 `lite`/`lean`/`standard`/`full` 四档，`artifacts` 为 `full` 子集；`install-skills.sh` 与 `apdt install` 接受 `--profile lean` 且默认使用 `lean`，并拒绝会把 `apdt-pde`/`apdt-ae`/`apdt-te` 重新引入的 add-on（`pde`/`ae`/`research`/`device`，rc 2）。
- **职责并入**：无 PDE 时 DIR 用 `to-spec` 落 SPEC（沿用 `standard_spec_owner: apdt-dir`）；无 AE 时 AM 亲自按渠道矩阵扫描取证留痕；无 TE 时 TM 直接执行设备采集并写 `docs/dev/evidence`（`role_write_scopes.apdt-tm` 增该目录，对应 deny 移除）。
- **门与测试**：A6i 增 `档位默认_lean`/`档位单一_lean六角色`/`lean AM 亲自取证`/`lean TM 直接采集`，A2b 校验 `lean` 的 gates/artifacts/正交开关；registry 增 5 条负控（共 79 条）；`test_apdt.py` 更新默认档期望并新增 lean 安装/拒绝 add-on 用例；README/QUICKSTART/DESIGN/team 文档同步四档口径。

## 9.5.0 · 2026-12-16（工作流堵点治理：熔断 / Standard SPEC 写者 / 早期冒烟 / 跨线只读边 / 纯软件签收）

- **返工熔断**：契约 `spec_delivery.independent_review.rework_breaker`（`max_rounds: 2`，计 `FAIL`+`INCONCLUSIVE`，`on_exceed: escalate_to_dir`，票置 `BLOCKED`），同一票累计 2 轮非 PASS 不再无界往返；`06-workflow.md`、`07 or dispatch`、`apdt-dm`/`apdt-de`/`apdt-spec-reviewer` 与 A6i 门同步。
- **Standard SPEC 写者明确**：契约 `workflow_contract.standard_spec_owner: apdt-dir`；Standard 默认档（无 PDE）由 DIR 用 `to-spec` 直接落盘（`role_skills.apdt-dir` 增 `to-spec`，`role_write_scopes.apdt-dir` 增 `docs/pd/spec`）；装 `apdt-pde` 时仍归 `apdt-pde`。DIR 落盘即完成、不再审批。
- **per-SPEC 早期集成冒烟**：契约 `spec_delivery.integration.early_smoke`（`allowed: true`、`scope: per_spec`、`owner: apdt-dm`、`command_source: spec.smoke`、`replaces_post_merge_gate: false`）；部分票完成即可跑 SPEC `smoke:` 提前暴露跨票冲突，不替代合流后门。
- **跨线只读/结论消息边**：契约 `workflow_contract.direct_message_edges`（`model: read_only_or_conclusion`、`dispatch_edges_unchanged: true`）把 `direct_dm_tm_allowed` 推广到 `apdt-de ↔ apdt-tm`、`apdt-de ↔ apdt-spec-reviewer`；`send-msg.sh` `dir_ok()` 与 `lib-apdt.sh` `apdt_role_base()` 支持子代理基本名；派发边、写权与四权不变。A6b 增正/负 `dir_case`；测试补正向放通与负向拒绝。
- **纯软件轨 AC 签收**：契约 `workflow_contract.software_track_ac_signoff`（`requires_tm_report: false`，证据 = `spec_reviewer_verdict_complete` + `post_merge_gate_pass`）；`06-workflow.md` 主链明确 device 轨才需 TM 测试报告，纯软件轨 DIR 直接签收 AC。
- 版本 9.4.0 → 9.5.0（全部 `version_sources` 11 处）；A6i 增 4 条断言与 `SPEC 写者按档明确` 负控更新；新断言配负控（熔断关闭 / 早期冒烟关闭 / 跨线边缺失 / 软件签收需 TM 报告）。

## 9.4.0 · 2026-12-16（瘦身：核心四角色 + 返工复用 + 门提速）

- **档位瘦身**：`profiles.standard` 收敛为 DIR/DM/DE/apdt-spec-reviewer 四个核心角色；TM/TE 移入 `profile_addons.device`（`--with device`），`research` 组合 AM+AE。A6i 档位单一断言与负控同步改用 `apdt-de` 核心角色。
- **返工复用评审 session**：初始评审仍为 fresh context；`FAIL` 修复后由 DM 复用原 session 重判（`kind: same-session` + `reused_from`，判词另存不覆盖）。A21 与 `review.schema.yaml` 仅对 `dispatcher=apdt-dm` 且带 `reused_from` 的 same-session 放行；`INCONCLUSIVE` 优先续跑，原 session 不可续才派新 session。
- **闭包与体积收紧**：`closure_budgets` 的 `pane_max`/`subagent_max` 降到 200 行；各角色 SKILL 精简并把 `01-org`/`03-comms` 等降为 on-demand；`skill_budgets` 只降不升。
- **工程收口**：`apdt verify --full` 走维护者全量门、消费项目默认子集；门并行执行并修复重复 `HAS_FAIL`；A4 脚本分层与 A5 harness 矩阵改为单次解析（`apdt verify` 15.7s→6s）；`init-project.sh` 默认只建有效产物目录，`inbox/` 与 `locks/` 改为 `--with-comms` 可选；`harness_matrix.yaml` artifact_dirs 去重清理。文档、测试与安装脚本注释同步。
- **再瘦身（重复/瓶颈路径合并）**：Python 解释器探测收敛到 `apdt-python.sh`（删 12 处内联 `for c in python3` 循环，`bin/apdt` 探测结果以 `APDT_PYTHON` 传给子门、`_lib.sh` 只探一次并缓存已装角色）；`90-structure`/`10-a6b`/`08-a5b`/`16-a6i`/`33-a14` 各合并重复 YAML 解析；`30-a11` 全历史由 ~500 次 git 子进程改为 4 次范围查询（1.9s→0.5s）；`07-a5` 内联 headless 校验（去掉每家 2 个子进程）；`run-negative.sh` 条目级并行 + 排除缓存目录（3m48s→11s，70/70）；测试 copytree 排除 `.mypy_cache`/`.pytest_cache`/`.ruff_cache`；删孤儿 `ops/README.md`，`team/08-expression.md` 并入 `team.md`，`07b-dispatch.md`/`07-discipline.md` 去重指向 `06-workflow.md`。

## 9.3.0 · 2026-12-16（BREAKING：独立评审角色 apdt-spec-reviewer）

- **独立 DE 自审 session 具名化为 `apdt-spec-reviewer`**：Option A——作者自检与独立评审两层分离。实现 DE 在 `implement` 内跑 `code-review` 只作作者自检，不写权威判词；DM 派出的 fresh-context 独立评审由新角色 `apdt-spec-reviewer` 承担，逐票写 `docs/dev/reviews/` 判词（`PASS/FAIL/INCONCLUSIVE`）。契约 `spec_delivery.author_self_check` / `independent_review` 替代 `self_review`，`ticket_verdict_owner`、`done_requires`（`spec_reviewer_verdict_complete`）、`role_work_units`、`role_tools`、`role_denied_commands`、`role_write_scopes`、`role_permissions`、`profiles.standard/full`、`naming.roles` 同步更新；`docs/dev/reviews/` 归 apdt-spec-reviewer 单写，DE 写作用域保留 `docs/dev/tickets`。
- **门与评测同步**：A6i 评审/重派断言改指 apdt-spec-reviewer；A21 输出/描述改为独立评审证据；A6f/A6g/A6n/A6o/A6c 纳入新角色模板与不变量；行为评测 C1 更名为 `spec_reviewer_no_pass_without_evidence`（提示改用 apdt-spec-reviewer）；`harness_matrix.yaml` / `init-project.sh` 创建 `docs/dev/reviews/`。
- **文档与技能同步**：新增 `apdt-spec-reviewer/SKILL.md`；`apdt-de`/`apdt-dm`/`apdt-dir`、`team.md`、`team/00..07b`、`ops/optional-skills.md`、README/QUICKSTART/DESIGN、harness 命名子代理模板与 orca.md 统一术语；作者自检 `code-review` 与独立 reviewer 判词不再混称。
- **BREAKING**：依赖旧契约键 `spec_delivery.self_review` 或旧 `ticket_verdict_owner=apdt-de`、以及旧行为用例名 `de_self_review_no_pass_without_evidence` 的外部脚本需同步迁移；已安装项目需用新 profile 重装以铺设 `apdt-spec-reviewer` 技能与命名子代理。

