Pod::Spec.new do |spec|
  spec.name = 'Alamofire'
  spec.version = '5.12.2'
  spec.summary = 'HTTP networking library for Swift.'
  spec.homepage = 'https://github.com/Alamofire/Alamofire'
  spec.license = { :type => 'MIT' }
  spec.author = { 'Alamofire Software Foundation' => 'info@alamofire.org' }
  spec.source = { :path => '.' }
  spec.source_files = 'Source/**/*.swift'
  spec.resource_bundles = { 'Alamofire' => ['Source/PrivacyInfo.xcprivacy'] }
  spec.ios.deployment_target = '15.0'
end
