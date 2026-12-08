// Compile-only check that the Swift calls a wrapper needs exist in the
// built ffmpegkit framework with these exact imported names and types.
import Foundation
import ffmpegkit

final class ApiCheck {
  var sessions: [String: Int] = [:]

  func probe(_ path: String, done: @escaping ([String: Any]?) -> Void) {
    FFprobeKit.getMediaInformationAsync(path, withCompleteCallback: { session in
      guard let info = session?.getMediaInformation() else { done(nil); return }
      let streams = (info.getStreams() as? [StreamInformation]) ?? []
      let audio = streams.first { $0.getType() == "audio" }
      let bitRate: String? = audio?.getBitrate() ?? info.getBitrate()
      let d: Double? = Double(info.getDuration() ?? "")
      let codec: String? = audio?.getCodec()
      let rate: String? = audio?.getSampleRate()
      let ch: Double? = audio?.getNumberProperty("channels")?.doubleValue
      let fmt: String? = info.getFormat()
      done(["d": d as Any, "c": codec as Any, "r": rate as Any, "ch": ch as Any, "b": bitRate as Any, "f": fmt as Any])
    })
  }

  func run(_ runId: String, _ argv: [String], done: @escaping (Bool, Int, String) -> Void, progress: @escaping (Double) -> Void) {
    let session = FFmpegKit.execute(
      withArgumentsAsync: argv,
      withCompleteCallback: { s in
        let code = s?.getReturnCode()?.getValue() ?? -1
        done(code == 0, Int(code), s?.getAllLogsAsString() ?? "")
      },
      withLogCallback: nil,
      withStatisticsCallback: { stats in
        guard let stats = stats else { return }
        progress(stats.getTime() / 1000.0)
      }
    )
    guard let id = session?.getSessionId() else { return }
    sessions[runId] = id
    FFmpegKit.cancel(id)
  }
}
