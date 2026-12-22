import Foundation
import UIKit
import NotestreamConverter
import RNAudioAPI

// Prints one RESULT line per check and exits. Run with simctl launch --console.
setvbuf(stdout, nil, _IONBF, 0)
let input = CommandLine.arguments[1]
let tmp = NSTemporaryDirectory()
// Also kept in a file: the console output can be cut short on a busy Mac.
let results = tmp + "results.txt"
FileManager.default.createFile(atPath: results, contents: nil)
func say(_ line: String) {
  print(line)
  let h = FileHandle(forWritingAtPath: results)!
  h.seekToEndOfFile(); h.write((line + "\n").data(using: .utf8)!); h.closeFile()
}
func player(_ label: String, _ path: String) {
  say("RESULT \(label): \(PlayerDecode.decode(path))")
}
player("player-before", input)
let mp3 = tmp + "out.mp3", m4a = tmp + "out.m4a", wav = tmp + "out.wav"
say("RESULT convert-mp3: \(Converter.run(["-hide_banner", "-i", input, "-c:a", "libmp3lame", "-b:a", "256k", "-y", mp3]))")
say("RESULT convert-m4a: \(Converter.run(["-hide_banner", "-i", input, "-c:a", "aac", "-b:a", "256k", "-y", m4a]))")
say("RESULT convert-wav: \(Converter.run(["-hide_banner", "-i", mp3, "-y", wav]))")
say("RESULT probe-mp3: \(Converter.probe(mp3))")
player("player-after", input)
player("player-converted", m4a)
say("DONE")
exit(0)
