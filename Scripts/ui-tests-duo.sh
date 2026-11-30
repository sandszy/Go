#!/usr/bin/env bash
# iPhone Duo 已于 2026-12-01 删除。模拟器测试改用 iPhone 16 Pro：
#   xcodebuild test -project DengDengGo.xcodeproj -scheme DengDengGo \
#     -destination 'platform=iOS Simulator,name=iPhone 16 Pro 测试' \
#     -derivedDataPath build/dd -only-testing:DengDengGoUITests/LayoutUITests
set -eu
echo "iPhone Duo 已删除，改用 iPhone 16 Pro 模拟器；见 .claude/skills/ui-tests/SKILL.md" >&2
exit 1
