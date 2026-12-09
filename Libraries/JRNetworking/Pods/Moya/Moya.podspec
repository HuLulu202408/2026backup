Pod::Spec.new do |spec|
  spec.name = 'Moya'
  spec.version = '15.0.0'
  spec.summary = 'Network abstraction layer written in Swift.'
  spec.homepage = 'https://github.com/Moya/Moya'
  spec.license = { :type => 'MIT' }
  spec.author = { 'Moya' => 'Moya contributors' }
  spec.source = { :path => '.' }
  spec.source_files = 'Sources/Moya/**/*.swift'
  spec.dependency 'Alamofire'
  spec.ios.deployment_target = '15.0'
end
