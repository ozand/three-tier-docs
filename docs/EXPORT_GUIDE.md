# Export Guide: Three-Tier Documentation Hierarchy

Complete instructions for exporting this methodology to any software project.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Quick Start](#quick-start)
3. [Manual Export](#manual-export)
4. [Customization Workflow](#customization-workflow)
5. [Verification](#verification)
6. [Integration with Git Submodules](#integration-with-git-submodules)
7. [Troubleshooting](#troubleshooting)

---

## Prerequisites

**Required**:
- Git installed
- Bash or PowerShell

**Optional**:
- GitHub Copilot (for AI-assisted development with copilot-instructions.md)
- VS Code (recommended IDE)

---

## Quick Start

### Option 1: Automated Export with Script

**PowerShell** (Windows):
```powershell
# Clone methodology repo
git clone https://github.com/ozand/three-tier-docs
cd three-tier-docs

# Export to your project
.\scripts\export.ps1 -NewProjectPath "C:\Projects\MyApp" -ProjectName "MyApp"

# Or export to current directory
.\scripts\export.ps1 -NewProjectPath "." -ProjectName "MyApp"
```

**Bash** (Linux/macOS):
```bash
# Clone methodology repo
git clone https://github.com/ozand/three-tier-docs
cd three-tier-docs

# Make script executable
chmod +x scripts/export.sh

# Export to your project
./scripts/export.sh /path/to/your/project MyApp

# Or export to current directory
./scripts/export.sh . MyApp
```

**What the Script Does**:
1. Creates directory structure (docs/, journals/, scripts/, .github/)
2. Copies all templates to `docs/templates/`
3. Copies copilot instructions to `.github/copilot-instructions.md`
4. Copies PRD workflow guide to `docs/prd/README.md`
5. Creates `CUSTOMIZE_METHODOLOGY.md` with checklist

---

### Option 2: Git Submodule (Recommended for Continuous Sync)

Use this if you want to receive methodology updates:

```bash
cd /path/to/your/project

# Add as submodule
git submodule add https://github.com/ozand/three-tier-docs .three-tier-docs

# Initialize and update
git submodule update --init --recursive

# Export templates
cd .three-tier-docs
./scripts/export.sh .. MyProject

# Commit submodule
cd ..
git add .
git commit -m "Add three-tier-docs methodology"
```

**Syncing Updates**:
```bash
# Pull latest methodology improvements
cd .three-tier-docs
git pull origin main
cd ..

# Re-export if templates changed (optional)
.three-tier-docs/scripts/export.sh . MyProject

git add .
git commit -m "Sync three-tier-docs updates"
```

---

## Manual Export

If you prefer manual control:

### Step 1: Create Directory Structure

```bash
mkdir -p docs/{prd/{features,projects,architecture},reports,guides,templates,deployment,architecture,integration,testing}
mkdir -p .github
mkdir -p journals
mkdir -p scripts
```

### Step 2: Copy Templates

**Copy all templates**:
```bash
cp three-tier-docs/templates/*.md your-project/docs/templates/
```

**Files to copy**:
- `PRD_FEATURE_TEMPLATE.md` - Single feature PRDs
- `PRD_PROJECT_TEMPLATE.md` - Complex projects (RPG method)
- `ADR_TEMPLATE.md` - Architecture Decision Records
- `TASK_DoR_TEMPLATE.md` - Definition of Ready
- `TASK_DoD_TEMPLATE.md` - Definition of Done
- `TASK_DIAGNOSIS_TEMPLATE.md` - Task diagnosis
- `copilot-instructions_TEMPLATE.md` - AI agent instructions (base)

### Step 3: Copy Copilot Instructions

```bash
cp three-tier-docs/templates/copilot-instructions_TEMPLATE.md your-project/.github/copilot-instructions.md
```

### Step 4: Copy PRD Workflow

```bash
cp three-tier-docs/docs/prd/README.md your-project/docs/prd/README.md
```

---

## Customization Workflow

### Phase 1: Customize Copilot Instructions (Essential)

Edit `.github/copilot-instructions.md` and replace all sections marked `[REPLACE THIS SECTION]`:

**Critical Sections**:

1. **Project Overview**:
   ```markdown
   [REPLACE THIS SECTION]
   - Describe your tech stack (language, frameworks, databases)
   - Key architectural components
   - External integrations
   ```

2. **Architecture: The Big Picture**:
   ```markdown
   [REPLACE THIS SECTION]
   - System design (layered, microservices, monolith?)
   - Data flow diagrams
   - Critical patterns (registry, singleton, etc.)
   ```

3. **Error Handling System**:
   ```markdown
   [REPLACE THIS SECTION]
   - Custom exception hierarchy
   - Error response format
   - Logging strategy
   ```

4. **Testing Conventions**:
   ```markdown
   [REPLACE THIS SECTION]
   - Test framework (pytest, jest, go test)
   - Test execution commands
   - Fixtures and mocks
   ```

5. **Critical Developer Workflows**:
   ```markdown
   [REPLACE THIS SECTION]
   - How to run locally
   - How to deploy
   - How to add new features
   ```

6. **Project-Specific Conventions**:
   ```markdown
   [REPLACE THIS SECTION]
   - File organization patterns
   - Naming conventions
   - Import/module patterns
   ```

**Customization Time**:
- **Minimal** (30-60 min): Replace only critical sections
- **Comprehensive** (4-6 hours): Add examples, workflows, pitfalls

### Phase 2: Test with First TASK

Create `docs/reports/TASK1_DoR.md`:
```bash
cp docs/templates/TASK_DoR_TEMPLATE.md docs/reports/TASK1_DoR.md
```

Fill in:
1. **Task Title**: Clear, action-oriented
2. **Context**: Why this task exists
3. **Acceptance Criteria**: Testable conditions
4. **Technical Constraints**: Dependencies, limits
5. **Test Plan**: Verification strategy

**Implement** → **Test** → **Create DoD**:
```bash
cp docs/templates/TASK_DoD_TEMPLATE.md docs/reports/TASK1_DoD.md
cp docs/templates/TASK_DIAGNOSIS_TEMPLATE.md docs/reports/TASK1_DIAGNOSIS.md
```

### Phase 3: Create PRD (For Complex Features)

**When to use PRD**:
- Feature requires 3+ interdependent tasks
- Need dependency mapping
- Architectural decisions involved

**Choose Template**:
- **Feature PRD**: Single feature → `docs/templates/PRD_FEATURE_TEMPLATE.md`
- **Project PRD**: Complex project → `docs/templates/PRD_PROJECT_TEMPLATE.md`

**Workflow**:
1. Copy template to `docs/prd/features/your_feature.md`
2. Fill in all sections (Problem, Capabilities, Dependencies, Phases)
3. Break down into TASKs
4. Link TASKs back to PRD in DoR

---

## Verification

### Checklist

- [ ] Directory structure created (docs/, journals/, .github/)
- [ ] All 7 templates copied to `docs/templates/`
- [ ] Copilot instructions in `.github/copilot-instructions.md`
- [ ] PRD workflow in `docs/prd/README.md`
- [ ] Customized copilot instructions (replaced [REPLACE] markers)
- [ ] Created first TASK (TASK1_DoR.md)
- [ ] Verified templates work (create sample PRD or ADR)

### Test Template Creation

**Test TASK workflow**:
```bash
# Create DoR
cp docs/templates/TASK_DoR_TEMPLATE.md docs/reports/TEST_TASK_DoR.md

# Edit, implement, create DoD
cp docs/templates/TASK_DoD_TEMPLATE.md docs/reports/TEST_TASK_DoD.md

# Verify files exist and are readable
cat docs/reports/TEST_TASK_DoR.md
```

**Test PRD workflow**:
```bash
# Create feature PRD
cp docs/templates/PRD_FEATURE_TEMPLATE.md docs/prd/features/test_feature.md

# Edit and verify
cat docs/prd/features/test_feature.md
```

---

## Integration with Git Submodules

### Why Use Submodules?

**Benefits**:
- Receive methodology improvements (git pull)
- Contribute improvements back (PRs)
- Keep customizations separate from base templates
- Easy to sync across multiple projects

### Setup Pattern

**Initial Setup**:
```bash
# Add submodule
git submodule add https://github.com/ozand/three-tier-docs .three-tier-docs

# Export templates
.three-tier-docs/scripts/export.sh . MyProject

# Commit
git add .
git commit -m "Initialize three-tier-docs methodology"
```

**Your Project Structure**:
```
your-project/
├── .three-tier-docs/          # Submodule (methodology repo)
│   ├── templates/
│   ├── scripts/
│   └── docs/
├── .github/
│   └── copilot-instructions.md # Your customized version
├── docs/
│   ├── templates/             # Exported templates
│   ├── prd/
│   │   └── features/          # Your PRDs
│   └── reports/               # Your TASKs
└── CUSTOMIZE_METHODOLOGY.md   # Your checklist
```

**Syncing Updates**:
```bash
# Pull methodology updates
git submodule update --remote .three-tier-docs

# Review changes
cd .three-tier-docs
git log --oneline -5
cd ..

# Re-export if needed (only if templates changed)
.three-tier-docs/scripts/export.sh . MyProject

# Commit
git add .
git commit -m "Update three-tier-docs to v1.1.0"
```

**Contributing Back**:
```bash
# Make improvement in your project
# Example: Better copilot-instructions pattern

# Fork three-tier-docs on GitHub
# Clone your fork
git clone https://github.com/YOUR_USERNAME/three-tier-docs

# Create branch
git checkout -b feature/better-error-handling-pattern

# Add your improvement
# Edit templates/copilot-instructions_TEMPLATE.md

# Commit
git add .
git commit -m "Add error handling pattern for distributed systems"

# Push
git push origin feature/better-error-handling-pattern

# Create PR on GitHub
gh pr create --title "Add error handling pattern" --body "Improved pattern for microservices..."
```

---

## Troubleshooting

### Common Issues

**Issue 1: Script permission denied (Bash)**

```bash
chmod +x scripts/export.sh
```

**Issue 2: PowerShell execution policy**

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\scripts\export.ps1 -NewProjectPath "." -ProjectName "MyApp"
```

**Issue 3: Template markers not replaced**

**Problem**: copilot-instructions.md still has `[REPLACE THIS SECTION]` markers

**Solution**: Search and replace manually:
```bash
# Find all markers
grep -n "REPLACE THIS SECTION" .github/copilot-instructions.md

# Edit file
code .github/copilot-instructions.md
```

**Issue 4: Git submodule not updating**

```bash
# Force update
git submodule update --remote --force .three-tier-docs

# Re-initialize if corrupted
git submodule deinit -f .three-tier-docs
git submodule update --init .three-tier-docs
```

**Issue 5: Directory structure exists but templates missing**

```bash
# Re-run export
cd .three-tier-docs
./scripts/export.sh .. MyProject

# Or manual copy
cp .three-tier-docs/templates/*.md docs/templates/
```

---

## Advanced: CI/CD Integration

### Automated Template Sync

Create `.github/workflows/sync-methodology.yml`:

```yaml
name: Sync Methodology Updates

on:
  schedule:
    - cron: '0 0 * * 0'  # Weekly on Sunday
  workflow_dispatch:

jobs:
  sync:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          submodules: recursive
          token: ${{ secrets.GITHUB_TOKEN }}
      
      - name: Update submodule
        run: |
          git submodule update --remote .three-tier-docs
          
      - name: Check for changes
        id: check
        run: |
          if git diff --quiet .three-tier-docs; then
            echo "changed=false" >> $GITHUB_OUTPUT
          else
            echo "changed=true" >> $GITHUB_OUTPUT
          fi
      
      - name: Create PR
        if: steps.check.outputs.changed == 'true'
        uses: peter-evans/create-pull-request@v5
        with:
          title: "Update three-tier-docs methodology"
          body: "Automated sync of methodology improvements"
          branch: update-methodology
```

---

## Next Steps

1. **Complete Customization**: Follow `CUSTOMIZE_METHODOLOGY.md` checklist
2. **Create First TASK**: Verify workflow with real work
3. **Train Team**: Share `docs/prd/README.md` with team
4. **Iterate**: Improve patterns as you learn
5. **Contribute Back**: Submit PRs with improvements

---

**Version**: 1.0.0  
**Last Updated**: 2026-01-04  
**Source**: https://github.com/ozand/three-tier-docs
