# Uncomment the next line to define a global platform for your project
# platform :ios, '9.0'

target 'Wardrobee' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  # Pods for Moveney-SwiftUI
 pod 'AlamofireObjectMapper', '~> 5.2'
 pod 'IQKeyboardManagerSwift'
 pod 'lottie-ios'
 pod 'NotificationBannerSwift', '~> 3.0.0'
 pod 'Kingfisher', '~> 8.0'
 pod "VisualEffectView"
 pod 'GoogleSignIn'
 pod 'AWSCore'
 pod 'AWSS3'
 pod 'Firebase/Crashlytics'
 
 
end

post_install do |installer|
    installer.generated_projects.each do |project|
          project.targets.each do |target|
              target.build_configurations.each do |config|
                  config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '16.0'
               end
          end
   end
end
