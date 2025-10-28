//
//  Utility.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 15/07/25.
//

import Foundation
import UIKit
import Alamofire
import SwiftUICore
import NotificationBannerSwift
import Kingfisher
import SwiftUI
import SafariServices

class Utility: NSObject {
    
    //MARK: - Alert
    class func showAlert(vc: UIViewController? = nil, message: String, style: BannerStyle) {
        self.dismissPreviousBanner()
        DispatchQueue.main.async {
            fightToastBanner = FloatingNotificationBanner(title: APPLICATION_NAME, subtitle: message, style: style)
            fightToastBanner?.subtitleLabel?.numberOfLines = 0
            fightToastBanner?.autoDismiss = true
            fightToastBanner?.show()
        }
    }
    
    class func showNoInternetConnectionAlertDialog(vc: UIViewController? = nil) {
        self.dismissPreviousBanner()
        DispatchQueue.main.async {
            fightToastBanner = FloatingNotificationBanner(title: APPLICATION_NAME, subtitle: "It seems you are not connected to the internet. Kindly connect and try again.", style: .danger)
            fightToastBanner?.subtitleLabel?.numberOfLines = 0
            fightToastBanner?.autoDismiss = true
            fightToastBanner?.show()
        }
    }
    
    class func dismissPreviousBanner(){
        if banner != nil{
            banner?.dismiss()
        }
        if fightToastBanner != nil{
            fightToastBanner?.dismiss()
        }
    }
    
    class func countryFlag(_ countryCode: String)  -> String {
        countryCode
            .unicodeScalars
            .map({ 127397 + $0.value })
            .compactMap(UnicodeScalar.init)
            .map(String.init)
            .joined()
    }
    
    class func getUIcolorfromHex(hex:String) -> UIColor {
        var cString:String = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        
        if (cString.hasPrefix("#")) {
            cString.remove(at: cString.startIndex)
        }
        
        if ((cString.count) != 6) {
            return UIColor.gray
        }
        
        var rgbValue:UInt32 = 0
        Scanner(string: cString).scanHexInt32(&rgbValue)
        
        return UIColor(
            red: CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0,
            blue: CGFloat(rgbValue & 0x0000FF) / 255.0,
            alpha: CGFloat(1.0)
        )
    }
    
    class func heavyTouch(){
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }
    
    class func lightTouch(){
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    //MARK: reachability
    class func isInternetAvailable() -> Bool
    {
        var  isAvailable : Bool
        isAvailable = true
        let reachability = Reachability()!
        if(reachability.connection == .none)
        {
            isAvailable = false
        }
        else
        {
            isAvailable = true
        }
        
        return isAvailable
        
    }
    
    class func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    @MainActor
    class func setImage(_ imageUrl: String!,
                        isProfile: Bool = false,
                        imageView: KFCrossPlatformImageView!,
                        isWhiteLoader: Bool = false) {
        
        let placeholderString = isProfile ? "" : ""
        
        guard let urlString = imageUrl,
              !urlString.isEmpty,
              let url = URL(string: urlString) else {
            imageView?.image = UIImage(named: placeholderString)
            return
        }
        
        imageView.kf.indicatorType = .activity
        imageView.kf.indicator?.view.tintColor = isWhiteLoader ? .white : .gray
        
        // Add this to make sure large GIFs load smoother
        imageView.kf.setImage(
            with: url,
            placeholder: UIImage(named: placeholderString),
            options: [.cacheOriginalImage],
            completionHandler: { result in
                
            }
        )
    }
    
    class func preloadMedia(_ urlStrings: [String], completion: @escaping () -> Void) {
        DispatchQueue.global(qos: .background).async {
            let urls = urlStrings.compactMap { URL(string: $0) }
            
            let prefetcher = ImagePrefetcher(
                urls: urls,
                options: [.cacheOriginalImage, .preloadAllAnimationData, .forceRefresh],
                completionHandler: { skipped, failed, completed in
                    print("✅ Preloading complete")
                    print("✅ Completed: \(completed.count), ❌ Failed: \(failed.count), ⏭️ Skipped: \(skipped.count)")
                    
                    // ✅ Call the UI-related code on the main thread
                    DispatchQueue.main.async {
                        completion()
                    }
                }
            )
            
            prefetcher.start()
        }
    }
    
    class func getFileFromDocumentDirectory(fileName: String) -> String?{
        let documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0] as String
        let filePath = URL(fileURLWithPath: documentsPath).appendingPathComponent(fileName).path
        if FileManager.default.fileExists(atPath: filePath) {
            return URL(fileURLWithPath: filePath).absoluteString
        } else {
            return nil
        }
    }
    
    class func documentsDirPath() -> URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        return paths ?? getTempDirectoryPath()
    }
    
    class func getTempDirectoryPath() -> URL {
        let tempDirectoryPath = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        return tempDirectoryPath
    }
    
    class func writeImageToTemporaryDirectory(image: UIImage) -> URL? {
        let filename = ProcessInfo.processInfo.globallyUniqueString + ".jpg"
        let temporaryDirectoryURL = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        if let imageData = image.jpegData(compressionQuality: 1.0) {
            do {
                try imageData.write(to: temporaryDirectoryURL)
                return temporaryDirectoryURL
            } catch {
                print("Error writing image to temporary directory: \(error)")
                return nil
            }
        } else {
            print("Error converting image to JPEG data")
            return nil
        }
    }
}

extension UIImage {
    static func gradientImageWithBounds(bounds: CGRect, colors: [CGColor]) -> UIImage {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = bounds
        gradientLayer.colors = colors
        
        UIGraphicsBeginImageContext(gradientLayer.bounds.size)
        gradientLayer.render(in: UIGraphicsGetCurrentContext()!)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image!
    }
}

extension Color {
    init(hex: String) {
        self.init(UIColor(hex: hex))
    }
}

extension UIColor {
    convenience init(hex: String) {
        var hexFormatted = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if hexFormatted.hasPrefix("#") {
            hexFormatted.remove(at: hexFormatted.startIndex)
        }

        var rgbValue: UInt64 = 0
        Scanner(string: hexFormatted).scanHexInt64(&rgbValue)

        let r = CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0
        let g = CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0
        let b = CGFloat(rgbValue & 0x0000FF) / 255.0

        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}

enum AppNavigator {
    static func setRoot<Content: View>(_ view: Content) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else { return }

        let hostingController = UIHostingController(
            rootView: view.environmentObject(GlobalData())
        )
        window.rootViewController = hostingController
        window.makeKeyAndVisible()
    }
}

extension UIApplication {
    var tabBarHeight: CGFloat {
        guard let windowScene = connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first,
              let tabBarController = window.rootViewController?.children.first(where: { $0 is UITabBarController }) as? UITabBarController
        else {
            return 0
        }
        return tabBarController.tabBar.frame.height
    }
}
