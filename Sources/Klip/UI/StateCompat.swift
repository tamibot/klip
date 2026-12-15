import SwiftUI

/// The macOS 27 SDK turns `@State` into a macro whose plugin (SwiftUIMacros) ships only with full Xcode, so a
/// Command Line Tools build fails with "plugin for module 'SwiftUIMacros' not found". This alias names the
/// `State` property wrapper itself, which compiles with either toolchain and on every SDK. Use `@StateVar`,
/// never `@State`, in views; `@StateObject`, `@Binding` and the other wrappers are not affected.
typealias StateVar<Value> = SwiftUI.State<Value>
