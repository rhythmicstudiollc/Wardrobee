//
//  AppleLoginManager.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 27/08/25.
//

import Foundation
import AuthenticationServices

/// Delegate protocol to handle Apple Sign In results
protocol AppleSignInHelperDelegate: AnyObject {
    func appleSignInDidSucceed(user: AppleUser)
    func appleSignInDidFail(error: Error)
}

/// Struct to hold Apple user details
struct AppleUser {
    let userId: String
    let email: String?
    let firstName: String?
    let lastName: String?
    let identityToken: String?
}

class AppleSignInCoordinator: NSObject {
    static let shared = AppleSignInCoordinator()
    
    private var completion: ((Result<AppleUser, Error>) -> Void)?
    
    func startSignIn(completion: @escaping (Result<AppleUser, Error>) -> Void) {
        self.completion = completion
        let provider = ASAuthorizationAppleIDProvider()
        let request = provider.createRequest()
        request.requestedScopes = [.fullName, .email]
        
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
    }
}

extension AppleSignInCoordinator: ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
            let user = AppleUser(
                userId: credential.user,
                email: credential.email,
                firstName: credential.fullName?.givenName,
                lastName: credential.fullName?.familyName,
                identityToken: credential.identityToken.flatMap { String(data: $0, encoding: .utf8) }
            )
            completion?(.success(user))
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        completion?(.failure(error))
    }
    
    // Required: tell Apple where to show the login sheet
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first ?? UIWindow()
    }
}
