//
//  GoogleLoginManager.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 27/08/25.
//

import Foundation
import GoogleSignIn
import UIKit

struct GoogleUser {
    let id: String
    let name: String?
    let email: String?
    let profileImageURL: URL?
    let idToken: String?
}

class GoogleSignInCoordinator: NSObject {
    static let shared = GoogleSignInCoordinator()
    private var completion: ((Result<GoogleUser, Error>) -> Void)?
    
    func startSignIn(completion: @escaping (Result<GoogleUser, Error>) -> Void) {
        self.completion = completion
        
        guard let viewController = UIApplication.shared.topMostViewController() else {
            completion(.failure(NSError(domain: "GoogleLogin", code: -1, userInfo: [NSLocalizedDescriptionKey: "No root view controller found"])))
            return
        }
        
        // Ensure previous session is cleared
        GIDSignIn.sharedInstance.signOut()
        
        GIDSignIn.sharedInstance.signIn(withPresenting: viewController, hint: nil) { result, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let user = result?.user else {
                completion(.failure(NSError(domain: "GoogleLogin", code: -2, userInfo: [NSLocalizedDescriptionKey: "No user found"])))
                return
            }
            
            let googleUser = GoogleUser(
                id: user.userID ?? "",
                name: user.profile?.name,
                email: user.profile?.email,
                profileImageURL: user.profile?.imageURL(withDimension: 200),
                idToken: user.idToken?.tokenString
            )
            
            completion(.success(googleUser))
        }
    }
}



extension UIApplication {
    func topMostViewController(base: UIViewController? = nil) -> UIViewController? {
        let root = base ?? (connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.windows.first?.rootViewController }
            .first)
        
        if let nav = root as? UINavigationController {
            return topMostViewController(base: nav.visibleViewController)
        }
        if let tab = root as? UITabBarController {
            return topMostViewController(base: tab.selectedViewController)
        }
        if let presented = root?.presentedViewController {
            return topMostViewController(base: presented)
        }
        return root
    }
}
