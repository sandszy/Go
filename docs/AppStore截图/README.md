# App Store 截图

两套图，都是竖屏、PNG、无透明通道，按文件名顺序上传：

**iPad（12.9 寸，`2048 × 2732`）**

1. `01-拍作业.png`
2. `02-打分.png`
3. `03-对弈.png`

**iPhone（iPhone 16 Pro，`1206 × 2622`）**

1. `iPhone-01-拍作业.png`
2. `iPhone-02-打分.png`
3. `iPhone-03-对弈.png`

iPhone 模拟器没有摄像头，第一张只显示“从相册选”；真机上还有“拍作业”。截图里只用 App 自带的样例照片，不出现孩子的真实作业。

## 怎么重新生成

原始截图由 UI 测试拍（`DengDengGoUITests/AppStoreScreenshotsTests`），只在上架支持的尺寸上跑。

**iPad**（连 12.9 寸 / 13 寸 iPad）：

```bash
xcodebuild test -project DengDengGo.xcodeproj -scheme DengDengGo \
  -destination "platform=iOS,id=<iPad 的 UDID>" \
  -derivedDataPath build/dd-ipad \
  -allowProvisioningUpdates -allowProvisioningDeviceRegistration \
  DEVELOPMENT_TEAM=LQBACR727U \
  -only-testing:DengDengGoUITests/AppStoreScreenshotsTests
```

**iPhone**（iPhone 16 Pro 模拟器；KataGo 在 CPU 上跑，要两分钟左右）：

```bash
xcodebuild test -project DengDengGo.xcodeproj -scheme DengDengGo \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro 测试' \
  -derivedDataPath build/dd-iphone \
  -only-testing:DengDengGoUITests/AppStoreScreenshotsTests
```

把附件导出来，再拼上标题（iPhone 一套加 `iPhone-` 前缀）：

```bash
xcrun xcresulttool export attachments --path <测试结果.xcresult> --output-path /tmp/appstore-raw
Scripts/make-appstore-screenshots.py /tmp/appstore-raw docs/AppStore截图
Scripts/make-appstore-screenshots.py /tmp/iphone-raw docs/AppStore截图 iPhone-
```
