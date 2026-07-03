# AGENTS.md

## 项目名称

`DTE-FedKD`

本项目用于完成论文 DTE-FedKD 的实验部分。DTE-FedKD 是一个双教师增强联邦知识蒸馏框架，核心目标是在数据不出域的联邦场景下，通过代理教师生成更贴近客户端分布的代理问题，通过独立蒸馏教师提供知识监督，通过 LoRA 低秩聚合与专家网络语义对齐提升端侧学生模型的性能、稳定性、通信效率和领域个性化能力。

本项目当前只允许 Codex 完成工程搭建、实验脚本、配置、日志检查、单元测试、远程运行编排和报告生成。任何实验结论必须来自真实日志、JSON、CSV、metrics、checkpoint manifest 或真实命令输出，不得编造。

## 最高优先级规则

1. 所有远程服务器命令必须通过本地 Windows 桥接脚本执行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\35801\scripts\dscp_home.ps1 "<REMOTE_COMMAND>"
```

2. 本项目操作者和负责人是陈治宇。所有远程目录、日志、数据、模型缓存、检查点和结果都必须放在陈治宇自己的项目目录内，不要混用其他同学目录。

3. 本项目远程根目录固定为：

```text
/share/home/tjfbb/data/chenzhiyu/DTE-FedKD
```

如该目录不存在，后续正式开始实验前应通过桥接命令创建。当前文档编写阶段不要启动实验任务。

4. 当前只允许使用以下 GPU 资源：

```text
gpu4038: 0-3
```

不得使用 `gpu4038` 的其他卡，不得使用 `gpu4039`，不得使用其他节点或其他同学资源。所有 GPU 命令必须显式设置：

```bash
CUDA_VISIBLE_DEVICES=0,1,2,3
```

5. DTE-FedKD 技术指南中的参考环境是 `8xNVIDIA L40`。本项目当前只允许 4 张 L40 卡，因此凡是判断某阶段需要 8 卡、两个 32B 教师同时在线、32B BF16 全参数训练、8 卡张量并行、超过 4 卡的 DPO 或无法在 `gpu4038:0-3` 内完成的任务时，必须立即停止执行，并向陈治宇说明原因、预计资源需求和可选降级方案。

6. 不要在登录节点运行训练、模型服务、压测、大规模评测、大规模数据处理或大模型推理。登录节点只允许做轻量检查、目录操作、日志查看、git 操作、提交 GPU 命令和必要的调度状态查询。

7. 所有长任务必须在远程 `tmux` 中启动，必须写日志，并在汇报中返回日志路径、PID、运行命令、工作目录、GPU 可见卡号和当前状态。不得依赖本地持续挂载、长时间前台挂起或频繁轮询。

8. 如发现 GPU 有占用，不要 kill、抢占、覆盖或干扰他人任务。先记录 `nvidia-smi` 输出、进程信息和时间，再向用户汇报，由用户决定是否联系负责人。

9. 不要删除、移动、覆盖其他同学文件。不要修改本项目目录以外的内容，除非用户明确要求。

10. 不要在代码、文档、日志、Git commit、配置文件或 `AGENTS.md` 中写入服务器密码、API key、token、私钥或任何凭据。PDF 或服务器须知中出现的登录凭据只能由用户自行管理，Codex 不得转写、保存或传播。

11. 所有实验必须可复现、可追踪、可回滚。任何配置、随机种子、模型 revision、数据划分、轮次状态、隐私会计和人工干预都要归档。

## 远程路径约定

远程默认 home：

```text
/share/home/tjfbb
```

本项目远程目录：

```text
/share/home/tjfbb/data/chenzhiyu/DTE-FedKD
```

推荐目录结构：

```text
/share/home/tjfbb/data/chenzhiyu/DTE-FedKD/
  configs/                 不可变实验配置、模型配置、联邦配置、隐私配置
  data/                    数据索引、模拟数据、小样例和非敏感处理产物
  src/                     DTE-FedKD 工程代码
  scripts/                 远程启动、检查、测试和归档脚本
  runs/logs/               长任务日志
  runs/pids/               PID 与启动命令记录
  results/                 指标、表格、汇总报告
  checkpoints/             学生 LoRA、专家目录、全局检查点
  cache/proxy/             代理教师候选、主题字典、DPO 偏好数据
  cache/distill/           蒸馏教师响应、token、Top-k logits 缓存
  state/rounds/            联邦轮次状态机、manifest、哈希清单
  privacy/                 DP accountant 状态、参与记录、隐私报告
  reports/                 论文实验报告、消融表、复核材料
  docs/                    ADR、实验设计、运行手册
```

如需使用高速存储或临时任务数据，必须在服务器规则允许的位置创建陈治宇自己的 `DTE-FedKD` 子目录，不要乱动公共目录或其他同学目录。

## 标准远程命令模板

### 登录节点轻量检查

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\35801\scripts\dscp_home.ps1 "pwd; hostname; whoami; ls -lah /share/home/tjfbb; ls -lah /share/home/tjfbb/data/chenzhiyu || true"
```

### 创建项目目录

仅在用户明确开始远程准备或实验时执行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\35801\scripts\dscp_home.ps1 "mkdir -p /share/home/tjfbb/data/chenzhiyu/DTE-FedKD/{configs,data,src,scripts,runs/logs,runs/pids,results,checkpoints,cache/proxy,cache/distill,state/rounds,privacy,reports,docs}"
```

### 检查 gpu4038 允许卡

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\35801\scripts\dscp_home.ps1 "ssh gpu4038 'hostname; nvidia-smi -L; nvidia-smi --query-gpu=index,name,memory.total,memory.used,utilization.gpu,temperature.gpu --format=csv'"
```

### 在 gpu4038 上执行短命令

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\35801\scripts\dscp_home.ps1 "ssh gpu4038 'cd /share/home/tjfbb/data/chenzhiyu/DTE-FedKD && export CUDA_VISIBLE_DEVICES=0,1,2,3 && python --version && nvidia-smi --query-gpu=index,memory.used,utilization.gpu --format=csv'"
```

### 在 gpu4038 上启动长任务

优先使用项目脚本，并确保脚本内部只使用 `CUDA_VISIBLE_DEVICES=0,1,2,3`：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\35801\scripts\dscp_home.ps1 "ssh gpu4038 'cd /share/home/tjfbb/data/chenzhiyu/DTE-FedKD && export CUDA_VISIBLE_DEVICES=0,1,2,3 && bash scripts/remote/run_logged.sh <job_name> \"<COMMAND>\"'"
```

如果项目脚本尚未创建，可以临时使用 `nohup`，但必须写日志、保存 PID，并在完成后补充脚本化封装。

### 查看日志

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\35801\scripts\dscp_home.ps1 "cd /share/home/tjfbb/data/chenzhiyu/DTE-FedKD && tail -n 160 runs/logs/<LOG_FILE>"
```

## 每次新会话必须先做的事情

Codex 每次接手本项目时，必须先执行状态检查，不得直接启动长任务。

检查项：

1. 本地项目文件树和当前 `AGENTS.md`；
2. 远程项目目录是否存在；
3. 当前 Git 状态，如果目录不是 Git 仓库，需要明确说明；
4. `tj-wifi` / `tj vpn` 与登录机连通性；
5. `gpu4038` 连通性；
6. GPU 状态，并确认只使用 `gpu4038:0-3`；
7. Python / Conda 环境；
8. 依赖是否安装；
9. 最近日志；
10. 最近结果文件；
11. 是否存在超过 4 卡或 8 卡需求风险。

状态报告格式：

```text
本地状态：
- ...

远程状态：
- ...

GPU4038 状态：
- ...

已有日志 / 结果：
- ...

资源与方法风险：
- ...

下一步建议：
- ...
```

## DTE-FedKD 方法边界

DTE-FedKD 推荐四阶段实现：

1. 客户端本地监督训练：客户端用真实标签训练学生 LoRA、路由器和本地专家网络，基础模型冻结。
2. 偏好优化代理数据生成：代理教师生成候选问题，客户端只返回经过中心化、裁剪和可选加噪的偏好分数向量，服务器用偏好对进行 DPO。
3. 双教师蒸馏：独立蒸馏教师对冻结代理问题生成响应级监督或 Top-k logits，客户端在本地计算蒸馏损失并反向更新学生 LoRA、路由器和被激活专家。
4. 联邦聚合：服务器分别聚合学生低秩更新和专家网络。学生 LoRA 通过更新矩阵等价聚合与 QR/SVD 截断实现，专家网络通过语义对齐、方向一致性、三评分权重和按需下发实现。

必须保持两个教师职责隔离：

```text
proxy_policy      代理教师，用于主题字典、候选问题、偏好对、DPO、代理问题集
distill_teacher   蒸馏教师，用于固定代理问题上的答案、token、Top-k logits 或软目标
```

代理教师的偏好分数不能当作答案正确性。蒸馏教师不能访问客户端偏好反馈或本地数据。不得把两个教师写成同一个模糊的 `teacher` 配置键。

## 隐私与信任边界

默认威胁模型为诚实但好奇的服务器。服务器遵循协议，但可能从上传内容推断客户端分布。客户端之间互不信任；默认不考虑服务器与多数客户端串谋。

禁止上传：

```text
原始本地文本
原始标签明细
本地最近邻样本
逐样本隐藏状态
可逆逐样本梯度
未裁剪的偏好向量
包含机构名称、罕见病例数量、地理位置或可关联公开资料的场景标签
```

允许在协议内上传：

```text
低敏粗粒度场景标签
经过裁剪和可选加噪的客户端级偏好分数向量
LoRA 低秩因子和版本化 schema
通过门控的专家更新与统计包
专家语义原型的裁剪均值，或更安全的公共代理集响应签名
聚合所需样本量、哈希、版本、有限值检查和范数统计
```

差分隐私声明只能绑定到具体机制。若 DP 只覆盖代理反馈，不得宣称学生参数、专家更新或语义原型也获得同等 DP 保证。若专家更新未加噪，只能称为数据不出域，不能称为差分隐私。

## 工程组件

推荐拆分为五个进程或模块：

```text
coordinator              维护轮次状态、任务队列、manifest，不加载大模型
proxy_generation_service 代理教师候选生成、主题字典、DPO、代理集冻结
distill_teacher_service  蒸馏教师推理、响应缓存、Top-k logits 缓存
aggregation_service      LoRA 低秩聚合、专家图聚类、鲁棒簇内聚合
client_agent             本地数据访问、本地监督训练、蒸馏训练、上传包生成
```

每个模块都必须有清晰 CLI 和 YAML 配置，不要把模型路径、端口、数据路径、rank、GPU 数、DP 参数或随机种子硬编码在代码中。

推荐 CLI 形态：

```bash
python -m src.dte_fedkd.coordinator --config configs/experiments/<exp>.yaml
python -m src.dte_fedkd.proxy.generate_candidates --config configs/proxy/<cfg>.yaml
python -m src.dte_fedkd.proxy.train_dpo --config configs/proxy/<cfg>.yaml
python -m src.dte_fedkd.distill.build_cache --config configs/distill/<cfg>.yaml
python -m src.dte_fedkd.client.train_round --config configs/client/<cfg>.yaml
python -m src.dte_fedkd.aggregation.aggregate_round --config configs/federated/<cfg>.yaml
python -m src.dte_fedkd.report.build_tables --results-dir results
```

## 轮次状态机

联邦轮次必须使用显式状态机：

```text
CREATED
CLIENT_TRAINING
PROXY_FEEDBACK
DISTILLATION
COLLECTING
AGGREGATING
VALIDATING
PUBLISHED
ABORTED
```

只有 `PUBLISHED` 状态可被客户端视为新全局模型。任何阶段失败都转为 `ABORTED`，并保存失败原因、已查询客户端、DP 消耗、日志路径和回滚点。禁止手工把失败轮次改成完成。

上传包至少包含：

```text
round_id
client_id_hash
base_model_hash
base_round
adapter_schema_hash
sample_count
dtype
content_hash
finite_value_check
norm_summary
```

专家上传包还应包含：

```text
expert_local_id
semantic_signature_version
activated_samples
entropy_sum
updated_round
upload_gate_reason
```

服务器对版本不一致、shape 不一致、dtype 异常、NaN/Inf、范数超限或哈希冲突的包必须拒绝聚合，而不是静默 reshape 或自动修复。

## 关键算法实现要求

### 客户端本地训练

基础模型参数必须冻结。本地训练只更新 LoRA A/B 因子、路由器和被 Top-k 路由激活的专家网络。

训练开始前 20 步必须检查：基础参数梯度为空、LoRA 梯度非零且无 NaN、至少一个专家被调用、路由器输出和为 1，并记录专家激活分布、路由熵、Top-1 占比和无样本专家数。

### 代理数据与 DPO

代理数据必须从主题字典开始。主题字典包含稳定 ID、自然语言定义、包含/排除标准、难度范围和目标数量。主题字典必须带版本号，并在一轮内冻结。

客户端对候选问题评分时，只能返回候选 ID 对应的客户端级分数向量。分数向量必须先中心化，再做 L2 裁剪，并根据隐私配置决定是否加高斯噪声。不得上传本地问题、最近邻文本、逐样本相似度或生成模型梯度。

DPO 偏好对必须来自同一 prompt 的候选。拒绝样本应是质量尚可但分布不匹配的 hard negative，不应固定为明显乱码。每轮保存偏好恢复率、得分间隔、候选重复率、主题覆盖、过滤拒绝原因、DPO loss、chosen/rejected reward、reward margin 和有效 token 数。

### 双教师蒸馏

蒸馏教师输出可采用响应级监督或 Top-k logits。医学或高风险问答必须先进行响应级安全过滤。教师答案不是临床真值，必须保留置信度、拒答标志、生成配置和来源状态。低置信或安全风险样本不能进入强监督项。

客户端加载蒸馏缓存时必须按问题 ID 对齐，禁止依赖文件顺序。安全过滤后的样本必须保留显式状态，不能简单删除导致客户端错位。

### LoRA 低秩聚合

禁止直接平均 LoRA 因子。LoRA 分解不唯一，直接平均 `B` 和 `A` 通常不等于平均更新矩阵。

正确流程是按层构造加权更新矩阵的低秩等价形式，拼接客户端 `B_i`，堆叠加权 `A_i`，使用 thin-QR 与 SVD 在低秩空间内截断，生成服务器秩 `r_s` 的全局 `B_g` 和 `A_g`，并记录保留能量、截断误差、最差层和参数量加权均值。

聚合使用 FP32 累积。上传可用 BF16 或 8-bit block quantization，但必须报告反量化误差与保留能量。

### 专家语义对齐与聚合

专家索引不能代表语义。客户端 1 的专家 0 和客户端 2 的专家 0 可能处理完全不同领域，禁止按索引直接平均。

专家聚合必须同时考虑语义相似度、更新方向一致性、稀有度、专注度、陈旧度、最小激活样本数、跨轮稳定性和异常更新裁剪。

聚类后维护：

```text
(client_id_hash, local_expert_id) -> global_cluster_id
```

客户端上传哪些专家，只下发这些专家映射到的相关全局语义簇。若两个本地专家映射到同一簇，可共享参数副本，但保留不同路由槽。

### 自适应通信

LoRA 默认每轮上传；专家按更新范数超过阈值、激活样本数超过阈值或达到最大静默轮数触发上传。跳过上传的专家仍需上传极小元数据心跳，以便服务器区分无更新和客户端掉线。

## 4 卡资源约束下的实验策略

技术指南中的 8 卡建议必须按当前 4 卡限制重新解释。

默认策略：先跑小模型、mock 数据和单元测试；再跑 1 个客户端和 2 个客户端的端到端协议验证；再跑 4 卡资源标定；再决定是否允许 32B 教师推理或 DPO。代理教师和蒸馏教师必须分阶段加载，不得同时常驻。优先使用 1B/7B 学生、QLoRA、梯度检查点和动态 padding。峰值显存目标不超过每卡 43-44 GB。

必须停止并向用户确认的情况：需要超过 `gpu4038:0-3` 的任意 GPU、需要 8 卡张量并行、需要两个 32B 教师同时在线、需要 32B BF16 全参数微调、需要上下文长度或 batch size 导致 4 卡无法稳定运行、需要使用 `gpu4039` 或其他节点、Slurm 分配无法保证落在 `gpu4038:0-3`。

## 分阶段实验计划

### 阶段 0：单机功能验证

使用非敏感模拟数据、1 个客户端、小型教师和约 100 条样例跑通完整协议。目标是验证数据血缘、状态机、schema、哈希、公式和错误处理，不追求性能。必须故意制造 tokenizer hash 不一致、LoRA 因子转置、专家 NaN、重复上传、中途重启、半写入轮次和 shape 不一致等错误，并验证系统拒绝坏包。

### 阶段 1：4 卡资源标定

在 `gpu4038:0-3` 内分别标定代理教师候选生成、DPO 或其降级配置、蒸馏教师推理、学生 LoRA-only 训练、学生 LoRA + 4 专家训练、学生 LoRA + 8 专家训练、聚合服务 CPU/单 GPU 内存占用。记录每卡峰值显存、tokens/s、通信占比、OOM 边界、gpu_memory_utilization、max_model_len、batch size、梯度累积、量化类型和计算 dtype。

### 阶段 2：无隐私机制的算法验证

在封闭模拟数据上先设 `noise_multiplier=0`，明确该阶段不形成隐私结果。验证代理评分、偏好对、DPO、蒸馏、LoRA 聚合和专家聚类是否在无噪声下有效。无噪声都无改善时，必须修复奖励定义或实现错误，不能通过调小隐私噪声掩盖问题。

### 阶段 3：隐私与效用曲线

选择至少三个隐私预算档位和一个非隐私上界。每个点使用相同客户端采样序列，报告代理分布、下游效用、偏好恢复率、epsilon、delta、clip_norm、noise_multiplier 和 accountant 版本。

### 阶段 4：完整联邦实验

正式实验前冻结容器或 Conda 环境、代码版本、模型 revision、数据划分、随机种子和配置。每个随机种子使用独立实验目录，不复用 DPO 检查点或代理缓存。运行监控至少包括 GPU 利用率、显存、主机内存、磁盘、网络、客户端完成率、每轮上传和下载字节数、DP 累计预算、全局验证指标、LoRA 保留能量、专家簇变化和教师缓存版本。

### 阶段 5：结果归档与复核

实验结束后，用全新环境从清单恢复最终模型并运行最小评估，证明检查点自包含。隐私报告必须由会计脚本从原始参与日志重新生成，而不是复制训练日志最后一行。最终报告必须区分论文原方法、DTE-FedKD 本文修改和尚待实验验证的设计。三评分专家聚合属于需要消融和鲁棒性实验支撑的新设计，不能因公式完整就视为有效。

## 实验设计、基线与指标

候选数据集：数学 `GSM8K`、`MATH500`；医疗 `MedQA`、`PubMedQA`；金融 `FinQA`、`FinanceBench`；代码 `HumanEval`、`MBPP`；通用 `MMLU`、`ShareGPT`。不要一次性默认跑满全部数据集。先用小样例和单领域子集验证流程，再扩展到多领域、多客户端、多种子。

PPT 设计为每个子集内 5 个细分数据分布客户端，共 25 个客户端，配置为 25 个 1B 客户端。实际远程实验必须根据 4 卡限制分批模拟，不得让多个客户端进程争抢同一显存来伪造并发。

必要基线：`Local`、`FedAvg/FedProx`、仅共享代理数据的联邦蒸馏、`FedLoRA/FDLoRA` 类参数聚合、`LaDa`、`pFedMoE`、`FedAlign-MoE`、DTE-FedKD 完整方法。教师规模、生成预算、客户端训练步数、随机种子、数据划分和评估脚本必须尽量对齐。

必要消融：单教师 vs 双教师、无专家池 vs 专家池、无 DPO vs DPO、无 DP 噪声 vs 不同 DP 预算、无主题配额 vs 主题配额、无 hard negative vs hard negative、LoRA 因子直接平均 vs 精确更新平均 vs QR/SVD 截断、专家按索引平均 vs 只按语义 vs 语义+方向 vs 三评分聚合、关闭稀有陈旧保护 vs 开启保护、固定通信 vs 自适应通信。

任务指标按数据集选择 `accuracy`、`F1`、`AUROC`、生成质量、医疗幻觉率/准确率、代码 pass rate、金融执行准确率/程序准确率/一致性得分。

系统指标必须包括累计通信量 MB、每轮通信量 MB/round、训练轮次 rounds、端到端训练时间 s、峰值显存 MB、达到最佳准确率所需轮次 TTA、GPU 小时和失败恢复时间。

联邦公平性和模块指标包括最差客户端、10% 分位数、客户端标准差、主题覆盖率、候选重复率、embedding MMD、客户端偏好恢复率、专家利用率、路由熵、单元素簇比例、跨轮映射稳定性和 LoRA 保留能量。统计报告至少使用 3 个随机种子，报告均值、标准差和置信区间。异常轮次不能静默删除，必须依据预注册排除规则处理。

## 输出文件要求

每次正式 run 至少生成：

```text
results/raw/<run_id>.jsonl
results/metrics/<run_id>_metrics.json
results/privacy/<run_id>_privacy.json
results/communication/<run_id>_communication.csv
results/system/<run_id>_system.csv
results/federated/<run_id>_rounds.csv
results/proxy/<run_id>_proxy_metrics.json
results/experts/<run_id>_expert_metrics.json
results/reports/leaderboard.csv
results/reports/summary.md
state/rounds/<run_id>_manifest.json
```

每条重要日志或指标必须能追溯到 `run_id`、`round_id`、`stage`、`client_id_hash`、`config_hash`、`code_revision`、`model_hash`、`tokenizer_hash`、`data_split_hash`、`seed`、`timestamp`、`hostname`、`gpu_visible_devices` 和 `log_path`。

## 代码实现原则

1. 优先实现 mock 数据、mock 教师、mock 客户端、schema、状态机和单元测试，保证框架可跑通。
2. 再接入小模型和小样例。
3. 最后才接入 32B 教师或更大规模实验。
4. 必须逐个模块分步实现，并在每个模块完成后先做对应单元测试、最小集成测试或冒烟测试，验证正确性后才能进入下一个模块。禁止一次性完成多个大模块后再统一验证。
5. 每个模块的完成标准必须包含可运行入口、配置样例、测试命令、日志或断言证据，以及失败时的回滚或定位方式。
6. 所有配置必须通过 YAML 修改。
7. 所有上传包、缓存、检查点和结果必须有 manifest 与哈希。
8. 单元测试必须覆盖指标公式、DP accountant、LoRA 聚合代数、专家聚类、状态机恢复、日志 schema、报告聚合和隐私边界。
9. Windows 上传到远程的 `.sh` 脚本必须是 LF-only、no-BOM。
10. 复杂远程逻辑应写成远程脚本再通过 `dscp_home.ps1` 调用，避免 PowerShell/SSH/bash 多层 quoting 造成不可复现问题。

## GitHub 提交规则

正式开始分布式训练、长任务、多客户端多轮实验或产生论文结果前，必须提醒严格遵循 git 管理规范进行仓库管理，并把代码、配置、脚本、文档和 `.gitignore` 纳入版本管理后再继续。

可以提交代码、配置模板、README、docs、小样例数据、mock 结果、结果表模板和单元测试。

不得提交大模型权重、完整原始数据集、服务器密码、API key、token、私钥、大型日志、个人隐私文件或真实医疗敏感数据。

`.gitignore` 必须包含：

```text
models/
checkpoints/
data/raw/
data/full/
runs/logs/
runs/pids/
cache/proxy/
cache/distill/
*.pt
*.pth
*.safetensors
*.bin
*.gguf
.env
__pycache__/
```

## 完成任务后的汇报格式

每次完成一轮实现、检查或远程运行后，必须向用户汇报：

```text
已完成：
- ...

实际运行命令：
- ...

生成文件：
- ...

关键结果：
- ...

未完成 / 风险：
- ...

下一步：
- ...
```

不得使用没有日志支撑的指标。若没有运行实验，就明确写“本轮未启动实验任务”。