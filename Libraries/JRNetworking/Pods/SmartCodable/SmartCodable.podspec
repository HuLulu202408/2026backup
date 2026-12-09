Pod::Spec.new do |spec|
  spec.name = 'SmartCodable'
  spec.version = '6.0.8'
  spec.summary = 'Smart Codable support used by JRNetworking.'
  spec.homepage = 'https://github.com/chenyuhang/SmartCodable'
  spec.license = { :type => 'MIT' }
  spec.author = { 'SmartCodable' => 'open-source' }
  spec.source = { :path => '.' }
  spec.source_files = 'Sources/SmartCodable/**/*.swift'
  spec.ios.deployment_target = '15.0'
end
