#!/bin/bash
# Image Reference Validation Script
# Checks that image references in markdown files point to existing files

set -e

echo "🔍 Validating image references in markdown files..."

errors=0
checked=0

# Find all markdown files in docs directory
while IFS= read -r -d '' mdfile; do
    dir=$(dirname "$mdfile")
    
    # Extract image references: ![alt](path) or <img src="path">
    # Handle both relative and absolute paths
    while IFS= read -r imgpath; do
        [ -z "$imgpath" ] && continue
        checked=$((checked + 1))
        
        # Skip external URLs
        if [[ "$imgpath" =~ ^https?:// ]]; then
            continue
        fi
        
        # Resolve relative path
        if [[ "$imgpath" = /* ]]; then
            # Absolute path from docs root
            fullpath="./docs$imgpath"
        else
            # Relative path
            fullpath="$dir/$imgpath"
        fi
        
        # Normalize path (remove ./ and handle ../)
        fullpath=$(realpath -m "$fullpath" 2>/dev/null || echo "$fullpath")
        
        if [ ! -f "$fullpath" ]; then
            echo "❌ Missing image in $mdfile: $imgpath"
            errors=$((errors + 1))
        fi
    done < <(grep -oP '!\[[^\]]*\]\(\K[^)]+(?=\))' "$mdfile" 2>/dev/null || true)
    
done < <(find ./docs -name "*.md" -print0)

echo ""
echo "📊 Checked $checked image references"

if [ $errors -gt 0 ]; then
    echo "❌ Found $errors broken image reference(s)"
    exit 1
else
    echo "✅ All image references are valid"
    exit 0
fi
