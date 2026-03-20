# Authentication

Manage JWT authentication for Unsloth Studio API.

## Check Auth Status

```bash
curl -s http://localhost:8888/api/auth/status | jq
```

## First-Time Setup (Signup)

```bash
curl -X POST http://localhost:8888/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "your-secure-password"
  }'
```

## Login

```bash
# Login and capture tokens
RESPONSE=$(curl -s -X POST http://localhost:8888/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username": "admin", "password": "your-password"}')

# Extract tokens
ACCESS_TOKEN=$(echo $RESPONSE | jq -r '.access_token')
REFRESH_TOKEN=$(echo $RESPONSE | jq -r '.refresh_token')

# Store for subsequent requests
export UNSLOTH_STUDIO_TOKEN=$ACCESS_TOKEN

# Verify
curl -s http://localhost:8888/api/auth/status \
  -H "Authorization: Bearer $UNSLOTH_STUDIO_TOKEN" | jq
```

## Token Refresh

```bash
curl -X POST http://localhost:8888/api/auth/refresh \
  -H "Content-Type: application/json" \
  -d "{\"refresh_token\": \"$REFRESH_TOKEN\"}"
```

## Shell Helper Functions

```bash
# Add to ~/.bashrc or ~/.zshrc
unsloth_login() {
  local url="${UNSLOTH_STUDIO_URL:-http://localhost:8888}"
  local username="${1:-admin}"
  local password="${2}"
  
  local response=$(curl -s -X POST "$url/api/auth/login" \
    -H "Content-Type: application/json" \
    -d "{\"username\": \"$username\", \"password\": \"$password\"}")
  
  export UNSLOTH_STUDIO_TOKEN=$(echo $response | jq -r '.access_token')
  export UNSLOTH_REFRESH_TOKEN=$(echo $response | jq -r '.refresh_token')
  echo "Logged in. Token stored in \$UNSLOTH_STUDIO_TOKEN"
}

unsloth_refresh() {
  local url="${UNSLOTH_STUDIO_URL:-http://localhost:8888}"
  local response=$(curl -s -X POST "$url/api/auth/refresh" \
    -H "Content-Type: application/json" \
    -d "{\"refresh_token\": \"$UNSLOTH_REFRESH_TOKEN\"}")
  export UNSLOTH_STUDIO_TOKEN=$(echo $response | jq -r '.access_token')
  echo "Token refreshed"
}
```

## Using Token in Requests

```bash
# With environment variable
curl -s http://localhost:8888/api/train/status \
  -H "Authorization: Bearer $UNSLOTH_STUDIO_TOKEN"

# Inline
TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
curl -s http://localhost:8888/api/train/status \
  -H "Authorization: Bearer $TOKEN"
```

## Error Handling

| Status | Error | Solution |
|--------|-------|----------|
| 401 | Invalid credentials | Check username/password |
| 401 | Token expired | Refresh token |
| 401 | Token invalid | Re-login |
| 422 | Validation error | Check request format |

## Security Note

Store tokens in environment variables or `.env` files (add to `.gitignore`).

```bash
echo "UNSLOTH_STUDIO_TOKEN=$ACCESS_TOKEN" >> .env
source .env
```