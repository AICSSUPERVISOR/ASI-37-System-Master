#!/bin/bash
# TRUE ASI - Master Sync Script
# Syncs all 26 TB of AWS data to GitHub repositories
# Run this on a GPU instance with sufficient storage (RunPod recommended)

set -e

# Configuration
AWS_BUCKET="asi-knowledge-base-898982995956"
GITHUB_USER="AICSSUPERVISOR"
WORK_DIR="/workspace/asi-backup"
GIT_LFS_THRESHOLD="50M"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}=== TRUE ASI - Master Sync System ===${NC}"
echo "AWS Bucket: $AWS_BUCKET"
echo "GitHub User: $GITHUB_USER"
echo "Work Directory: $WORK_DIR"
echo ""

# Check prerequisites
check_prerequisites() {
    echo -e "${YELLOW}Checking prerequisites...${NC}"
    
    # Check AWS CLI
    if ! command -v aws &> /dev/null; then
        echo -e "${RED}AWS CLI not found. Installing...${NC}"
        pip install awscli
    fi
    
    # Check Git LFS
    if ! command -v git-lfs &> /dev/null; then
        echo -e "${RED}Git LFS not found. Installing...${NC}"
        apt-get update && apt-get install -y git-lfs
        git lfs install
    fi
    
    # Check AWS credentials
    if ! aws sts get-caller-identity &> /dev/null; then
        echo -e "${RED}AWS credentials not configured. Please run 'aws configure'${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}Prerequisites OK${NC}"
}

# Create work directory
setup_workspace() {
    echo -e "${YELLOW}Setting up workspace...${NC}"
    mkdir -p "$WORK_DIR"
    cd "$WORK_DIR"
}

# Sync a specific S3 prefix to a GitHub repo
sync_to_repo() {
    local repo_name=$1
    local s3_prefix=$2
    local description=$3
    
    echo -e "${YELLOW}Syncing $repo_name from s3://$AWS_BUCKET/$s3_prefix${NC}"
    
    # Clone or update repo
    if [ -d "$repo_name" ]; then
        cd "$repo_name"
        git pull origin main
    else
        git clone "git@github.com:$GITHUB_USER/$repo_name.git" || \
        git clone "https://github.com/$GITHUB_USER/$repo_name.git"
        cd "$repo_name"
    fi
    
    # Initialize Git LFS
    git lfs install
    git lfs track "*.bin" "*.safetensors" "*.pt" "*.pth" "*.ckpt" "*.h5" "*.onnx" "*.pkl"
    
    # Sync from S3
    aws s3 sync "s3://$AWS_BUCKET/$s3_prefix" . --exclude ".git/*"
    
    # Add and commit
    git add -A
    git commit -m "Sync from AWS S3: $(date '+%Y-%m-%d %H:%M:%S')" || true
    git push origin main
    
    cd "$WORK_DIR"
    echo -e "${GREEN}Completed: $repo_name${NC}"
}

# Main sync function
main() {
    check_prerequisites
    setup_workspace
    
    echo -e "${GREEN}=== Starting Full Sync ===${NC}"
    echo "Total data to sync: ~26 TB"
    echo ""
    
    # Model repositories
    sync_to_repo "ASI-14-Models-Meta" "facebook/" "Meta/Facebook Models"
    sync_to_repo "ASI-15-Models-EleutherAI" "EleutherAI/" "EleutherAI Models"
    sync_to_repo "ASI-16-Models-Qwen" "Qwen/" "Qwen Models"
    sync_to_repo "ASI-17-Models-BigScience" "bigscience/" "BigScience Models"
    sync_to_repo "ASI-18-Models-Mistral" "mistralai/" "Mistral AI Models"
    sync_to_repo "ASI-19-Models-Google" "google/" "Google Models"
    sync_to_repo "ASI-20-Models-Microsoft" "microsoft/" "Microsoft Models"
    sync_to_repo "ASI-21-Models-Anthropic" "anthropic/" "Anthropic Models"
    sync_to_repo "ASI-22-Models-OpenAI" "openai/" "OpenAI Models"
    sync_to_repo "ASI-23-Models-Cohere" "cohere/" "Cohere Models"
    sync_to_repo "ASI-24-Models-Stability" "stabilityai/" "Stability AI Models"
    sync_to_repo "ASI-25-Models-HuggingFace" "models/" "HuggingFace Models"
    
    # Data repositories
    sync_to_repo "ASI-26-Training-Data" "training_data/" "Training Datasets"
    sync_to_repo "ASI-27-Inference-Engines" "inference/" "Inference Engines"
    sync_to_repo "ASI-28-Embeddings" "embeddings/" "Embedding Models"
    sync_to_repo "ASI-29-Vector-Stores" "vectors/" "Vector Stores"
    
    # Agent repositories
    sync_to_repo "ASI-30-Agents-Core" "agents/" "Agent Core"
    sync_to_repo "ASI-31-Agents-Tools" "tools/" "Agent Tools"
    sync_to_repo "ASI-32-Orchestration" "orchestration/" "Orchestration"
    sync_to_repo "ASI-33-Deployment" "deployment/" "Deployment"
    sync_to_repo "ASI-34-Monitoring" "monitoring/" "Monitoring"
    sync_to_repo "ASI-35-Security" "security/" "Security"
    
    # System repositories
    sync_to_repo "ASI-36-EBS-Volumes" "ebs_backup/" "EBS Volumes"
    sync_to_repo "ASI-37-System-Master" "system/" "System Master"
    
    echo -e "${GREEN}=== Sync Complete ===${NC}"
    echo "All repositories have been synced from AWS S3"
}

# Run main function
main "$@"
