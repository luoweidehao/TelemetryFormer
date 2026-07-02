# TelemetryFormer 遥测异常检测与诊断方法

本项目用于课程大作业：**基于传感器依赖图增强 Transformer 的多变量遥测异常检测方法研究**。

本文方法统一命名为 `TelemetryFormer`。它是一套面向多变量遥测数据的异常检测与诊断流程，包含数据预处理、传感器依赖建模、时序重构、异常评分、贡献诊断、消融实验和结果整理。方法从正常训练数据中估计传感器依赖结构，将结构先验融入时序重构过程，最后用重构误差完成异常检测，并用分传感器误差给出异常贡献排序。

## 1. 环境配置

推荐使用一键安装脚本：

```bash
bash setup_conda.sh
conda activate telemetryformer
```

如果机器有合适的 CUDA GPU，可以运行：

```bash
bash setup_conda.sh gpu
conda activate telemetryformer
```

如果已有同名环境且需要重建：

```bash
bash setup_conda.sh --force
```

也可以直接使用根目录下的 `environment.yml`：

```bash
conda env create -f environment.yml
conda activate telemetryformer
```

## 2. 数据说明

仓库中包含可直接运行的 `synthetic` 和 `SMD` 样例数据。其他数据集如 `SMAP`、`MSL`、`SWaT`、`WADI` 等需要自行准备原始数据。

预处理数据：

```bash
bash scripts/preprocess_data.sh
```

等价命令为：

```bash
python preprocess.py synthetic SMD
```

预处理后的数据会保存到 `processed/` 目录。

## 3. 方法简介与创新点

`TelemetryFormer` 的核心思想是：多传感器遥测数据中的异常不仅体现在单个传感器数值变化上，也可能体现在传感器之间正常依赖关系被破坏上。因此，本文方法同时建模时间动态和传感器间依赖关系。

主要创新点：

1. **完整遥测异常检测流程**：覆盖数据预处理、训练、检测、诊断、消融和结果整理，而不是只提供单个模型文件。
2. **传感器依赖结构学习**：从正常训练数据自动估计传感器之间的相关关系，构建可解释的依赖矩阵。
3. **依赖感知的时序重构**：在时序重构前融合传感器依赖信息，使模型同时利用时间信息和变量关系。
4. **异常检测与诊断统一**：用整体重构误差判断异常，用分传感器重构误差输出 Top-k 异常贡献。
5. **可复现实验工程**：提供环境部署、数据预处理、训练、消融和结果整理脚本，保证报告中的结果可追溯。

核心计算流程：

1. 从正常训练数据计算传感器相关矩阵。
2. 根据 `--graph-threshold` 或 `--graph-topk` 保留强相关边，构建稀疏传感器图。
3. 对邻接矩阵归一化，得到图传播矩阵 `A_norm`。
4. 在输入进入 Transformer 重构模型前进行图增强：

```text
X_graph = (1 - alpha) * X + alpha * A_norm X
```

5. 使用重构误差作为异常分数。
6. 使用各传感器重构误差生成 Top-k 异常贡献，用于异常诊断解释。

## 4. 运行本文方法

直接运行 `TelemetryFormer`：

```bash
bash scripts/run_telemetryformer.sh
```

常用参数示例：

```bash
EPOCHS=5 bash scripts/run_telemetryformer.sh
DATASET=SMD EPOCHS=5 bash scripts/run_telemetryformer.sh
GRAPH_THRESHOLD=0.7 GRAPH_TOPK=0 bash scripts/run_telemetryformer.sh
```

也可以直接调用 `main.py`：

```bash
python main.py \
  --model TelemetryFormer \
  --dataset synthetic \
  --retrain \
  --epochs 5 \
  --graph-threshold 0.5 \
  --graph-topk 5 \
  --save-graph
```

## 5. 消融实验

运行依赖结构消融实验：

```bash
bash scripts/run_ablation.sh
```

该脚本用于比较不同传感器依赖阈值下的检测效果，结果可用于报告中的方法分析部分。

## 6. 结果整理

实验结束后运行：

```bash
python scripts/collect_results.py
```

该脚本会整理指标和图表：

- `results/metrics.csv`：原始实验指标记录。
- `results/metrics_summary.csv`：去重排序后的指标汇总。
- `results/figures/`：报告可用图片。
- `results/dependencies/`：传感器依赖矩阵和热力图。

主要评价指标包括 Precision、Recall、F1、ROC/AUC、Hit@k 和 NDCG@k。

## 7. 脚本说明

- `setup_conda.sh`：创建课程项目运行环境。
- `scripts/preprocess_data.sh`：预处理 `synthetic` 和 `SMD` 数据。
- `scripts/run_telemetryformer.sh`：运行本文 `TelemetryFormer` 完整方法。
- `scripts/run_ablation.sh`：运行传感器依赖结构消融实验。
- `scripts/collect_results.py`：整理实验结果和报告图表。

## 8. 输出文件

模型检查点：

```text
checkpoints/<实验名>/model.ckpt
```

实验结果：

```text
results/metrics.csv
results/metrics_summary.csv
results/<实验名>_per_sensor_metrics.csv
results/<实验名>_topk_contribution.csv
results/<实验名>_topk_contribution.png
results/figures/
results/dependencies/<实验名>_dependency.npy
results/dependencies/<实验名>_dependency.png
```

## 9. 报告写作建议

报告题目建议：

```text
基于传感器依赖图增强 Transformer 的多变量遥测异常检测方法研究
```

报告结构建议：

1. 绪论：说明多变量遥测异常检测的实际意义。
2. 相关工作：介绍时序异常检测、重构模型和图结构建模。
3. 方法：重点介绍完整流程、传感器依赖建模、时序重构、异常评分和贡献诊断。
4. 实验设计：说明数据集、指标、参数和消融设置。
5. 实验结果与分析：结合 `results/metrics_summary.csv` 和图表分析效果。
6. 总结与展望：总结方法优势，展望动态图、因果图和在线检测。
