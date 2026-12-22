Pod::Spec.new do |s|
  s.name           = 'IconTest'
  s.version        = '0.1.0'
  s.summary        = 'Switches the home screen icon to match the app theme.'
  s.description    = 'Switches between the icons that the plugin puts in the app.'
  s.author         = 'test'
  s.homepage       = 'https://example.com'
  s.license        = { :type => 'UNLICENSED' }
  s.platforms      = { :ios => '15.1' }
  s.source         = { git: '' }
  s.static_framework = true

  s.dependency 'ExpoModulesCore'

  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
  }

  s.source_files = '*.swift'
end
