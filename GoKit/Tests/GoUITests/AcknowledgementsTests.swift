import Testing
@testable import GoUI

@Suite("致谢")
struct AcknowledgementsTests {
    /// 上架要求：随 App 分发的第三方作品都要带许可原文，原文里要有各自的版权行。
    @Test("八件作品的许可原文都在")
    func allNoticesPresent() {
        let markers: [String: String] = [
            "KataGo": "Copyright 2025 David J Wu",
            "KataGo 神经网络模型 kata1-b18c384nbt": "KataGo Neural Network License",
            "Eigen 3.4.0": "Mozilla Public License Version 2.0",
            "nlohmann/json 3.8.0": "2013-2019 Niels Lohmann",
            "filesystem 1.5.8": "Steffen Schümann",
            "half 2.2.0": "2012-2021 Christian Rau",
            "TCLAP 1.2.2": "Michael E. Smoot",
            "KataGo 里的 sha2.cpp": "Aaron D. Gifford",
        ]
        #expect(Acknowledgements.all.count == markers.count)
        for item in Acknowledgements.all {
            #expect(item.text != "许可原文缺失。", "\(item.name) 的原文没打进资源")
            #expect(item.text.count > 100, "\(item.name) 的原文太短")
            if let marker = markers[item.name] {
                #expect(item.text.contains(marker), "\(item.name) 的原文里没有 \(marker)")
            }
        }
    }
}
