#!/bin/bash
# TRUE ASI - RunPod GPU Environment Setup
# Run this script on a RunPod instance to set up the development environment

set -e

echo "=== TRUE ASI - RunPod Setup ==="
echo "Setting up GPU development environment..."

# Update system
apt-get update && apt-get upgrade -y

# Install dependencies
apt-get install -y \
    git \
    git-lfs \
    curl \
    wget \
    unzip \
    htop \
    nvtop \
    tmux \
    vim \
    python3-pip \
    nodejs \
    npm

# Install AWS CLI
pip3 install awscli boto3

# Install Git LFS
git lfs install

# Create workspace
mkdir -p /workspace/asi
cd /workspace/asi

# Clone master repository
echo "Cloning ASI-37-System-Master..."
git clone https://github.com/AICSSUPERVISOR/ASI-37-System-Master.git
cd ASI-37-System-Master

# Configure AWS (user will need to provide credentials)
echo ""
echo "=== AWS Configuration Required ==="
echo "Please run 'aws configure' and enter your credentials:"
echo "  AWS Access Key ID: AKIA5CT4P472DCMCF2H3"
echo "  AWS Secret Access Key: [Your secret key]"
echo "  Default region: us-east-1"
echo "  Default output format: json"
echo ""

# Create helper scripts
cat > /workspace/asi/sync-models.sh << 'SCRIPT'
#!/bin/bash
# Sync specific model repository
REPO=$1
S3_PREFIX=$2

if [ -z "$REPO" ] || [ -z "$S3_PREFIX" ]; then
    echo "Usage: ./sync-models.sh <repo-name> <s3-prefix>"
    echo "Example: ./sync-models.sh ASI-14-Models-Meta facebook/"
    exit 1
fi

cd /workspace/asi
git clone https://github.com/AICSSUPERVISOR/$REPO.git 2>/dev/null || cd $REPO && git pull
cd $REPO
git lfs install
git lfs track "*.bin" "*.safetensors" "*.pt" "*.pth" "*.ckpt"
aws s3 sync s3://asi-knowledge-base-898982995956/$S3_PREFIX . --exclude ".git/*"
git add -A
git commit -m "Sync from S3: $(date)"
git push origin main
SCRIPT
chmod +x /workspace/asi/sync-models.sh

# Create GPU test script
cat > /workspace/asi/test-gpu.py << 'PYTHON'
#!/usr/bin/env python3
import torch
print(f"PyTorch version: {torch.__version__}")
print(f"CUDA available: {torch.cuda.is_available()}")
if torch.cuda.is_available():
    print(f"CUDA version: {torch.version.cuda}")
    print(f"GPU count: {torch.cuda.device_count()}")
    for i in range(torch.cuda.device_count()):
        print(f"  GPU {i}: {torch.cuda.get_device_name(i)}")
        print(f"    Memory: {torch.cuda.get_device_properties(i).total_memory / 1e9:.1f} GB")
PYTHON
chmod +x /workspace/asi/test-gpu.py

echo ""
echo "=== Setup Complete ==="
echo ""
echo "Available commands:"
echo "  python3 /workspace/asi/test-gpu.py     - Test GPU availability"
echo "  /workspace/asi/sync-models.sh          - Sync a model repository"
echo "  cd /workspace/asi/ASI-37-System-Master - Access master repository"
echo ""
echo "Next steps:"
echo "1. Run 'aws configure' to set up AWS credentials"
echo "2. Run 'python3 /workspace/asi/test-gpu.py' to verify GPU"
echo "3. Use sync scripts to download models from S3"
