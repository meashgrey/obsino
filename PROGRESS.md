# 有机化学学习进度

> 这是跨 session 的**唯一状态入口**。每次开始学习/写笔记前先读本文件，
> 结束前更新 §5 和 §6。不要依赖聊天记录恢复上下文。

## 1. 工作区

| 项目 | 值 |
| --- | --- |
| 工作区 | `~/Projects/obsino/obsino.organic-chemistry` |
| 分支 | `chemistry/organic`（PR #39） |
| 上游 | `origin/chemistry/organic` |
| 模块 | `natural-science/chemistry/organic` |
| 主教材 | Clayden, *Organic Chemistry*, 2nd ed. |
| ferref cite key | `clayden2012organicchemistry` |
| 备用资料 | `laue2005namedorganicreactions`；`2nd-organic-chemistry-clayden.pdf` |

> 其他 worktree：`obsino.organic-chemistry-pr39` 是 PR 的干净检出（detached），
> 只用于对照，不要在里面写；`obsino`（master）里只有零散 Markdown 讲义。

## 2. 当前位置

- **章节：卤代烃（alkyl halides / haloalkanes）**
- 教材位置：Clayden 2nd ed. **Ch. 15 Nucleophilic substitution at saturated
  carbon**、**Ch. 17 Elimination reactions**（有机金属部分对应 Ch. 9）
- 状态：SN1/SN2/E1/E2/E1cB 的机制主干已覆盖；**卤代烃总论、命名、制备、
  Grignard/有机锂试剂**是本次补齐的重点。

## 3. 知识树现状

模块已有 89 个 `concept/` 条目、22 个 `principle/` 条目。与卤代烃直接相关的：

| 主题 | 文件 |
| --- | --- |
| 亲核试剂 / 亲核性 | `concept/nucleophile.cue`、`concept/nucleophilicity-and-basicity.cue` |
| 离去基团 | `concept/leaving-group.cue` |
| SN2 / SN1 | `concept/sn2.cue`、`concept/sn1.cue` |
| E2 / E1 / E1cB | `concept/e2.cue`、`concept/e1.cue`、`concept/e1cb.cue` |
| 取代-消除竞争 | `concept/substitution-elimination-competition.cue` |
| 溶剂效应 | `concept/solvent-effect-on-substitution.cue` |
| 区域选择性 | `concept/zaitsev-rule.cue`、`concept/hofmann-orientation.cue` |
| 卤代烃相关反应 | `principle/finkelstein-reaction.cue`、`principle/allylic-substitution.cue`、`principle/williamson-ether-synthesis.cue` |

## 4. 待办队列（按顺序）

- [x] 同步 `origin/chemistry/organic`；把本地旧 WIP 存到
      `wip/organic-local-20261206`
- [x] 建立 `PROGRESS.md` 与 `organic-notes` skill
- [x] `concept/alkyl-halide.cue`：定义、分类、命名、C–X 键与物理性质
- [x] `principle/haloalkane-preparation.cue`：醇、烷烃、烯烃、卤素交换
- [x] `principle/alkane-radical-halogenation.cue`：自由基卤代与选择性
- [x] `concept/grignard-reagent.cue`：制备、结构、C–C 成键
- [x] `concept/organolithium-reagent.cue`：制备、反应性、与 Grignard 对比
- [x] 把以上条目加入 `resource.yaml` 的 `order`
- [x] 用 `cue export` 与 `make package-export` 验证
- [x] 提交本章 commit

下一章候选（按 Clayden 顺序）：Ch. 18 光谱复习（按需插入）、Ch. 19 烯烃亲电加成；
若按中文教材进度，则可能是醇、醚。

## 5. 写作与提交约定

### CUE

- 目录：基础概念进 `concept/`，方法/反应进 `principle/`，案例进 `specific/`，
  现象进 `phenomenon/`。
- 文件名 **hyphen-case**；CUE 属性名 **underscore-case**，与文件名对应。
- `content` 用 Typst 标记；化学式元素符号用直立字体，例如
  `$"C"_("10")"H"_("17")"N"$`。
- 用 `related: [...]` 指向同模块已有条目，路径形如 `concept/leaving-group`。
- 结构式优先用 `@preview/michem`（SMILES）或 `pictures.yaml` 中已授权的图；
  **不要**凭空引用不存在的 `figures://` 标签。
- 新增条目后，把文件名（不含 `.cue`）插入 `resource.yaml` 对应 `order` 的
  合适位置。

### 验证

```bash
cd natural-science/chemistry/organic
nix develop ../.. -c bash -lc 'cue export natural-science.chemistry.organic/concept --out yaml >/dev/null'
nix develop ../.. -c make package-export \
  PACKAGE=natural-science.chemistry.organic DIR=concept TARGET=<underscore_name>
```

### 提交

- 一次提交只做一个主题，信息格式：
  `:test_tube: concept(organic): add alkyl halide overview`
- 不主动 push、不主动开 PR，除非用户明确要求。
- 不碰 `obsino.organic-chemistry-pr39` 与其他模块。

## 6. Session 交接日志

### 2026-12-06

- 同步 `origin/chemistry/organic`（本地曾落后 34 个提交）。
- 本地未提交的旧 WIP 已备份到分支 `wip/organic-local-20261206`，未合并。
- 建立 `PROGRESS.md` 与 `.agents/skills/organic-notes/SKILL.md`。
- 新增卤代烃章节条目：`alkyl-halide`、`haloalkane-preparation`、
  `alkane-radical-halogenation`、`grignard-reagent`、`organolithium-reagent`。
- `cue export` 通过；`make package-export` 已把 `alkyl_halide`、
  `haloalkane_preparation` 等导出为 PDF 抽查，表格与公式正常。
- 下一步：从 §4 的第一个未完成项（提交本章 commit）继续；之后可选
  (a) 为卤代烃补一张 SN1/SN2/E1/E2 选择决策表，或
  (b) 进入醇/醚或 Clayden Ch. 19 烯烃亲电加成。
