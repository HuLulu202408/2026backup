Pod::Spec.new do |spec|
  spec.name         = 'AJMapManager'
  spec.version      = '1.0.0'
  spec.summary      = 'SDK-neutral map and location facade for iOS'
  spec.description  = 'Objective-C static framework facade for map lifecycle, location, search, coordinate conversion and service-area checks.'
  spec.homepage     = 'https://example.invalid/AJMapManager'
  spec.license      = { :type => 'Proprietary' }
  spec.author       = { 'Hajime' => 'engineering@hajime.invalid' }
  spec.source       = { :path => '.' }
  spec.platform     = :ios, '15.0'
  spec.requires_arc = true
  spec.static_framework = true
  spec.source_files = 'AJMapManager/**/*.{h,m}'
  spec.public_header_files = 'AJMapManager/AJMapManagerKit.h', 'AJMapManager/AJMapManager.h', 'AJMapManager/AJMapModels.h', 'AJMapManager/AJMapProvider.h', 'AJMapManager/AJMapResourceProvider.h'
  spec.frameworks = 'UIKit', 'MapKit', 'CoreLocation', 'Foundation', 'Network'
end
