# Customization Guide: Adapting Three-Tier Docs to Your Stack

How to customize this methodology for different tech stacks, team sizes, and project types.

## Table of Contents

1. [Customization Strategies](#customization-strategies)
2. [Tech Stack Adaptations](#tech-stack-adaptations)
3. [Team Size Variations](#team-size-variations)
4. [Project Type Patterns](#project-type-patterns)
5. [Template Customization](#template-customization)
6. [Copilot Instructions Deep Dive](#copilot-instructions-deep-dive)

---

## Customization Strategies

### Minimal Customization (30-60 minutes)

**Goal**: Get started quickly with essential changes

**Focus Areas**:
1. **Project Overview** (15 min)
   - Tech stack (language, framework, database)
   - Key components (3-5 main modules)
   - External integrations (APIs, services)

2. **Critical Developer Workflows** (15 min)
   - How to run locally
   - How to deploy
   - How to run tests

3. **Project-Specific Conventions** (15 min)
   - File organization
   - Naming patterns
   - Import conventions

4. **Quick Reference Files** (15 min)
   - Link to README
   - Link to architecture docs
   - Link to API docs

**Skip for Now**:
- Detailed error handling patterns
- Complete testing strategies
- Comprehensive pitfalls list

**When to Use**: 
- New projects (< 3 months old)
- Small teams (1-3 developers)
- Simple architecture (monolith, < 5 services)

---

### Comprehensive Customization (4-6 hours)

**Goal**: Maximize methodology value for established projects

**Focus Areas**:
1. **Architecture Documentation** (1-2 hours)
   - Three-layer design explanation
   - Data flow diagrams
   - Critical architectural decisions
   - Design patterns used

2. **Error Handling System** (45 min)
   - Custom exception hierarchy
   - Error response format
   - Logging strategy
   - DEBUG mode behavior

3. **Testing Conventions** (45 min)
   - Test framework details
   - Fixture patterns
   - Mock strategies
   - Test execution commands

4. **Integration Points** (45 min)
   - External API patterns
   - Database access patterns
   - Message queue patterns
   - Authentication flow

5. **Common Pitfalls** (45 min)
   - Known mistakes
   - Anti-patterns to avoid
   - Debugging strategies

**When to Use**:
- Established projects (> 6 months)
- Medium to large teams (4+ developers)
- Complex architecture (microservices, distributed)
- Onboarding new developers frequently

---

## Tech Stack Adaptations

### React + Next.js

**copilot-instructions.md Sections**:

```markdown
## Project Overview

Next.js 14 application with App Router, TypeScript, TailwindCSS, and tRPC.

**Key Components**:
- Frontend: React Server Components + Client Components
- Backend: API Routes + tRPC procedures
- Database: Prisma + PostgreSQL
- Auth: NextAuth.js with JWT
- Deployment: Vercel

**Directory Structure**:
- `app/`: App Router pages and layouts
- `components/`: Reusable React components
- `server/`: tRPC routers and procedures
- `lib/`: Utility functions and configs
- `prisma/`: Database schema and migrations

## Critical Developer Workflows

### Running Locally
\`\`\`bash
# Install dependencies
pnpm install

# Run dev server
pnpm dev  # http://localhost:3000

# Run with database
docker-compose up -d postgres
pnpm prisma db push
pnpm dev
\`\`\`

### Adding New Feature
1. Create tRPC procedure in `server/routers/`
2. Add React component in `components/`
3. Create page in `app/`
4. Add tests in `__tests__/`

## Project-Specific Conventions

### Component Patterns
- Server Components: Default for pages and layouts
- Client Components: Use `'use client'` for interactivity
- Naming: PascalCase for components, camelCase for utilities

### tRPC Procedures
\`\`\`typescript
// server/routers/users.ts
export const usersRouter = router({
  getById: publicProcedure
    .input(z.object({ id: z.string() }))
    .query(async ({ ctx, input }) => {
      return ctx.prisma.user.findUnique({ where: { id: input.id } });
    }),
});
\`\`\`

## Error Handling System

### Client-Side Errors
\`\`\`typescript
// lib/errors.ts
export class APIError extends Error {
  constructor(public code: string, message: string) {
    super(message);
    this.name = 'APIError';
  }
}

// Usage in tRPC
throw new TRPCError({ code: 'NOT_FOUND', message: 'User not found' });
\`\`\`

### Error Boundaries
\`\`\`typescript
// app/error.tsx
'use client';
export default function Error({ error, reset }: ErrorProps) {
  return (
    <div>
      <h2>Something went wrong!</h2>
      <button onClick={reset}>Try again</button>
    </div>
  );
}
\`\`\`
```

**PRD Adaptations**:
- **Capabilities**: Focus on user stories and component hierarchy
- **Technical Constraints**: Browser compatibility, SSR limitations
- **Dependencies**: Frontend-backend API contracts

---

### Go Microservice

**copilot-instructions.md Sections**:

```markdown
## Project Overview

Go microservice with gRPC, Protocol Buffers, PostgreSQL, and Kubernetes deployment.

**Key Components**:
- API: gRPC services with Protobuf definitions
- Business Logic: Domain-driven design with aggregates
- Database: PostgreSQL with pgx driver
- Messaging: NATS for event streaming
- Observability: OpenTelemetry + Prometheus + Jaeger

**Directory Structure** (Standard Go Layout):
- `cmd/server/`: Main application entry
- `internal/`: Private application code
  - `api/`: gRPC handlers
  - `domain/`: Business logic and entities
  - `repository/`: Database access
  - `service/`: Service layer
- `pkg/`: Public libraries
- `proto/`: Protobuf definitions

## Critical Developer Workflows

### Running Locally
\`\`\`bash
# Install dependencies
go mod download

# Generate proto code
make proto

# Run server
go run cmd/server/main.go

# With Docker Compose
docker-compose up
\`\`\`

### Adding New gRPC Method
1. Define in `proto/*.proto`
2. Generate code: `make proto`
3. Implement handler in `internal/api/`
4. Add service layer in `internal/service/`
5. Add tests in `*_test.go`

## Project-Specific Conventions

### Error Handling
\`\`\`go
// internal/domain/errors.go
type DomainError struct {
    Code    string
    Message string
    Cause   error
}

func (e *DomainError) Error() string {
    return fmt.Sprintf("%s: %s", e.Code, e.Message)
}

// Usage
if user == nil {
    return nil, &DomainError{
        Code:    "USER_NOT_FOUND",
        Message: "User does not exist",
    }
}
\`\`\`

### Repository Pattern
\`\`\`go
// internal/repository/user.go
type UserRepository interface {
    FindByID(ctx context.Context, id uuid.UUID) (*domain.User, error)
    Save(ctx context.Context, user *domain.User) error
}

type postgresUserRepository struct {
    db *pgxpool.Pool
}

func (r *postgresUserRepository) FindByID(ctx context.Context, id uuid.UUID) (*domain.User, error) {
    var user domain.User
    err := r.db.QueryRow(ctx, "SELECT * FROM users WHERE id = $1", id).Scan(&user)
    if err == pgx.ErrNoRows {
        return nil, &DomainError{Code: "USER_NOT_FOUND"}
    }
    return &user, err
}
\`\`\`

## Testing Conventions

### Unit Tests
\`\`\`go
// internal/service/user_test.go
func TestUserService_GetByID(t *testing.T) {
    repo := &mockUserRepository{}
    svc := NewUserService(repo)
    
    user, err := svc.GetByID(context.Background(), testUUID)
    
    assert.NoError(t, err)
    assert.Equal(t, "John", user.Name)
}
\`\`\`

### Integration Tests
\`\`\`bash
# Run with test database
docker-compose -f docker-compose.test.yml up -d
go test ./... -tags=integration
\`\`\`
```

---

### Python ML Pipeline

**copilot-instructions.md Sections**:

```markdown
## Project Overview

Machine learning pipeline with FastAPI serving, MLflow tracking, and Airflow orchestration.

**Key Components**:
- Training: PyTorch models with Hydra configs
- Serving: FastAPI with Pydantic schemas
- Tracking: MLflow for experiments
- Orchestration: Apache Airflow DAGs
- Storage: S3 for models, PostgreSQL for metadata

**Directory Structure**:
- `src/models/`: Model architectures
- `src/training/`: Training scripts
- `src/api/`: FastAPI endpoints
- `src/pipelines/`: Data processing
- `dags/`: Airflow DAGs
- `configs/`: Hydra configs
- `notebooks/`: Jupyter experiments

## Critical Developer Workflows

### Training Model
\`\`\`bash
# Activate environment
conda activate ml-pipeline

# Run training
python src/training/train.py experiment=baseline

# With Hydra overrides
python src/training/train.py \
  experiment=baseline \
  model.learning_rate=0.001 \
  data.batch_size=64
\`\`\`

### Serving Model
\`\`\`bash
# Start API server
uvicorn src.api.main:app --reload --port 8000

# Test prediction
curl -X POST http://localhost:8000/predict \
  -H "Content-Type: application/json" \
  -d '{"features": [1.0, 2.0, 3.0]}'
\`\`\`

## Project-Specific Conventions

### Experiment Tracking
\`\`\`python
# src/training/train.py
import mlflow

with mlflow.start_run():
    mlflow.log_params({
        "learning_rate": config.model.learning_rate,
        "batch_size": config.data.batch_size,
    })
    
    # Training loop
    for epoch in range(epochs):
        loss = train_epoch(model, dataloader)
        mlflow.log_metric("train_loss", loss, step=epoch)
    
    # Save model
    mlflow.pytorch.log_model(model, "model")
\`\`\`

### API Schema
\`\`\`python
# src/api/schemas.py
from pydantic import BaseModel

class PredictionRequest(BaseModel):
    features: list[float]
    model_version: str = "latest"

class PredictionResponse(BaseModel):
    prediction: float
    confidence: float
    model_version: str
\`\`\`

## Error Handling System

### Custom Exceptions
\`\`\`python
# src/core/errors.py
class ModelNotFoundError(Exception):
    """Model version not found in registry"""
    pass

class PredictionError(Exception):
    """Error during model inference"""
    pass

# API error handler
from fastapi import HTTPException

@app.exception_handler(ModelNotFoundError)
async def model_not_found_handler(request, exc):
    raise HTTPException(status_code=404, detail=str(exc))
\`\`\`
```

---

## Team Size Variations

### Solo Developer (1 person)

**Focus**:
- Lightweight TASK workflow (skip PRDs initially)
- Copilot instructions for personal knowledge base
- Minimal templates (DoR, DoD only)

**Skip**:
- Detailed approval processes
- Complex dependency mapping
- Extensive architecture documentation

**Workflow**:
1. Create DoR for task
2. Implement
3. Create DoD with verification
4. Move to next task

---

### Small Team (2-5 developers)

**Focus**:
- TASK-driven with occasional PRDs
- Clear DoR/DoD for handoffs
- Simple approval (one reviewer)

**Add**:
- PRD for features requiring coordination
- Architecture Decision Records (ADRs)
- Basic onboarding guide in copilot-instructions

**Workflow**:
1. Team member proposes PRD for feature
2. Team reviews (async)
3. Break into TASKs
4. Assign TASKs
5. Individual DoR → Implementation → DoD

---

### Medium Team (6-15 developers)

**Focus**:
- Full PRD workflow for all features
- Structured dependency mapping
- Cross-team coordination
- Comprehensive copilot-instructions

**Add**:
- PRD approval process (tech lead sign-off)
- Regular PRD review meetings
- Team-specific conventions
- Integration testing requirements

**Workflow**:
1. Author creates PRD with RPG method
2. Tech lead reviews dependencies
3. Team meeting to discuss
4. Approval → Break into TASKs
5. TASKs assigned across team
6. Regular sync on TASK completion

---

### Large Team (15+ developers)

**Focus**:
- Formal PRD process with stakeholders
- Multi-team dependency tracking
- Architecture review board
- Extensive documentation

**Add**:
- PRD templates per team/domain
- Cross-team PRD reviews
- Architecture Decision Records (ADRs) mandatory
- Automated PRD compliance checks

**Workflow**:
1. Product owner proposes high-level PRD
2. Engineering breaks into technical PRDs
3. Architecture review (2-3 meetings)
4. Approval → Multi-team TASK breakdown
5. Cross-team dependencies tracked in PRD
6. Weekly PRD status reviews

---

## Project Type Patterns

### Web Application (Frontend + Backend)

**PRD Focus**: User stories, API contracts, UI/UX flows

**TASK Breakdown**:
- Backend API endpoint (1 TASK)
- Frontend component (1 TASK)
- Integration (1 TASK)
- E2E test (1 TASK)

**Example PRD Capabilities**:
```markdown
## 3. Detailed Capabilities

### 3.1 User Authentication API

**Functional Requirements**:
- POST /api/auth/login - Authenticate user
- POST /api/auth/register - Create new user
- POST /api/auth/logout - End session

**API Contract**:
\`\`\`typescript
// Request
interface LoginRequest {
  email: string;
  password: string;
}

// Response
interface LoginResponse {
  token: string;
  user: {
    id: string;
    email: string;
    name: string;
  };
}
\`\`\`

**Acceptance Criteria**:
- Returns JWT token on successful login
- Returns 401 on invalid credentials
- Rate limited to 5 attempts per minute
```

---

### Microservices Architecture

**PRD Focus**: Service boundaries, inter-service communication, data consistency

**TASK Breakdown**:
- Service implementation (1-2 TASKs per service)
- API Gateway integration (1 TASK)
- Service-to-service contract (1 TASK)
- Observability (1 TASK)

**Example PRD Dependencies**:
```markdown
## 6. Repository-Level Dependency Graph

\`\`\`
User Service (Repository 1)
│
├──> AUTH-001: Implement user registration
├──> AUTH-002: Implement JWT generation
└──> AUTH-003: Add user profile endpoint

Order Service (Repository 2) - DEPENDS ON AUTH-002
│
├──> ORDER-001: Create order endpoint (needs JWT validation)
├──> ORDER-002: List orders endpoint
└──> ORDER-003: Order status updates

API Gateway (Repository 3) - DEPENDS ON AUTH-003, ORDER-002
│
└──> GATEWAY-001: Route configuration
\`\`\`
```

---

### Data Pipeline / ETL

**PRD Focus**: Data transformations, pipeline stages, error handling

**TASK Breakdown**:
- Extractor (1 TASK)
- Transformer (1 TASK per transformation)
- Loader (1 TASK)
- Monitoring (1 TASK)

**Example PRD Phases**:
```markdown
## 7. Implementation Phases

### Phase 1: Bronze Layer (Raw Data) - Weeks 1-2
**Capabilities**: RAW-001, RAW-002
**Goal**: Ingest raw data from sources

**TASKs**:
- TASK1: S3 connector (extract CSV files)
- TASK2: API connector (fetch JSON from REST API)
- TASK3: Schema validation

### Phase 2: Silver Layer (Cleaned Data) - Weeks 3-4
**Capabilities**: CLEAN-001, CLEAN-002
**Dependencies**: Phase 1 complete
**Goal**: Clean and standardize data

**TASKs**:
- TASK4: Remove duplicates
- TASK5: Normalize dates and numbers
- TASK6: Handle missing values

### Phase 3: Gold Layer (Business Logic) - Weeks 5-6
**Capabilities**: BIZ-001, BIZ-002
**Dependencies**: Phase 2 complete
**Goal**: Apply business transformations

**TASKs**:
- TASK7: Calculate metrics
- TASK8: Join with dimension tables
- TASK9: Create aggregated views
```

---

## Template Customization

### PRD_FEATURE_TEMPLATE.md

**Sections to Always Keep**:
1. Executive Summary
2. Detailed Capabilities
3. Acceptance Criteria
4. Implementation Phases

**Optional Sections** (customize per project type):
- **Web Apps**: Add UI/UX Mockups section
- **Microservices**: Expand Service Dependencies section
- **Data Pipelines**: Add Data Lineage section
- **ML Projects**: Add Model Performance Metrics section

**Example Customization** (ML Project):

```markdown
## 8. Model Performance Requirements

### Baseline Model (Phase 1)

**Metrics**:
- Accuracy: ≥ 85%
- F1 Score: ≥ 0.80
- Inference Time: < 100ms (p95)

**Training**:
- Dataset Size: 10,000 samples
- Training Time: < 2 hours
- GPU Memory: < 8GB

### Production Model (Phase 3)

**Metrics**:
- Accuracy: ≥ 92%
- F1 Score: ≥ 0.90
- Inference Time: < 50ms (p95)

**Training**:
- Dataset Size: 100,000 samples
- Training Time: < 12 hours
- GPU Memory: < 16GB

**Monitoring**:
- Model drift detection
- Feature distribution tracking
- Prediction confidence thresholds
```

---

### TASK_DoR_TEMPLATE.md

**Sections to Customize**:

1. **Technical Constraints** - Add project-specific limits:
   ```markdown
   - API Rate Limits: 100 req/sec (production), 10 req/sec (dev)
   - Database Query Time: < 200ms
   - Memory Usage: < 512MB per service
   - Docker Image Size: < 500MB
   ```

2. **Dependencies** - Add your dependency categories:
   ```markdown
   **Infrastructure**:
   - Database schema version ≥ 2.0
   - Redis instance available
   
   **Services**:
   - Auth service v1.5+ deployed
   - Payment gateway configured
   
   **External**:
   - AWS S3 bucket created
   - SendGrid API key provisioned
   ```

---

## Copilot Instructions Deep Dive

### Structure Explained

**Universal Sections** (keep as-is):
- File Organization (CRITICAL)
- Documentation Hierarchy: PRD → TASK → Code
- Journal Workflow
- When in Doubt

**Project-Specific Sections** (must customize):
- Project Overview
- Architecture: The Big Picture
- Error Handling System
- Testing Conventions
- Critical Developer Workflows
- Project-Specific Conventions
- Critical Integration Points
- Security Critical
- Common Pitfalls
- Quick Reference Files

### Customization Priority Matrix

| Section | Priority | Time | Impact |
|---------|----------|------|--------|
| Project Overview | **HIGH** | 15 min | Critical for context |
| Critical Developer Workflows | **HIGH** | 15 min | Enables productivity |
| Project-Specific Conventions | **HIGH** | 15 min | Prevents mistakes |
| Quick Reference Files | **HIGH** | 10 min | Navigation aid |
| Architecture: The Big Picture | MEDIUM | 30 min | Deep understanding |
| Error Handling System | MEDIUM | 20 min | Consistency |
| Testing Conventions | MEDIUM | 20 min | Quality assurance |
| Integration Points | MEDIUM | 30 min | External dependencies |
| Common Pitfalls | LOW | 30 min | Experience sharing |
| Security Critical | LOW | 15 min | Safety net |

### Examples of Good Customization

**Bad** (too generic):
```markdown
## Project Overview

Web application with database.
```

**Good** (specific):
```markdown
## Project Overview

Next.js 14 e-commerce platform with:
- Frontend: React Server Components + TailwindCSS
- Backend: tRPC + Prisma + PostgreSQL
- Payments: Stripe webhooks
- Auth: NextAuth.js with Google OAuth
- Deployment: Vercel (frontend), Railway (database)

**Key Features**:
- Product catalog with search (Algolia)
- Shopping cart with Redis session
- Order management with email notifications (Resend)
- Admin dashboard with analytics
```

---

**Bad** (no actionable info):
```markdown
## Critical Developer Workflows

Run the app and test it.
```

**Good** (step-by-step):
```markdown
## Critical Developer Workflows

### Running Locally
\`\`\`bash
# 1. Install dependencies
pnpm install

# 2. Setup database
docker-compose up -d postgres
pnpm prisma db push

# 3. Setup environment
cp .env.example .env.local
# Edit .env.local with your API keys

# 4. Run dev server
pnpm dev  # http://localhost:3000

# 5. Run tests
pnpm test
pnpm test:e2e
\`\`\`

### Adding New Product Feature
1. Define tRPC procedure in `server/routers/products.ts`
2. Add React component in `components/products/`
3. Create page in `app/products/[id]/page.tsx`
4. Add E2E test in `e2e/products.spec.ts`
5. Update API docs in `docs/api/products.md`
```

---

## Next Steps

1. Choose customization strategy (minimal vs comprehensive)
2. Follow tech stack adaptation for your project
3. Customize templates based on project type
4. Test with first TASK/PRD
5. Iterate based on team feedback

---

**Version**: 1.0.0  
**Last Updated**: 2026-01-04  
**Source**: https://github.com/ozand/three-tier-docs
