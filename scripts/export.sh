#!/bin/bash
# Export Three-Tier Documentation Methodology to New Project
# Bash version of export.ps1

set -e

# Parse arguments
NEW_PROJECT_PATH="${1:-.}"
PROJECT_NAME="${2:-MyProject}"

echo ""
echo "=================================================="
echo "  Export Three-Tier Documentation Methodology"
echo "=================================================="
echo "From: three-tier-docs"
echo "To:   $NEW_PROJECT_PATH"
echo "Project: $PROJECT_NAME"
echo "=================================================="
echo ""

# Validate source directory
if [ ! -d "templates" ]; then
    echo "❌ Error: templates/ not found. Run from three-tier-docs root."
    exit 1
fi

# Validate or create target directory
if [ ! -d "$NEW_PROJECT_PATH" ]; then
    echo "⚠️  Target directory does not exist: $NEW_PROJECT_PATH"
    read -p "Create it? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "❌ Cancelled"
        exit 1
    fi
    mkdir -p "$NEW_PROJECT_PATH"
fi

echo "Step 1: Creating directory structure..."

# Create directory structure
DIRS=(
    "docs/prd/features"
    "docs/prd/projects"
    "docs/prd/architecture"
    "docs/reports"
    "docs/guides"
    "docs/templates"
    "docs/deployment"
    "docs/architecture"
    "docs/integration"
    "docs/testing"
    ".github"
    "journals"
    "scripts"
)

for dir in "${DIRS[@]}"; do
    mkdir -p "$NEW_PROJECT_PATH/$dir"
    echo "  ✓ Created: $dir"
done

echo ""
echo "Step 2: Copying universal templates..."

# Copy templates
cp templates/*.md "$NEW_PROJECT_PATH/docs/templates/"
echo "  ✓ Copied all templates"

echo ""
echo "Step 3: Copying copilot instructions..."

# Copy copilot instructions
cp templates/copilot-instructions_TEMPLATE.md "$NEW_PROJECT_PATH/.github/copilot-instructions.md"
echo "  ✓ Copied: .github/copilot-instructions.md"

echo ""
echo "Step 4: Copying PRD workflow documentation..."

# Copy PRD README
cp docs/prd/README.md "$NEW_PROJECT_PATH/docs/prd/README.md"
echo "  ✓ Copied: docs/prd/README.md"

echo ""
echo "Step 5: Creating customization guide..."

# Create CUSTOMIZE.md
cat > "$NEW_PROJECT_PATH/CUSTOMIZE_METHODOLOGY.md" << EOF
# Customization Checklist for $PROJECT_NAME

This project was initialized with the Three-Tier Documentation Hierarchy.

## Required Customizations

### 1. Edit \`.github/copilot-instructions.md\`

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

**Find all sections marked**: \`[REPLACE THIS SECTION]\`

### 2. Test the Workflow

Create your first TASK to verify the workflow:

\`\`\`bash
# Copy DoR template
cp docs/templates/TASK_DoR_TEMPLATE.md docs/reports/TASK1_DoR.md

# Edit TASK1_DoR.md with your first task
# Implement the task
# Create DoD

cp docs/templates/TASK_DoD_TEMPLATE.md docs/reports/TASK1_DoD.md
\`\`\`

### 3. Create First PRD (Optional)

For complex features (3+ interdependent tasks):

\`\`\`bash
# Copy Feature PRD template
cp docs/templates/PRD_FEATURE_TEMPLATE.md docs/prd/features/your_feature_name.md

# Fill in all sections
# Break down into TASKs
# Link TASKs back to PRD
\`\`\`

## Resources

- **Source**: https://github.com/ozand/three-tier-docs
- **PRD Workflow**: See \`docs/prd/README.md\`
- **Full Guide**: See \`.three-tier-docs/docs/EXPORT_GUIDE.md\`

---

**Exported from**: three-tier-docs v1.0.0
**Export Date**: $(date '+%Y-%m-%d %H:%M')
**Target Project**: $PROJECT_NAME
EOF

echo "  ✓ Created: CUSTOMIZE_METHODOLOGY.md"

echo ""
echo "=================================================="
echo "  ✅ Export Complete!"
echo "=================================================="
echo ""
echo "Next Steps:"
echo "  1. cd $NEW_PROJECT_PATH"
echo "  2. Edit .github/copilot-instructions.md (replace [REPLACE THIS SECTION] markers)"
echo "  3. Read CUSTOMIZE_METHODOLOGY.md for detailed checklist"
echo "  4. Create your first TASK or PRD"
echo ""
echo "Files Copied:"
echo "  📋 7 Templates (PRD, TASK, ADR)"
echo "  🤖 1 Copilot Instructions (base template)"
echo "  📘 1 PRD Workflow Guide"
echo "  ✅ 1 Customization Checklist"
echo ""
