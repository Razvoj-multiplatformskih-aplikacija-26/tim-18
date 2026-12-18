Pod::Spec.new do |s|
  s.name             = 'marshal_location'
  s.version          = '0.1.0'
  s.summary          = 'Where the marshal stands, from CoreLocation.'
  s.homepage         = 'https://github.com/Razvoj-multiplatformskih-aplikacija-26/tim-18'
  s.author           = 'tim-18'
  s.source           = { :path => '.' }
  s.source_files     = 'marshal_location/Sources/marshal_location/**/*'
  s.dependency 'Flutter'
  s.frameworks       = 'CoreLocation'
  s.platform         = :ios, '13.0'
  s.swift_version    = '5.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
end
