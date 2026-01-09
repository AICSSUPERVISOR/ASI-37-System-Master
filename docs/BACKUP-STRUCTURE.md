# AWS to GitHub Backup Structure

## Overview

Total AWS Data: **26 TB**
- S3 Knowledge Base: 15.76 TB (1,272,805 objects)
- EBS Volumes: 10.4 TB (7 volumes)

GitHub Limit: 100 GB per repository (with Git LFS)

**Strategy:** Create structured repositories with manifests, metadata, and download scripts. Large binary files stored in S3 with Git LFS pointers or download scripts.

---

## Repository Structure

### Existing Repositories (Keep)
| Repo | Purpose | Size |
|------|---------|------|
| true-asi-system | Main ASI system code | 85 MB |
| asi-knowledge-base-v2 | Knowledge base exports | 11.8 MB |
| TRUE-ASI-Frontend | Frontend application | ~5 MB |
| TRUE-ASI-Backend | Backend services | ~2 MB |
| ASI-11-Infrastructure | AWS Infrastructure configs | ~1 MB |
| ASI-12-SageMaker | ML Pipeline configs | ~1 MB |
| ASI-13-Bedrock-Models | Bedrock model catalog | ~1 MB |

### New Repositories (To Create)

#### Model Repositories (S3 models/)
| Repo | S3 Path | Size | Contents |
|------|---------|------|----------|
| ASI-14-Models-Meta | facebook/ | 157 GB | Llama, OPT models |
| ASI-15-Models-EleutherAI | EleutherAI/ | 77 GB | GPT-Neo, GPT-J |
| ASI-16-Models-Qwen | Qwen/ | 51 GB | Qwen models |
| ASI-17-Models-BigScience | bigscience/ | 36 GB | BLOOM |
| ASI-18-Models-Google | google/ | 15 GB | T5, PaLM |
| ASI-19-Models-Stability | stabilityai/ | 8.7 GB | Stable Diffusion |
| ASI-20-Models-NVIDIA | nvidia/ | 6.5 GB | Megatron |
| ASI-21-Models-OpenAI | openai/ | 1.1 GB | Whisper, CLIP |
| ASI-22-Models-Sentence | sentence-transformers/ | 932 MB | Embeddings |
| ASI-23-Models-LLM | llm-models/ | 2.9 GB | Misc LLMs |
| ASI-24-Models-Main | models/ | 380 GB | 176 model folders |

#### System Repositories
| Repo | S3 Path | Contents |
|------|---------|----------|
| ASI-25-Agents | agents/ | Agent configurations |
| ASI-26-Training-Data | training-data/, datasets/ | Training datasets |
| ASI-27-Knowledge | knowledge-base/ | Knowledge documents |
| ASI-28-Code | code/, scripts/ | Code and scripts |
| ASI-29-System | true-asi-system/, s7_complete_system/ | System snapshots |
| ASI-30-Ultimate-Agents | ultimate_agents_v9-v17/ | Agent versions |
| ASI-31-Self-Improvement | self_improvement/, self_replication_system/ | Self-improvement |
| ASI-32-Hivemind | hivemind/, multi_agent/, coordination/ | Multi-agent |
| ASI-33-Safety | safety-frameworks/, verification/ | Safety systems |
| ASI-34-Logs | logs/, reports/, stats/ | Logs and reports |

#### EBS Volume Repositories
| Repo | Volume | Size | Contents |
|------|--------|------|----------|
| ASI-35-EBS-LLM-Prod | vol-034a9046d6f761375 | 5 TB | LLM Production |
| ASI-36-EBS-LLM-Dev | vol-0951d6d2878183bc7 | 5 TB | LLM Development |
| ASI-37-EBS-S7 | vol-0a2616c74598e3358 | 500 GB | S-7 Downloader |

---

## Repository Contents

Each repository will contain:

```
ASI-XX-Category/
├── README.md           # Description and usage
├── MANIFEST.json       # Complete file listing with checksums
├── METADATA.json       # Size, count, last updated
├── scripts/
│   ├── download.sh     # Download from S3
│   ├── upload.sh       # Upload to S3
│   └── sync.sh         # Bidirectional sync
├── config/
│   └── aws-paths.json  # S3 bucket and prefix mapping
└── samples/            # Sample files (if applicable)
```

---

## Execution Plan

### Phase 1: Create Repositories
1. Create all ASI-14 through ASI-37 repositories on GitHub
2. Initialize with README and basic structure

### Phase 2: Generate Manifests
1. For each S3 prefix, generate MANIFEST.json with:
   - File path
   - Size
   - Last modified
   - MD5 checksum
   - S3 URI

### Phase 3: Create Scripts
1. Download scripts using AWS CLI
2. Upload scripts for backup
3. Sync scripts for automation

### Phase 4: Push to GitHub
1. Push all repository structures
2. Verify accessibility

---

## Total Repositories: 37

| Range | Category | Count |
|-------|----------|-------|
| 1-10 | Existing | 10 |
| 11-13 | Infrastructure | 3 |
| 14-24 | Models | 11 |
| 25-34 | System | 10 |
| 35-37 | EBS | 3 |
