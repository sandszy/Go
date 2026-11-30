---
name: ui-tests
description: 跑登登围棋的 UI 测试（iPhone 16 Pro 模拟器）。改界面、布局或提示后，需要验证横屏、竖屏布局时用这个 skill。
---

# 登登围棋 UI 测试（iPhone 16 Pro）

项目规则：模拟器用 iPhone 16 Pro（标准 iOS 27.2 运行时），不要新建别的测试机（见 CLAUDE.md）。

## 一键跑

```bash
xcodebuild test -project DengDengGo.xcodeproj -scheme DengDengGo \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro 测试' \
  -derivedDataPath build/dd -only-testing:DengDengGoUITests/LayoutUITests
```

测试自己用 `XCUIDevice` 转屏，横竖两遍在同一次运行里跑；不用 DeviceHub，也不用转屏脚本。

## 结果怎么读

7 条用例：6 过、1 跳过。跳过的是 `testReferenceImageVisibleInLandscape`——那是 iPad 的界面原则，手机上永远跳过，等真机 iPad mini 或 iPad Pro 验证，不要在手机上放宽。

- 先跑单元测试再跑 UI：`cd GoKit && swift test`。
- 上架截图测试 `AppStoreScreenshotsTests` 会启动 KataGo，模拟器上跑 CPU 很慢；平时不用跑，要做上架截图时单独跑。
- 截图附件用 `app.screenshot()`。

## 别踩的坑

- 标准 iPhone 模拟器可以用 `XCUIDevice.shared.orientation` 转屏；不要再为转屏给 App 加测试钩子。
- 界面测试里判断当前方向用 `app.windows.firstMatch.frame` 的宽高。
- iPad 模拟器默认窗口化，布局判断要在真机 iPad 上看。
