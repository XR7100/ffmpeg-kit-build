# Same linking settings as the app's module.
Pod::Spec.new do |s|
  s.name = 'NotestreamConverter'
  s.version = '0.1.0'
  s.summary = 'x'
  s.author = 'x'
  s.homepage = 'https://example.com'
  s.license = 'LGPL-3.0'
  s.platforms = { :ios => '15.1' }
  s.source = { git: '' }
  s.static_framework = true
  s.vendored_frameworks = 'Frameworks/*.xcframework'
  s.frameworks = 'AudioToolbox', 'CoreMedia', 'AVFoundation'
  s.libraries = 'z', 'bz2', 'c++', 'iconv'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.source_files = '*.swift'
end
