#!/bin/bash
# apply-schema.sh — applies /supabase/prod.sql to a Supabase instance
# Usage:
#   SUPABASE_URL=https://your-project.supabase.co SUPABASE_SERVICE_KEY=your-service-role-key ./scripts/apply-schema.sh

set -e

# 1. Validate Environment Variables
if [ -z "$SUPABASE_URL" ]; then
  echo "Error: SUPABASE_URL is not set."
  exit 1
fi

if [ -z "$SUPABASE_SERVICE_KEY" ]; then
  echo "Error: SUPABASE_SERVICE_KEY is not set."
  exit 1
fi

SQL_FILE="./supabase/prod.sql"

if [ ! -f "$SQL_FILE" ]; then
  echo "Error: SQL file not found at $SQL_FILE"
  exit 1
fi

echo "Applying schema from $SQL_FILE to $SUPABASE_URL..."

# 2. Apply Schema via Supabase SQL API (Placeholder Endpoint)
# In a real scenario, this hits the Supabase Management API or the SQL execution endpoint.
# NOTE: This uses the REST API to execute SQL. Ensure the service key has permissions.

# SAFETY NOTE: This operation is idempotent if the SQL file is written correctly (IF NOT EXISTS).
# However, be cautious when running on production databases.

response=$(curl -s -X POST \
  "$SUPABASE_URL/rest/v1/rpc/execute_sql" \
  -H "apikey: $SUPABASE_SERVICE_KEY" \
  -H "Authorization: Bearer $SUPABASE_SERVICE_KEY" \
  -H "Content-Type: text/plain" \
  --data-binary "@$SQL_FILE")

# Check if curl failed
if [ $? -ne 0 ]; then
    echo "Error: Failed to execute SQL command."
    exit 1
fi

echo "Schema applied successfully."
echo "Response: $response"
