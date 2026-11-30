import SwiftUI

/// 致谢页：列出随 App 打包的第三方作品和许可原文。上架要求，平时用不到，入口放在面板最后一行的右边。
struct AcknowledgementsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(Acknowledgements.all) { item in
                    Section {
                        Text(item.text)
                            .font(.footnote)
                            .textSelection(.enabled)
                    } header: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name).font(.headline)
                            Text(item.license).font(.subheadline)
                            Text(item.attribution).font(.caption).foregroundStyle(.secondary)
                        }
                        .textCase(nil)
                    }
                }
            }
            .navigationTitle("致谢与许可")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
}

#if os(iOS)
#Preview {
    AcknowledgementsView()
}
#endif
