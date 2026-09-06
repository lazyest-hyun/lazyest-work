import SwiftUI

/// Layout observations belong to the compile-only preview executable. Normal
/// builds keep the same call sites without geometry readers or stored data.
extension View {
    @ViewBuilder
    func workLayoutProbe(_ identifier: String) -> some View {
        #if LAZYEST_WORK_PREVIEW
        background {
            GeometryReader { geometry in
                Color.clear.preference(
                    key: WorkUILayoutFramesKey.self,
                    value: [identifier: geometry.frame(in: .named(WorkUILayoutFramesKey.coordinateSpace))]
                )
            }
        }
        #else
        self
        #endif
    }
}

#if LAZYEST_WORK_PREVIEW
struct WorkUILayoutFramesKey: PreferenceKey {
    static let coordinateSpace = "LazyestWorkPreviewLayout"
    static var defaultValue: [String: CGRect] { [:] }

    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, latest in latest })
    }
}
#endif
