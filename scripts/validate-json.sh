#!/bin/bash
# JSON Validation Script
# Validates all JSON files in the repository

set -e

echo "🔍 Validating JSON files..."

errors=0
count=0

# Find all JSON files (excluding node_modules and .git)
while IFS= read -r -d '' file; do
    count=$((count + 1))
    if ! python3 -m json.tool "$file" > /dev/null 2>&1; then
        echo "❌ Invalid JSON: $file"
        errors=$((errors + 1))
    fi
done < <(find . -name "*.json" -not -path "./.git/*" -not -path "./node_modules/*" -print0)

echo ""
echo "📊 Checked $count JSON files"

if [ $errors -gt 0 ]; then
    echo "❌ Found $errors invalid JSON file(s)"
    exit 1
else
    echo "✅ All JSON files are valid"
    exit 0
fi
