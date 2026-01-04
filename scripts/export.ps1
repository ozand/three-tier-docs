# Export Three-Tier Documentation Methodology to New Project
# This script copies universal templates from redis_wrapper to a new project

param(
    [Parameter(Mandatory = $true)]
    [string]$NewProjectPath,
    
    [Parameter(Mandatory = $false)]
    [string]$ProjectName = "MyProject"
)

Write-Host "`n==================================================" -ForegroundColor Cyan
Write-Host "  Export Three-Tier Documentation Methodology" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "From: redis_wrapper" -ForegroundColor White
Write-Host "To:   $NewProjectPath" -ForegroundColor White
Write-Host "Project: $ProjectName" -ForegroundColor White
Write-Host "==================================================`n" -ForegroundColor Cyan

# Validate source directory
if (!(Test-Path "docs\templates\_generic")) {
    Write-Host "❌ Error: docs\templates\_generic not found. Run from redis_wrapper root." -ForegroundColor Red
    exit 1
}

# Validate or create target directory
if (!(Test-Path $NewProjectPath)) {
    Write-Host "⚠️  Target directory does not exist: $NewProjectPath" -ForegroundColor Yellow
    $create = Read-Host "Create it? (y/n)"
    if ($create -ne "y") {
        Write-Host "❌ Cancelled" -ForegroundColor Red
        exit 1
    }
    New-Item -ItemType Directory -Path $NewProjectPath -Force | Out-Null
}

Write-Host "Step 1: Creating directory structure..." -ForegroundColor Green

# Create directory structure
$dirs = @(
    "docs\prd\features",
    "docs\prd\projects",
    "docs\prd\architecture",
    "docs\reports",
    "docs\guides",
    "docs\templates",
    "docs\deployment",
    "docs\architecture",
    "docs\integration",
    "docs\testing",
    ".github",
    "journals",
    "scripts"
)

foreach ($dir in $dirs) {
    $targetDir = Join-Path $NewProjectPath $dir
    if (!(Test-Path $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
        Write-Host "  ✓ Created: $dir" -ForegroundColor Gray
    }
}

Write-Host "`nStep 2: Copying universal templates..." -ForegroundColor Green

# Copy templates
$templateFiles = @(
    "PRD_FEATURE_TEMPLATE.md",
    "PRD_PROJECT_TEMPLATE.md",
    "ADR_TEMPLATE.md",
    "TASK_DoR_TEMPLATE.md",
    "TASK_DoD_TEMPLATE.md",
    "TASK_DIAGNOSIS_TEMPLATE.md"
)

foreach ($file in $templateFiles) {
    Copy-Item "docs\templates\_generic\$file" -Destination "$NewProjectPath\docs\templates\$file" -Force
    Write-Host "  ✓ Copied: $file" -ForegroundColor Gray
}

Write-Host "`nStep 3: Copying copilot instructions..." -ForegroundColor Green

# Copy copilot instructions template
Copy-Item "docs\templates\_generic\copilot-instructions_TEMPLATE.md" -Destination "$NewProjectPath\.github\copilot-instructions.md" -Force
Write-Host "  ✓ Copied: .github\copilot-instructions.md" -ForegroundColor Gray

Write-Host "`nStep 4: Copying PRD workflow documentation..." -ForegroundColor Green

# Copy PRD README
Copy-Item "docs\prd\README.md" -Destination "$NewProjectPath\docs\prd\README.md" -Force
Write-Host "  ✓ Copied: docs\prd\README.md" -ForegroundColor Gray

Write-Host "`nStep 5: Creating customization guide..." -ForegroundColor Green

# Create CUSTOMIZE.md with instructions
$customizeContent = @"
# Customization Checklist for $ProjectName

This project was initialized with the Three-Tier Documentation Hierarchy from redis_wrapper.

## Required Customizations

### 1. Edit `.github\copilot-instructions.md`

Replace these sections with your project specifics:

- [ ] **Project Overview**: Describe your architecture, tech stack, key components
- [ ] **Architecture: The Big Picture**: Explain your system design
- [ ] **Error Handling System**: Define your exception hierarchy
- [ ] **Testing Conventions**: Document your test setup
- [ ] **Critical Developer Workflows**: Document dev/build/deploy processes
- [ ] **Project-Specific Conventions**: Add your naming patterns, imports, configs
- [ ] **Critical Integration Points**: Document external APIs, databases, services
- [ ] **Security Critical**: Document auth, secrets management
- [ ] **Common Pitfalls**: Add mistakes specific to your project
- [ ] **Quick Reference Files**: Link to your key docs

**Find all sections marked**: ``[REPLACE THIS SECTION]``

### 2. Test the Workflow

Create your first TASK to verify the workflow:

``````powershell
# Copy DoR template
Copy-Item "docs\templates\TASK_DoR_TEMPLATE.md" -Destination "docs\reports\TASK1_DoR.md"

# Edit TASK1_DoR.md with your first task
# Implement the task
# Create DoD

Copy-Item "docs\templates\TASK_DoD_TEMPLATE.md" -Destination "docs\reports\TASK1_DoD.md"
``````

### 3. Create First PRD (Optional)

For complex features (3+ interdependent tasks):

``````powershell
# Copy Feature PRD template
Copy-Item "docs\templates\PRD_FEATURE_TEMPLATE.md" -Destination "docs\prd\features\your_feature_name.md"

# Fill in all sections
# Break down into TASKs
# Link TASKs back to PRD
``````

## Optional Enhancements

### File Organization Guide

Create `docs\guides\FILE_ORGANIZATION_GUIDE.md` adapted to your project structure.

### Journal Template

Create `journals\TEMPLATE.md` with your session log structure.

### Example PRD

Create 1-2 example PRDs for your domain to help team members.

## Resources

- **Full Export Guide**: See `docs\templates\_generic\README_EXPORT.md` in redis_wrapper
- **PRD Workflow**: See `docs\prd\README.md`
- **Source Project**: https://github.com/ozand/redis_wrapper

## Support

Questions about the methodology? Open an issue in redis_wrapper repo (tag: methodology).

---

**Exported from**: redis_wrapper (Three-Tier Documentation Hierarchy v1.0)  
**Export Date**: $(Get-Date -Format "yyyy-MM-dd HH:mm")  
**Target Project**: $ProjectName
"@

$customizePath = Join-Path $NewProjectPath "CUSTOMIZE_METHODOLOGY.md"
Set-Content -Path $customizePath -Value $customizeContent -Force
Write-Host "  ✓ Created: CUSTOMIZE_METHODOLOGY.md" -ForegroundColor Gray

Write-Host "`n==================================================" -ForegroundColor Green
Write-Host "  ✅ Export Complete!" -ForegroundColor Green
Write-Host "==================================================" -ForegroundColor Green

Write-Host "`nNext Steps:" -ForegroundColor Cyan
Write-Host "  1. cd $NewProjectPath" -ForegroundColor White
Write-Host "  2. Edit .github\copilot-instructions.md (replace [REPLACE THIS SECTION] markers)" -ForegroundColor White
Write-Host "  3. Read CUSTOMIZE_METHODOLOGY.md for detailed checklist" -ForegroundColor White
Write-Host "  4. Create your first TASK or PRD" -ForegroundColor White

Write-Host "`nFiles Copied:" -ForegroundColor Cyan
Write-Host "  📋 6 Templates (PRD, TASK, ADR)" -ForegroundColor White
Write-Host "  🤖 1 Copilot Instructions (base template)" -ForegroundColor White
Write-Host "  📘 1 PRD Workflow Guide" -ForegroundColor White
Write-Host "  ✅ 1 Customization Checklist" -ForegroundColor White

Write-Host "`nDocumentation:" -ForegroundColor Cyan
Write-Host "  Full Guide: docs\templates\_generic\README_EXPORT.md (in redis_wrapper)" -ForegroundColor White
Write-Host "  PRD Workflow: $NewProjectPath\docs\prd\README.md" -ForegroundColor White

Write-Host "`n" -ForegroundColor White
