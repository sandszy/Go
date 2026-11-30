import Foundation

/// 致谢页列出的一件第三方作品：名称、许可、版权或源码说明，以及随 App 打包的许可原文。
struct Acknowledgement: Identifiable {
    let name: String
    let license: String
    let attribution: String
    let text: String

    var id: String { name }

    init(name: String, license: String, attribution: String, resource: String) {
        self.name = name
        self.license = license
        self.attribution = attribution
        self.text = loadLicense(resource)
    }
}

/// 这些作品随 App 分发，上架要求带上版权和许可声明。原文在 Licenses/，原样照抄，见技术架构 D22。
enum Acknowledgements {
    static let all: [Acknowledgement] = [
        Acknowledgement(
            name: "KataGo",
            license: "MIT 许可",
            attribution: "Copyright 2025 David J Wu（lightvector）和其他作者",
            resource: "KataGo-LICENSE"
        ),
        Acknowledgement(
            name: "KataGo 神经网络模型 kata1-b18c384nbt",
            license: "KataGo Neural Network License",
            attribution: "Copyright 2026 David J Wu（lightvector）",
            resource: "KataGo-NeuralNet-LICENSE"
        ),
        Acknowledgement(
            name: "Eigen 3.4.0",
            license: "Mozilla Public License 2.0",
            attribution: "源码：https://gitlab.com/libeigen/eigen/-/tree/3.4.0",
            resource: "Eigen-COPYING.MPL2"
        ),
        Acknowledgement(
            name: "nlohmann/json 3.8.0",
            license: "MIT 许可",
            attribution: "Copyright (c) 2013-2019 Niels Lohmann",
            resource: "nlohmann_json-LICENSE"
        ),
        Acknowledgement(
            name: "filesystem 1.5.8",
            license: "MIT 许可",
            attribution: "Copyright (c) 2018 Steffen Schümann",
            resource: "filesystem-LICENSE"
        ),
        Acknowledgement(
            name: "half 2.2.0",
            license: "MIT 许可",
            attribution: "Copyright (c) 2012-2021 Christian Rau",
            resource: "half-LICENSE"
        ),
        Acknowledgement(
            name: "TCLAP 1.2.2",
            license: "MIT 许可",
            attribution: "Copyright (c) 2003 Michael E. Smoot、2004 Daniel Aarno、2017 Google Inc.",
            resource: "tclap-COPYING"
        ),
        Acknowledgement(
            name: "KataGo 里的 sha2.cpp",
            license: "BSD 3-Clause 许可",
            attribution: "Copyright (c) 2000-2001 Aaron D. Gifford",
            resource: "sha2-LICENSE"
        ),
    ]
}

/// 读不到原文时不崩：页面照常打开，把缺的那段写出来。
private func loadLicense(_ resource: String) -> String {
    guard let url = Bundle.module.url(forResource: resource, withExtension: "txt", subdirectory: "Licenses"),
          let text = try? String(contentsOf: url, encoding: .utf8)
    else {
        return "许可原文缺失。"
    }
    return text
}
