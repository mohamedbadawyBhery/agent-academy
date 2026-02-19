#!/bin/bash
# YAML Validation Script
# Validates all YAML files in the repository

set -e

echo "🔍 Validating YAML files..."

errors=0
count=0

# Find all YAML files (excluding node_modules and .git)
while IFS= read -r -d '' file; do
    count=$((count + 1))
    # Use a BaseLoader-derived loader that ignores unknown tags (syntax check only)
    if ! python3 -c "
import yaml
class SyntaxOnlyLoader(yaml.SafeLoader):
    pass
SyntaxOnlyLoader.add_multi_constructor('', lambda loader, tag_suffix, node: None)
yaml.load(open(r'$file', encoding='utf-8'), Loader=SyntaxOnlyLoader)
" 2>&1; then
        echo "❌ Invalid YAML: $file"
        errors=$((errors + 1))
    fi
done < <(find . \( -name "*.yml" -o -name "*.yaml" \) -not -path "./.git/*" -not -path "./node_modules/*" -print0)

echo ""
echo "📊 Checked $count YAML files"

if [ $errors -gt 0 ]; then
    echo "❌ Found $errors invalid YAML file(s)"
    exit 1
else
    echo "✅ All YAML files are valid"
    exit 0
fi
