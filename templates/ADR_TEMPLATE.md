# ADR-NNNN: [Short Decision Title]

**Status**: [PROPOSED | ACCEPTED | DEPRECATED | SUPERSEDED]  
**Date**: YYYY-MM-DD  
**Deciders**: [List of people involved]  
**Related**: [Links to related ADRs, PRDs, or TASKs]

---

## Context

[Describe the forces at play: technical, political, social, project-level. This is the story explaining why we need to make this decision. Include:]

- What problem are we trying to solve?
- What constraints do we have?
- What requirements must be satisfied?
- What is the current state that prompted this decision?

**Example (redis_wrapper context)**:
> The redis_wrapper currently uses direct API key authentication via the `X-API-Key` header. This works for simple scenarios but has limitations:
> 
> - No expiration: API keys are valid forever
> - No scoping: All API keys have full access to all endpoints
> - No audit trail: Can't track which key was used for which request
> - No revocation: Can't invalidate a key without removing it from config
> 
> We need to add JWT token-based authentication while maintaining backward compatibility with existing API key users. The system handles ~1000 req/sec, so authentication must be fast (<1ms overhead).

---

## Decision

[State the decision clearly in one or two sentences. This is the "what" we decided.]

**Example**:
> We will implement JWT-based authentication with two exchange flows: (1) API key → JWT token, and (2) username/password → JWT token. JWT tokens will have 1-hour expiration and include claims for user identity, token type, and scopes (future use).

---

## Decision Drivers

[List the factors that influenced this decision. Use a priority order if applicable.]

**Example**:
1. **Security**: Need expiring tokens to limit blast radius of compromised credentials
2. **Backward Compatibility**: Existing API key users must continue working without changes
3. **Performance**: JWT validation must be <1ms (in-memory, no database lookup)
4. **Auditability**: Need to track which user/key performed which action
5. **Scalability**: Authentication must work across multiple API instances (stateless)
6. **Simplicity**: Minimize new dependencies and complexity

---

## Considered Options

### Option 1: [Option Name]
[Describe the option]

**Pros**:
- [Good thing 1]
- [Good thing 2]

**Cons**:
- [Bad thing 1]
- [Bad thing 2]

**Effort**: [Low | Medium | High] - [Brief explanation]

**Example**:

### Option 1: API Keys Only (Status Quo)
Keep current API key authentication, add scopes via configuration.

**Pros**:
- ✅ No code changes required
- ✅ Simple to understand
- ✅ Fast (direct string comparison)

**Cons**:
- ❌ No expiration (keys valid forever)
- ❌ No revocation without config reload
- ❌ Difficult to implement fine-grained permissions
- ❌ No audit trail (can't track key usage)

**Effort**: Low - Just documentation updates

---

### Option 2: JWT Tokens Only
Replace API keys entirely with JWT tokens. Users must authenticate via username/password first.

**Pros**:
- ✅ Built-in expiration
- ✅ Rich claims (user ID, scopes, metadata)
- ✅ Stateless validation (no DB lookup)
- ✅ Standard protocol (RFC 7519)

**Cons**:
- ❌ Breaking change (existing API key users break)
- ❌ Requires user database
- ❌ More complex client integration
- ❌ Initial auth step adds latency

**Effort**: High - Requires user management, migration plan, client updates

---

### Option 3: Dual Authentication (API Key + JWT) ✅ **SELECTED**
Support both API keys (for backward compatibility) and JWT tokens (for new features).

**Pros**:
- ✅ Backward compatible (API keys still work)
- ✅ Modern authentication available (JWT)
- ✅ Gradual migration path
- ✅ Flexibility (choose best method per use case)

**Cons**:
- ❌ Two auth flows to maintain
- ❌ Slightly more complex code
- ❌ Need to document both methods

**Effort**: Medium - Dual implementation, but manageable

---

### Option 4: OAuth2 / OpenID Connect
Integrate with external identity provider (Auth0, Keycloak).

**Pros**:
- ✅ Industry standard
- ✅ Rich features (MFA, social login, etc.)
- ✅ Offload user management

**Cons**:
- ❌ External dependency (availability risk)
- ❌ Network latency for token validation
- ❌ Overkill for current use case
- ❌ Complex setup and maintenance

**Effort**: Very High - Requires external service, integration, testing

---

## Decision Rationale

[Explain why the chosen option is the best given the context and drivers.]

**Example**:
> We chose **Option 3: Dual Authentication** because it balances multiple needs:
> 
> **Backward Compatibility**: Existing users with API keys continue working without any changes. This is critical because we have production deployments that would break with a hard cutover.
> 
> **Modern Features**: JWT tokens provide the expiration, revocation, and audit features we need for enterprise users. Claims can be extended in the future for fine-grained permissions.
> 
> **Performance**: JWT validation is fast (<1ms) because it only requires signature verification, no database lookup. API key validation remains a simple string comparison.
> 
> **Simplicity vs Features**: While OAuth2 (Option 4) is more feature-rich, it adds significant complexity and external dependencies. Our use case doesn't require social login or MFA yet, making OAuth2 overkill.
> 
> **Migration Path**: Users can migrate from API keys to JWT tokens at their own pace. We can eventually deprecate API keys in a future major version once adoption is high.

---

## Implementation Details

[Describe how the decision will be implemented. Include code patterns, configuration, or architectural diagrams if helpful.]

**Example**:

### Authentication Flow

```
Client Request
    ↓
[Has Authorization: Bearer <token>?]
    ├─ YES → Validate JWT signature → Extract claims → Allow request
    │
    └─ NO → [Has X-API-Key: <key>?]
            ├─ YES → Verify API key in config → Create minimal JWT (for compatibility) → Allow request
            │
            └─ NO → Return 401 Unauthorized
```

### JWT Structure

```json
{
  "header": {
    "alg": "HS256",
    "typ": "JWT"
  },
  "payload": {
    "sub": "user:12345" or "api_key:prod-key-1",
    "type": "password" or "api_key",
    "exp": 1672531200,
    "iat": 1672527600,
    "scopes": ["read", "write"]  // Future use
  }
}
```

### Code Structure

```python
# app/core/auth.py
from fastapi import Security, HTTPException
from fastapi.security import HTTPBearer, APIKeyHeader
import jwt

security_bearer = HTTPBearer(auto_error=False)
security_api_key = APIKeyHeader(name="X-API-Key", auto_error=False)

async def verify_token(
    token: Optional[str] = Security(security_bearer),
    api_key: Optional[str] = Security(security_api_key)
) -> dict:
    """Verify JWT token OR API key (dual auth)."""
    
    # Try JWT first
    if token:
        try:
            payload = jwt.decode(token.credentials, SECRET_KEY, algorithms=["HS256"])
            return payload
        except jwt.ExpiredSignatureError:
            raise HTTPException(401, "Token expired")
        except jwt.InvalidTokenError:
            raise HTTPException(401, "Invalid token")
    
    # Fallback to API key
    if api_key and api_key in settings.api_keys:
        # Create minimal JWT-like payload for compatibility
        return {
            "sub": f"api_key:{api_key[:8]}...",
            "type": "api_key",
            "scopes": ["read", "write"]  # API keys have full access
        }
    
    raise HTTPException(401, "Authentication required")
```

### Configuration

```yaml
# .env
JWT_SECRET_KEY=your-secret-key-here
JWT_EXPIRATION=3600  # 1 hour
API_KEYS=key1,key2,key3  # Backward compatibility
```

### New Endpoints

```python
# app/api/routes_auth.py

@router.post("/auth/exchange")
async def exchange_api_key(api_key: str = Header(..., alias="X-API-Key")) -> dict:
    """Exchange API key for JWT token."""
    if api_key not in settings.api_keys:
        raise HTTPException(401, "Invalid API key")
    
    token = create_jwt(subject=f"api_key:{api_key[:8]}", type="api_key")
    return {"access_token": token, "token_type": "bearer", "expires_in": 3600}

@router.post("/auth/token")
async def login(username: str, password: str) -> dict:
    """Exchange username/password for JWT token."""
    user = authenticate_user(username, password)  # Implemented separately
    if not user:
        raise HTTPException(401, "Invalid credentials")
    
    token = create_jwt(subject=f"user:{user.id}", type="password")
    return {"access_token": token, "token_type": "bearer", "expires_in": 3600}
```

---

## Consequences

[Describe the implications of this decision - both positive and negative.]

### Positive Consequences

- ✅ **Backward Compatibility**: Existing API key users unaffected
- ✅ **Modern Authentication**: JWT tokens provide expiration, revocation, audit
- ✅ **Scalability**: Stateless JWT validation works across multiple API instances
- ✅ **Flexibility**: Users choose authentication method based on needs
- ✅ **Future-Proof**: Can add scopes, permissions, MFA later

### Negative Consequences

- ❌ **Code Complexity**: Two authentication paths to maintain and test
- ❌ **Documentation Burden**: Must document both authentication methods clearly
- ❌ **Potential Confusion**: Users might not know which method to use
- ❌ **Secret Management**: JWT secret key must be securely managed

### Neutral Consequences

- ⚪ **Migration Timeline**: API keys can be deprecated in future major version (2-3 years)
- ⚪ **Performance**: Negligible impact (<1ms for JWT validation)

---

## Validation

[How will we know if this decision was correct? What metrics or criteria indicate success?]

**Example**:

### Success Criteria
- [ ] All existing API key users continue working without changes (100% backward compatibility)
- [ ] JWT validation overhead <1ms (measured via metrics)
- [ ] New users can authenticate via username/password and get JWT token
- [ ] JWT tokens expire after 1 hour (verified in tests)
- [ ] Authentication errors return clear, actionable messages
- [ ] Documentation covers both authentication methods with examples

### Validation Tests
- **Unit Tests**: JWT creation, validation, expiration
- **Integration Tests**: Both auth flows (API key and JWT) work end-to-end
- **Performance Tests**: Measure overhead under load (1000 req/sec)
- **Security Tests**: Token tampering detected, expired tokens rejected
- **Backward Compatibility Tests**: Run existing test suite with API keys (no changes)

### Metrics to Monitor (Post-Deployment)
- `auth_method_used{type="api_key"}` - Track API key usage (should decline over time)
- `auth_method_used{type="jwt"}` - Track JWT usage (should increase)
- `auth_failures_total{reason="expired"}` - Track token expirations
- `auth_latency_seconds` - Ensure <1ms overhead

---

## Alternatives Not Chosen

[Briefly explain why other options were rejected. This helps future readers understand the full context.]

**Why not API Keys Only (Option 1)?**
- No path forward for advanced features like expiration, revocation, or fine-grained permissions
- Security posture doesn't improve

**Why not JWT Only (Option 2)?**
- Breaking change unacceptable for production users
- Requires immediate migration effort across all clients

**Why not OAuth2 (Option 4)?**
- Overkill for current requirements (no social login, MFA not needed yet)
- External dependency adds complexity and potential point of failure
- Can revisit in future if requirements change

---

## Related Decisions

[Link to other ADRs that are related, superseded, or dependent on this one.]

**Example**:
- **Supersedes**: [ADR-0001: Initial Authentication Design](../architecture/ADR-0001-initial-auth.md) (if it exists)
- **Depends on**: None (foundational decision)
- **Related**: [ADR-NNNN+1: User Database Schema](../architecture/ADR-NNNN+1-user-db.md) (username/password auth requires user storage)
- **Informs**: All future authorization decisions (scopes, RBAC, etc.)

---

## Implementation Plan

[High-level plan for implementing this decision. Link to specific TASKs.]

**Example**:

### Phase 1: Core JWT Support (Week 1)
- **TASK25**: Implement JWT creation and validation
  - Add `pyjwt` dependency
  - Create `app/core/jwt.py` with `create_jwt()`, `verify_jwt()`
  - Unit tests for token lifecycle

- **TASK26**: Implement dual authentication
  - Update `app/core/auth.py` with `verify_token()` supporting both methods
  - Integration tests for both auth flows

### Phase 2: API Endpoints (Week 1)
- **TASK27**: Create `/auth/exchange` endpoint
  - Allow API key → JWT exchange
  - Document in Swagger

- **TASK28**: Create `/auth/token` endpoint
  - Implement username/password authentication
  - Integrate with user database (stub for now)

### Phase 3: Documentation & Testing (Week 2)
- **TASK29**: Update authentication documentation
  - Create `docs/guides/AUTHENTICATION_GUIDE.md`
  - Add examples for both auth methods
  - Update README.md

- **TASK30**: Comprehensive testing
  - Backward compatibility tests (existing API key flows)
  - Security tests (token tampering, expiration)
  - Performance tests (measure overhead)

---

## Notes

[Any additional notes, open questions, or future considerations.]

**Example**:

### Open Questions
- [ ] Should we support refresh tokens? (Defer to ADR-NNNN+2)
- [ ] What scopes should we define initially? (Defer to Phase 2)
- [ ] Should JWT secret be rotatable without downtime? (Future consideration)

### Future Enhancements
- Add refresh tokens (longer-lived, can be revoked)
- Implement fine-grained scopes (read-only, per-namespace, etc.)
- Add token revocation list (blacklist)
- Support multiple JWT algorithms (RS256 for asymmetric keys)
- Integrate with external identity provider (OAuth2/OIDC)

### Technical Debt
- Current implementation uses symmetric key (HS256), which means API instances share secret
- Consider migrating to asymmetric keys (RS256) in future for better security

---

## References

[Links to external resources that informed this decision.]

**Example**:
- [RFC 7519: JSON Web Token (JWT)](https://datatracker.ietf.org/doc/html/rfc7519)
- [OWASP JWT Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/JSON_Web_Token_for_Java_Cheat_Sheet.html)
- [FastAPI Security Documentation](https://fastapi.tiangolo.com/tutorial/security/)
- [PyJWT Library](https://pyjwt.readthedocs.io/)

---

## Changelog

**2026-01-04**: Initial ADR created (status: PROPOSED)  
**YYYY-MM-DD**: Decision accepted after team review (status: ACCEPTED)  
**YYYY-MM-DD**: Implementation started (TASK25 created)  
**YYYY-MM-DD**: Implementation complete, validated in production

---

**ADR Template Version**: 1.0  
**Based on**: Michael Nygard ADR pattern, redis_wrapper conventions  
**Last Updated**: 2026-01-04
