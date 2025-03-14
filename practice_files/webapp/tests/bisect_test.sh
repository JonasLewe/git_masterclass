#!/usr/bin/env bash
# Test script for git bisect run
cd "$(git rev-parse --show-toplevel)/practice_files"
python -c "
from webapp.calculator import calculate_average
result = calculate_average([1, 2, 3, 4, 5])
assert result == 3.0, f'Expected 3.0 but got {result}'
print('PASS: calculate_average works correctly')
"
