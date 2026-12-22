#!/usr/bin/env bash
# Regression test script for JEDI VCS console client
# Runs each console command against a test project and captures output/exit code

set -euo pipefail

# Configuration
PROJECT_ROOT="/mnt/t/projetos/jvcs_from_source/jvcs_xe7_sourcecode"
COMPILADOS_DIR="$PROJECT_ROOT/compilados"
CONSOLE_EXE="$COMPILADOS_DIR/jvcs.exe"
TEST_PROJECT_ID=84
TEST_PROJECT_NAME="teste_jvcs_regressao_20261222_012708"
OUTPUT_DIR="$COMPILADOS_DIR/regression_$(date +%Y%m%d_%H%M%S)"

# Wine environment
export WINEPREFIX="/tmp/opencode/wine_jvcsrv"
export WINEARCH=win32
export WINEDEBUG=-all
export DISPLAY=":0"

# Ensure output directory exists
mkdir -p "$OUTPUT_DIR"

# Test project modules
NORMAL_MODULE_ID=20690
HIDDEN_MODULE_ID=20691
ACCENTED_MODULE_ID=20692

# Function to run console command and capture output/exit code
run_test() {
    local test_name="$1"
    local cmd_args="$2"
    local expected_exit="${3:-0}"
    
    local output_file="$OUTPUT_DIR/${test_name}.out"
    local exit_file="$OUTPUT_DIR/${test_name}.exit"
    
    echo "=== Test: $test_name ===" | tee -a "$OUTPUT_DIR/summary.log"
    echo "Command: $CONSOLE_EXE $cmd_args" | tee -a "$OUTPUT_DIR/summary.log"
    
    set +e
    timeout 60 wine "$CONSOLE_EXE" $cmd_args > "$output_file" 2>&1
    local exit_code=$?
    set -e
    
    echo "$exit_code" > "$exit_file"
    echo "Exit code: $exit_code (expected: $expected_exit)" | tee -a "$OUTPUT_DIR/summary.log"
    
    if [[ $exit_code -eq $expected_exit ]]; then
        echo "RESULT: PASS" | tee -a "$OUTPUT_DIR/summary.log"
    else
        echo "RESULT: FAIL" | tee -a "$OUTPUT_DIR/summary.log"
    fi
    
    echo "" | tee -a "$OUTPUT_DIR/summary.log"
    echo "--- Output ---" | tee -a "$OUTPUT_DIR/summary.log"
    cat "$output_file" | tee -a "$OUTPUT_DIR/summary.log"
    echo "--- End Output ---" | tee -a "$OUTPUT_DIR/summary.log"
    echo "" | tee -a "$OUTPUT_DIR/summary.log"
}

# Main
echo "=== JEDI VCS Console Regression Test ===" | tee "$OUTPUT_DIR/summary.log"
echo "Test project: $TEST_PROJECT_NAME (ID: $TEST_PROJECT_ID)" | tee -a "$OUTPUT_DIR/summary.log"
echo "Output directory: $OUTPUT_DIR" | tee -a "$OUTPUT_DIR/summary.log"
echo "" | tee -a "$OUTPUT_DIR/summary.log"

# Verify server is running
if ! netstat -tln 2>/dev/null | grep ":2106" >/dev/null; then
    echo "ERROR: Server not running on port 2106" | tee -a "$OUTPUT_DIR/summary.log"
    exit 1
fi

# 1. listprojects
run_test "01_listprojects" "-listprojects" 0

# 2. listproject (by ID)
run_test "02_listproject_by_id" "-listproject $TEST_PROJECT_ID" 0

# 3. listproject (by name)
run_test "03_listproject_by_name" "-listproject $TEST_PROJECT_NAME" 0

# 4. listproject diffonly
run_test "04_listproject_diffonly" "-listproject $TEST_PROJECT_ID diffonly" 0

# 5. listproject includehidden
run_test "05_listproject_includehidden" "-listproject $TEST_PROJECT_ID includehidden" 0

# 6. listlocks (current user)
run_test "06_listlocks_current" "-listlocks" 0

# 7. listlocks all_users
run_test "07_listlocks_all_users" "-listlocks all_users" 0

# 8. openproject (by ID)
run_test "08_openproject_by_id" "-openproject $TEST_PROJECT_ID" 0

# 9. openproject (by name)
run_test "09_openproject_by_name" "-openproject $TEST_PROJECT_NAME" 0

# 10. labelproject (create new label)
run_test "10_labelproject_new" "-labelproject $TEST_PROJECT_ID \"REGRESSION_LABEL_$(date +%Y%m%d_%H%M%S)\"" 0

# 11. labelproject (existing label)
run_test "11_labelproject_existing" "-labelproject $TEST_PROJECT_ID \"LABEL_TESTE_REGRESSAO_20261222_012708\"" 0

# 12. getmodule (normal module, latest revision)
run_test "12_getmodule_normal" "-getmodule $NORMAL_MODULE_ID" 0

# 13. getmodule (hidden module - should fail or work?)
run_test "13_getmodule_hidden" "-getmodule $HIDDEN_MODULE_ID" 0

# 14. getmodule (accented module)
run_test "14_getmodule_accented" "-getmodule $ACCENTED_MODULE_ID" 0

# 15. checkout (normal module)
run_test "15_checkout_normal" "-checkout $NORMAL_MODULE_ID" 0

# 16. listlocks (should now show the checkout)
run_test "16_listlocks_after_checkout" "-listlocks" 0

# 17. undocheckout (normal module)
run_test "17_undocheckout_normal" "-undocheckout $NORMAL_MODULE_ID" 0

# 18. syncproject (stamp, noprompt, extexitcode)
run_test "18_syncproject_stamp" "-syncproject $TEST_PROJECT_ID noprompt stamp extexitcode" 0

# 19. syncproject (crc, noprompt, extexitcode)
run_test "19_syncproject_crc" "-syncproject $TEST_PROJECT_ID noprompt crc extexitcode" 0

# 20. syncproject (RO check, noprompt, extexitcode)
run_test "20_syncproject_ro" "-syncproject $TEST_PROJECT_ID noprompt RO extexitcode" 0

# 21. syncproject (includehidden)
run_test "21_syncproject_includehidden" "-syncproject $TEST_PROJECT_ID noprompt includehidden extexitcode" 0

# 22. syncproject (deletehidden - careful!)
run_test "22_syncproject_deletehidden" "-syncproject $TEST_PROJECT_ID noprompt deletehidden extexitcode" 0

# 23. help
run_test "23_help" "-help" 0

# 24. help for specific command
run_test "24_help_listproject" "-help listproject" 0

# 25. exit
run_test "25_exit" "-exit" 0

# Summary
echo "=== REGRESSION TEST SUMMARY ===" | tee -a "$OUTPUT_DIR/summary.log"
PASS_COUNT=$(grep -c "RESULT: PASS" "$OUTPUT_DIR/summary.log" || true)
FAIL_COUNT=$(grep -c "RESULT: FAIL" "$OUTPUT_DIR/summary.log" || true)
echo "Passed: $PASS_COUNT" | tee -a "$OUTPUT_DIR/summary.log"
echo "Failed: $FAIL_COUNT" | tee -a "$OUTPUT_DIR/summary.log"

if [[ $FAIL_COUNT -eq 0 ]]; then
    echo "OVERALL: ALL TESTS PASSED" | tee -a "$OUTPUT_DIR/summary.log"
    exit 0
else
    echo "OVERALL: SOME TESTS FAILED" | tee -a "$OUTPUT_DIR/summary.log"
    exit 1
fi