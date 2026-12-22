# Same linking settings as react-native-audio-api's FFmpeg.
Pod::Spec.new do |s|
  s.name = 'RNAudioAPI'
  s.version = '0.12.2'
  s.summary = 'x'
  s.author = 'x'
  s.homepage = 'https://example.com'
  s.license = 'MIT'
  s.platforms = { :ios => '15.1' }
  s.source = { git: '' }
  s.vendored_frameworks = %w[libavcodec libavformat libavutil libswresample].map { |l| "ffmpeg_ios/#{l}.xcframework" }
  s.source_files = '*.{h,mm}'
  s.public_header_files = 'PlayerDecode.h'
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'CLANG_CXX_LANGUAGE_STANDARD' => 'c++20',
    'HEADER_SEARCH_PATHS' => '"$(PODS_TARGET_SRCROOT)/include_ffmpeg"',
  }
end
