#!/usr/bin/env python3
"""Runs an isolated AppKit self-test; it briefly maps a test window."""
from pathlib import Path
import subprocess, sys, tempfile
root = Path(__file__).resolve().parents[1]
source = (root / 'Sources/Model.swift').read_text() + (root / 'Sources/Viewer.swift').read_text()
# Substitute the bundle location only. The test process is a standalone
# executable and must use the same updater as the built app.
tool = 'let tool = Bundle.main.bundleURL.appendingPathComponent("Contents/MacOS/glance-store")'
assert source.count(tool) == 1
source = source.replace(tool, 'let tool = URL(fileURLWithPath: CommandLine.arguments.last!)')
tests = (root / 'tests/native_ui_check.swift').read_text()
source = source.replace('UserDefaults.standard', 'testDefaults')
source = source.replace('struct TokenUsage', 'let testDomain = "local.glance.qa." + UUID().uuidString\nlet testDefaults = UserDefaults(suiteName: testDomain)!\nstruct TokenUsage', 1)
marker = 'if let i = CommandLine.arguments.firstIndex(of: "--preview")'
assert marker in source
source = source.replace(marker, tests + '\nif CommandLine.arguments.contains("--test-ui") { runNativeChecks() } else ' + marker, 1)
with tempfile.TemporaryDirectory(prefix='glance-native-check-') as tmp:
    tmp = Path(tmp); source_path = tmp / 'main.swift'; source_path.write_text(source)
    binary = tmp / 'ui-check'; cache = root / 'build/module-cache'; cache.mkdir(parents=True, exist_ok=True)
    subprocess.run(['swiftc', '-module-cache-path', str(cache), str(source_path), '-o', str(binary)], check=True)
    result = subprocess.run([str(binary), '--store', str(tmp / 'missing-store'), '--test-ui', str(root / 'build/ProjectOverview.app/Contents/MacOS/glance-store')], capture_output=True, text=True, timeout=60)
    print(result.stdout, end=''); print(result.stderr, end='', file=sys.stderr)
    if result.returncode != 0 or 'Native checks passed:' not in result.stdout:
        raise SystemExit(f'Native checks failed: exit {result.returncode}; success marker present: {"Native checks passed:" in result.stdout}')
