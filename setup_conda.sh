#!/bin/bash
# TelemetryFormer Conda环境安装脚本
# 使用方法:
#   bash setup_conda.sh
#   bash setup_conda.sh gpu
#   bash setup_conda.sh gpu --force

set -e

ENV_NAME="telemetryformer"
GPU_SUPPORT=false
FORCE=false
WRITE_ENV=false

for arg in "$@"; do
    case "$arg" in
        gpu)
            GPU_SUPPORT=true
            ;;
        cpu)
            GPU_SUPPORT=false
            ;;
        --force)
            FORCE=true
            ;;
        -h|--help)
            echo "Usage: bash setup_conda.sh [cpu|gpu] [--force]"
            echo "  cpu         Install CPU environment (default)"
            echo "  gpu         Install CUDA 11.7 environment"
            echo "  --force     Remove existing telemetryformer environment first"
            exit 0
            ;;
        *)
            echo "未知参数: $arg"
            echo "Usage: bash setup_conda.sh [cpu|gpu] [--force]"
            exit 1
            ;;
    esac
done

echo "============================================"
if [ "$GPU_SUPPORT" = true ]; then
    echo "正在安装 GPU 版本的 TelemetryFormer 环境"
else
    echo "正在安装 CPU 版本的 TelemetryFormer 环境"
    echo "如需GPU版本，请运行: bash setup_conda.sh gpu"
fi
echo "============================================"

# 检查conda是否安装
if ! command -v conda &> /dev/null; then
    echo "错误: 未检测到conda，请先安装Anaconda或Miniconda"
    echo "下载地址: https://docs.conda.io/en/latest/miniconda.html"
    exit 1
fi

if conda env list | awk '{print $1}' | grep -qx "${ENV_NAME}"; then
    if [ "$FORCE" = true ]; then
        echo ""
        echo "步骤1: 移除已存在的 ${ENV_NAME} 环境..."
        conda remove -n ${ENV_NAME} --all -y
    else
        echo ""
        echo "检测到已存在的 ${ENV_NAME} 环境。"
        echo "如需重建环境，请运行: bash setup_conda.sh --force"
        exit 0
    fi
fi

echo ""
echo "步骤1: 创建基础环境并安装PyTorch..."
if [ "$GPU_SUPPORT" = true ]; then
    # GPU版本
    conda create -n ${ENV_NAME} python=3.9 pytorch=1.13.1 torchvision torchaudio pytorch-cuda=11.7 -c pytorch -c nvidia -y
else
    # CPU版本
    conda create -n ${ENV_NAME} python=3.9 pytorch=1.13.1 torchvision torchaudio cpuonly -c pytorch -y
fi

echo ""
echo "步骤2: 安装基础依赖..."
conda run -n ${ENV_NAME} pip install numpy==1.23.5 pandas==1.5.3 scikit-learn==1.2.2

echo ""
echo "步骤3: 安装可视化和其他工具..."
conda run -n ${ENV_NAME} pip install matplotlib==3.6.3 tqdm SciencePlots

echo ""
echo "步骤4: 安装图神经网络库DGL..."
if [ "$GPU_SUPPORT" = true ]; then
    conda run -n ${ENV_NAME} pip install dgl -f https://data.dgl.ai/wheels/cu117/repo.html
else
    conda run -n ${ENV_NAME} pip install dgl -f https://data.dgl.ai/wheels/torch-1.13/repo.html
fi

echo ""
echo "步骤5: 安装其他依赖..."
conda run -n ${ENV_NAME} pip install xlrd==1.2.0

echo ""
echo "============================================"
echo "安装完成!"
echo "============================================"
echo ""
echo "激活环境命令:"
echo "  conda activate ${ENV_NAME}"
echo ""
echo "测试安装:"
echo "  conda activate ${ENV_NAME}"
echo "  python -c 'import torch; import dgl; print(\"PyTorch版本:\", torch.__version__); print(\"DGL版本:\", dgl.__version__)'"
echo ""
echo "运行TelemetryFormer示例:"
echo "  conda activate ${ENV_NAME}"
echo "  python preprocess.py synthetic SMD"
echo "  python main.py --model TelemetryFormer --dataset synthetic --retrain --epochs 1 --no-cuda --no-plots"
echo ""
