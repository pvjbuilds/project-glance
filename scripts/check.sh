#!/bin/sh
# The desktop harness is intentionally separate. This suite needs no GUI.
set -eu
cd -P "$(dirname "$0")/.."
unset PYTHONOPTIMIZE
scripts/build.sh
for suite in store read_only_store lifecycle improvements release_reliability show_launcher interrupted_writes interrupted_recovery; do
    echo "Checking $suite"
    python3 "tests/$suite.py"
done
