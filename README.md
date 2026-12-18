# apdt

**APDT（A Product-team Toolkit）—— 多角色软件交付技能包。**

单档 Lean 薄路径（6 角色：DIR / DM / AM / DE / TM / apdt-spec-reviewer），分 3 阶段：**定义**（DIR 用 `to-spec` 直接落 SPEC）→ **实施**（DM 拆票，DE 一票一 commit、code-review 作者自检）→ **评审交付**（`apdt-spec-reviewer` 独立评审、DM 合流与推送）。调研和设备执行是阶段内条件动作：AM 亲自按渠道矩阵取证，TM 直接执行采集并出报告。工作流只认 [`apdt-dir/team/06-workflow.md`](apdt-dir/team/06-workflow.md)。

## 安装

```bash
npm install -g billion-context --prefix=~/.local
bash apdt-dir/scripts/init-project.sh <项目根>                  # 建项目骨架并装 6 角色技能（默认软链）
bash apdt-dir/scripts/install-skills.sh <项目根>                # 只装 6 角色技能到项目
bash apdt-dir/scripts/init-project.sh <项目根> --skip-skills    # 只建目录，之后按需装
bash apdt-dir/scripts/init-project.sh <项目根> --with-comms     # 可选：建 inbox/ 与 locks/（收件箱适配器）
```

apdt 独立 toolkit 只有 lean 一档（6 角色），不提供 lite/standard/full 或 `--with` add-on（传入即报错而非静默忽略）；`--copy` 可把默认软链改成副本。harness/运行平台探测见 [`QUICKSTART.md`](QUICKSTART.md)，细节见 [`apdt-dir/OPS.md`](apdt-dir/OPS.md)。

## 检查

```bash
bash apdt-dir/bin/apdt verify <项目根>            # 全部门（默认）
bash apdt-dir/bin/apdt verify --verbose <项目根>  # 显示每个 OK 项
bash apdt-dir/scripts/check-apdt.sh <项目根>      # 兼容转发壳，等价 apdt verify
```

结构事实由 `apdt-dir/apdt_contract.yaml` 与 `harness_matrix.yaml` 驱动；规则归属、门与产物契约见 [`DESIGN.md`](DESIGN.md)。仓库自检还跑负控与单测：`bash apdt-dir/checks/run-negative.sh`、`python3 tests/run_suite.py --all`；快速/慢集成分层可分别用 `--fast` / `--slow`。

## 深度阅读

| 主题 | 正典 |
|---|---|
| 协作原则与回报协议 | [`apdt-dir/team.md`](apdt-dir/team.md) · [`apdt-dir/team/03-comms.md`](apdt-dir/team/03-comms.md) |
| 拓扑、写权、角色形态 | [`apdt-dir/team/01-org.md`](apdt-dir/team/01-org.md) |
| 3 阶段工作流 | [`apdt-dir/team/06-workflow.md`](apdt-dir/team/06-workflow.md) |
| 派单模板与平台适配 | [`apdt-dir/team/07b-dispatch.md`](apdt-dir/team/07b-dispatch.md) |
| 命名与目录 | [`apdt-dir/team/04-naming.md`](apdt-dir/team/04-naming.md) · [`apdt-dir/team/05-dirs.md`](apdt-dir/team/05-dirs.md) |
| 脚本清单与版本维护 | 契约 `core_scripts` / `optional_scripts` / `version_sources` · [`apdt-dir/CHANGELOG.md`](apdt-dir/CHANGELOG.md) |

契约是机器事实源；本文与深文档冲突时以契约和对应正典为准。

## 许可证

[MIT](LICENSE) © 2026 aragornpangit。第三方原文见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)。
