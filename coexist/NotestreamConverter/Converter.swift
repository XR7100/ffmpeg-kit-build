import Foundation
import ffmpegkit

public enum Converter {
  public static func run(_ args: [String]) -> String {
    let s = FFmpegKit.execute(withArguments: args)
    let code = s?.getReturnCode()?.getValue() ?? -1
    return code == 0 ? "ok" : "FAILED \(code) \(s?.getAllLogsAsString()?.suffix(600) ?? "")"
  }
  public static func probe(_ path: String) -> String {
    let info = FFprobeKit.getMediaInformation(path)?.getMediaInformation()
    guard let d = info?.getDuration(), let sec = Double(d), sec > 1 else { return "FAILED" }
    return "ok \(sec)s"
  }
}
