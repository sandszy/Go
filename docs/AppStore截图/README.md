# App Store 截图（iPad 13 寸）

上架用的 3 张图，竖屏，尺寸跟拍图设备一致（12.9 寸是 `2048 × 2732`，13 寸是 `2064 × 2752`），PNG，无透明通道。按文件名顺序上传：

1. `01-拍作业.png`
2. `02-打分.png`
3. `03-对弈.png`

## 怎么重新生成

原始截图由 UI 测试在 13 寸 iPad 上拍（`DengDengGoUITests/AppStoreScreenshotsTests`）：

```bash
xcodebuild test -project DengDengGo.xcodeproj -scheme DengDengGo \
  -destination "platform=iOS,id=<13 寸 iPad 的 UDID>" \
  -derivedDataPath build/dd-ipad \
  -allowProvisioningUpdates -allowProvisioningDeviceRegistration \
  DEVELOPMENT_TEAM=LQBACR727U \
  -only-testing:DengDengGoUITests/AppStoreScreenshotsTests
```

把附件导出来，再拼上标题：

```bash
xcrun xcresulttool export attachments --path <测试结果.xcresult> --output-path /tmp/appstore-raw
Scripts/make-appstore-screenshots.py /tmp/appstore-raw docs/AppStore截图
```

截图里只用 App 自带的样例照片，不出现孩子的真实作业。
