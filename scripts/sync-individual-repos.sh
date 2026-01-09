#!/bin/bash
# TRUE ASI - Individual Repository Sync Scripts
# Use these to sync specific repositories from AWS S3

AWS_BUCKET="asi-knowledge-base-898982995956"
GITHUB_USER="AICSSUPERVISOR"

# Function to sync a single repository
sync_repo() {
    local repo=$1
    local s3_path=$2
    
    echo "=== Syncing $repo ==="
    
    # Clone if not exists
    if [ ! -d "$repo" ]; then
        git clone "git@github.com:$GITHUB_USER/$repo.git"
    fi
    
    cd "$repo"
    git lfs install
    git lfs track "*.bin" "*.safetensors" "*.pt" "*.pth" "*.ckpt" "*.h5" "*.onnx"
    
    # Sync from S3
    aws s3 sync "s3://$AWS_BUCKET/$s3_path" . --exclude ".git/*"
    
    # Commit and push
    git add -A
    git commit -m "Sync from AWS S3: $(date '+%Y-%m-%d %H:%M:%S')" || true
    git push origin main
    
    cd ..
    echo "=== Completed $repo ==="
}

# Repository mapping
declare -A REPO_MAP=(
    ["ASI-14-Models-Meta"]="facebook/"
    ["ASI-15-Models-EleutherAI"]="EleutherAI/"
    ["ASI-16-Models-Qwen"]="Qwen/"
    ["ASI-17-Models-BigScience"]="bigscience/"
    ["ASI-18-Models-Mistral"]="mistralai/"
    ["ASI-19-Models-Google"]="google/"
    ["ASI-20-Models-Microsoft"]="microsoft/"
    ["ASI-21-Models-Anthropic"]="anthropic/"
    ["ASI-22-Models-OpenAI"]="openai/"
    ["ASI-23-Models-Cohere"]="cohere/"
    ["ASI-24-Models-Stability"]="stabilityai/"
    ["ASI-25-Models-HuggingFace"]="models/"
    ["ASI-26-Training-Data"]="training_data/"
    ["ASI-27-Inference-Engines"]="inference/"
    ["ASI-28-Embeddings"]="embeddings/"
    ["ASI-29-Vector-Stores"]="vectors/"
    ["ASI-30-Agents-Core"]="agents/"
    ["ASI-31-Agents-Tools"]="tools/"
    ["ASI-32-Orchestration"]="orchestration/"
    ["ASI-33-Deployment"]="deployment/"
    ["ASI-34-Monitoring"]="monitoring/"
    ["ASI-35-Security"]="security/"
)

# Main
if [ "$1" == "--all" ]; then
    echo "Syncing all repositories..."
    for repo in "${!REPO_MAP[@]}"; do
        sync_repo "$repo" "${REPO_MAP[$repo]}"
    done
elif [ -n "$1" ]; then
    if [ -n "${REPO_MAP[$1]}" ]; then
        sync_repo "$1" "${REPO_MAP[$1]}"
    else
        echo "Unknown repository: $1"
        echo "Available repositories:"
        for repo in "${!REPO_MAP[@]}"; do
            echo "  $repo"
        done
    fi
else
    echo "Usage: $0 <repository-name> | --all"
    echo ""
    echo "Available repositories:"
    for repo in "${!REPO_MAP[@]}"; do
        echo "  $repo -> s3://$AWS_BUCKET/${REPO_MAP[$repo]}"
    done
fi
