#!/bin/bash
# Verification script for all 11 Compact patterns
# Usage: ./scripts/verify-all.sh

echo "================================================"
echo "Compact Migration Patterns - Verification Script"
echo "================================================"
echo ""
echo "Compiler version:"
compact --version
echo ""
echo "================================================"
echo ""

SUCCESS=0
FAIL=0
TOTAL=11

# Create build directory
mkdir -p build

# Test each pattern
echo "Testing patterns..."
echo ""

for i in {01..10}; do
    pattern_dir="patterns/$i-*"
    pattern_name=$(ls -d $pattern_dir 2>/dev/null | head -1)
    
    if [ -d "$pattern_name" ]; then
        compact_file=$(find "$pattern_name" -name "*.compact" | head -1)
        if [ -f "$compact_file" ]; then
            echo "Testing $(basename $pattern_name)..."
            if compact compile "$compact_file" "build/$(basename $pattern_name)/" > /tmp/compile_output.txt 2>&1; then
                echo "✅ SUCCESS"
                SUCCESS=$((SUCCESS + 1))
            else
                echo "❌ FAILED"
                cat /tmp/compile_output.txt
                FAIL=$((FAIL + 1))
            fi
            echo ""
        fi
    fi
done

# Test complete example
echo "Testing complete-example/simple-token..."
if compact compile "complete-example/simple-token/simple_token.compact" "build/simple-token/" > /tmp/compile_output.txt 2>&1; then
    echo "✅ SUCCESS"
    SUCCESS=$((SUCCESS + 1))
else
    echo "❌ FAILED"
    cat /tmp/compile_output.txt
    FAIL=$((FAIL + 1))
fi
echo ""

echo "================================================"
echo "RESULTS"
echo "================================================"
echo "Total:   $TOTAL"
echo "Success: $SUCCESS"
echo "Failed:  $FAIL"
echo ""

if [ $FAIL -eq 0 ]; then
    echo "🎉 ALL PATTERNS COMPILED SUCCESSFULLY!"
    exit 0
else
    echo "⚠️  Some patterns failed. Check output above."
    exit 1
fi
