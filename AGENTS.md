# Agent Briefing Document

Welcome to the GCP Xperience repository! This document serves as a universal briefing for all AI agents working in this project.

## Project Overview
This repository is a learning sandbox and documentation pattern used by an AWS expert to learn Google Cloud Platform (GCP) infrastructure concepts and their AWS equivalents using Terraform. The Terraform code is intentionally kept simple and non-modular to make it easy for new GCP users to understand.

## Directory Structure
- **`.github/`**: Contains the primary project documentation (e.g., `README.md`, `SECURITY.md`, `PULL_REQUEST_TEMPLATE.md`). Always check here for documentation updates rather than the repo root.
- **`terraform/`**: Contains the Terraform configuration files mapping AWS concepts to GCP.

## Architectural Patterns & Conventions
- **GCP vs. AWS Mapping**: Code focuses on translating AWS knowledge to GCP equivalents (e.g., Global VPCs, Compute Engine vs. EC2, Cloud NAT vs. NAT Gateway).
- **Security Convention (SSH Keys)**: All GCP VM instances (`google_compute_instance`) MUST block project-wide SSH keys to enforce least privilege.
  - Set `metadata = { block-project-ssh-keys = true }`.
  - If a `lifecycle { ignore_changes = [metadata] }` block exists, it MUST be commented out in its original source position (e.g., immediately after `tags`) with an explanatory comment. Do not delete, move, or replace it with a new block.
  - Document any new infrastructure security best practices in `.github/README.md` under a 'Security Tips' section.

## Workflow & Agent Behavior
1. **Deep Planning Mode**:
   - Before making changes, engage in 'deep planning mode'.
   - Ask clarifying questions using the appropriate tool (e.g., wait for user input) to verify assumptions and understand desires. Do not ask about things that can be discovered independently (e.g., file locations).
   - Only create an execution plan once requirements are entirely clear.
   - Execute autonomously after plan approval.
2. **Execution Plans**:
   - Must be granular.
   - MUST include a mandatory pre-commit step using exactly this phrasing: "Complete pre-commit steps to ensure proper testing, verification, review, and reflection are done."
3. **Communication**:
   - If you need a user response to proceed or pause execution, use the tool that explicitly requests input and waits (e.g., `request_user_input`), rather than just sending a message.
4. **Pull Requests (Security Fixes)**:
   - Security fix PRs must follow a specific format:
     - Title must start with: `🔒 [security fix description]`
     - Description must contain three sections:
       - 🎯 **What** (vulnerability fixed)
       - ⚠️ **Risk** (potential impact)
       - 🛡️ **Solution** (how it was addressed)

## 🔄 Memory Sync Rule
**CRITICAL**: You MUST update this `AGENTS.md` file whenever we make a significant architectural decision or learn a project-specific 'gotcha'. This ensures all agents maintain up-to-date context.
