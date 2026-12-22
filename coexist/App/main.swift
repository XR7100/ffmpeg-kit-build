import Foundation
import UIKit
import NotestreamConverter
import RNAudioAPI

// Prints one RESULT line per check and exits. Run with simctl launch --console.
setvbuf(stdout, nil, _IONBF, 0)
let input = CommandLine.arguments[1]
let tmp = NSTemporaryDirectory()
func player(_ label: String, _ path: String) {
  print("RESULT \(label): \(PlayerDecode.decode(path))")
}
player("player-before", input)
let mp3 = tmp + "out.mp3", m4a = tmp + "out.m4a", wav = tmp + "out.wav"
print("RESULT convert-mp3: \(Converter.run(["-hide_banner", "-i", input, "-c:a", "libmp3lame", "-b:a", "256k", "-y", mp3]))")
print("RESULT convert-m4a: \(Converter.run(["-hide_banner", "-i", input, "-c:a", "aac", "-b:a", "256k", "-y", m4a]))")
print("RESULT convert-wav: \(Converter.run(["-hide_banner", "-i", mp3, "-y", wav]))")
print("RESULT probe-mp3: \(Converter.probe(mp3))")
player("player-after", input)
player("player-converted", m4a)
print("DONE")
exit(0)
