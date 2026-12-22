import ExpoModulesCore
import UIKit

public class IconTestModule: Module {
  public func definition() -> ModuleDefinition {
    Name("IconTest")

    AsyncFunction("getIcon") { () -> String? in
      UIApplication.shared.alternateIconName
    }
    .runOnQueue(.main)

    /// False when nothing changed. iOS shows its own "You have changed the
    /// icon" message after a change; there is no public way to turn it off.
    AsyncFunction("setIcon") { (icon: String?, promise: Promise) in
      let app = UIApplication.shared
      guard app.supportsAlternateIcons, app.alternateIconName != icon else {
        promise.resolve(false)
        return
      }
      app.setAlternateIconName(icon) { error in
        if let error {
          promise.reject("ERR_APP_ICON", error.localizedDescription)
        } else {
          promise.resolve(true)
        }
      }
    }
    .runOnQueue(.main)
  }
}
