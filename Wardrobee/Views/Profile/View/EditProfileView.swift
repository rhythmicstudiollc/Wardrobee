//
//  EditProfileView.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 25/08/25.
//

import SwiftUI
import Kingfisher
import AVFoundation

struct EditProfileView: View {
    
    @Binding var path: NavigationPath
    @State var fullName:String = ""
    @State var email:String = ""
    @State private var isLoading = false
    @State private var animate = false
    @StateObject private var viewModel = EditProfileViewModel()
    @State private var showMediaSheet = false
    @State private var showImagePicker = false
    @State private var sourceType: UIImagePickerController.SourceType = .camera
    @State private var mediaTypes: [String] = [UTType.image.identifier]
    @State private var selectedImage: UIImage?
    var profileImageAwsURL:String? = nil
    @EnvironmentObject var globalData: GlobalData
    @FocusState private var isFocused: Bool
    
    var body: some View {
        GeometryReader { geometry in
            VStack {
                //MARK: - Header
                headerView
                
                //MARK: - Profile
                profileView(geometry: geometry)
                    .onTapGesture {
                        showMediaSheet = true
                    }
                
                //MARK: - TextField
                VStack(spacing: 18){
                    VStack(spacing: 8){
                        Text("Full name")
                            .fontModifier(font: .medium, size: 14, color: .black)
                            .frame(maxWidth: .infinity,alignment: .leading)
                        fullNameTextFieldView
                    }
                    VStack(spacing: 8){
                        Text("Email")
                            .fontModifier(font: .medium, size: 14, color: .black.opacity(0.3))
                            .frame(maxWidth: .infinity,alignment: .leading)
                        emailTextFieldView
                    }
                    .disabled(true)
                }
                .padding(.top,40)
                .padding(.horizontal,24)
                Spacer()
                
                //MARK: - Button
                buttonView
            }
            .toolbar(.hidden, for: .tabBar)
            .navigationBarBackButtonHidden(true)
            .background(Color.background)
            .background(EnablePopGesture())
            .onAppear{
                self.viewModel.fetchData()
                if let user = viewModel.user{
                    if let fullName = user.fullName?.trimmingCharacters(in: .whitespacesAndNewlines){
                        self.fullName = fullName
                    }
                    if let email = user.email{
                        self.email = email
                    }
                }
                animate = true
                self.isFocused = true
            }
            .confirmationDialog(
                "Choose media source",
                isPresented: $showMediaSheet,
                titleVisibility: .visible
            ) {
                Button("Gallery") {
                    sourceType = .photoLibrary
                    mediaTypes = [UTType.image.identifier]
                    showImagePicker = true
                }
                Button("Camera") {
                    checkCameraPermission { granted in
                        if granted {
                            sourceType = .camera
                            mediaTypes = [UTType.image.identifier]
                            showImagePicker = true
                        } else {
                            showCameraAccessAlert()
                        }
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(
                    sourceType: sourceType,
                    mediaTypes: mediaTypes,
                    allowsEditing: true
                ) { result in
                    switch result {
                    case .image(let image):
                        self.selectedImage = image.wxCompress()
                    case .video(let url):
                        self.selectedImage = nil
                    }
                }
            }
            .allowsHitTesting(!isLoading)
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HeaderView(isHidderProgessBar:true, isHeaderLabelShow: true, headerLabel: "Edit Profile") {
            path.removeLast()
        } cloneAction: {
            // Extra action if needed
        }
    }
    
    // MARK: - Profile
    private func profileView(geometry: GeometryProxy) -> some View {
        let safeWidth = max(geometry.size.width, 0)
        let imageSize = safeWidth * 0.2
        
        return VStack(spacing: 7) {
            Group {
                if let selectedImage = selectedImage {
                    // Show selected image
                    Image(uiImage: selectedImage)
                        .resizable()
                        .scaledToFill()
                } else if let profilePic = viewModel.user?.profilePic,
                          let url = URL(string: profilePic) {
                    // Show from server
                    KFImage(url)
                        .placeholder {
                            ZStack {
                                Image("profile_placeholder")
                                    .resizable()
                                    .scaledToFill()
                                
                                ProgressView()
                                    .tint(.roseBrown)
                            }
                        }
                        .resizable()
                        .scaledToFill()
                } else {
                    // Placeholder if nothing else
                    Image("profile_placeholder")
                        .resizable()
                        .scaledToFill()
                }
            }
            .frame(width: imageSize, height: imageSize)
            .clipShape(Circle())
            .padding(5)
            .overlay(alignment: .bottomTrailing) {
                Image(.cameraEditProfileIcon)
            }
            
            Text("Change profile")
                .fontModifier(font: .medium, size: 14, color: .black)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 40)
    }
    
    //MARK:- UITextField
    private var fullNameTextFieldView: some View {
        TextFieldView(
            placeholder: "Enter your full name",
            text: $fullName,
            keyboardType: .default,
            height: 50,
            fontTypes: .regular
        )
        .focused($isFocused)
        .submitLabel(.continue)
        .onSubmit {
            print("Submit")
        }
    }
    
    private var emailTextFieldView: some View {
        TextFieldView(
            placeholder: "Enter your email",
            text: $email,
            keyboardType: .emailAddress,
            height: 50,
            normalColor: .black.opacity(0.2),
            textColor: .black.opacity(0.3),
            fontTypes: .regular
        )
    }
    
    private var buttonView: some View {
        ButtonView(
            title: "Save",
            backgroundColor: .black,
            borderColor: .white,
            textColor: .white,
            font: .medium,
            fontSize: 16,
            cornerRadius: 10,
            isLoading: $isLoading
        ) {
            if let selectedImage = self.selectedImage{
                self.isLoading = true
                self.uploadProfile(selectedImage: selectedImage)
            }else{
                if fullName != viewModel.user?.fullName{
                    self.isLoading = true
                    self.updateProfileData()
                }else{
                    self.globalData.isUpdateUserData = true
                    path.removeLast()
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 10)
        .opacity(animate ? 1 : 0)
        .animation(.easeOut(duration: 1.0), value: animate)
    }

    //Check camera permission
    private func checkCameraPermission(completion: @escaping (Bool) -> Void) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            completion(true)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
        case .denied, .restricted:
            completion(false)
        @unknown default:
            completion(false)
        }
    }
    
    // Show alert (UIKit bridge inside SwiftUI)
    private func showCameraAccessAlert() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = windowScene.windows.first?.rootViewController else {
            return
        }
        
        let alert = UIAlertController(
            title: "Settings",
            message: "The \(APPLICATION_NAME) app cannot access the camera. Please allow camera access in Settings to continue.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let appSettings = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(appSettings)
            }
        })
        
        root.present(alert, animated: true)
    }
    
    func uploadProfile(selectedImage:UIImage) {
        self.viewModel.uploadProfileImageToAWS(selectedImage: selectedImage) {[self] profileURL in
            self.storeMediaTemporarily(profileURL: profileURL)
            self.updateProfileData(profileURL: profileURL)
        }failure: {
            self.isLoading = false
        }
    }
    
    func storeMediaTemporarily(profileURL: String?) {
        let param = PathRequest(path: profileURL)
        self.viewModel.storeMediaTemporarily(param: param.toJSON())
    }
    
    func updateProfileData(profileURL: String? = nil) {
        let param = UpdateUserRequest(fullName: fullName, profilePic: profileURL)
        self.viewModel.updateUser(parameters: param.toJSON()) {
            self.isLoading = false
            self.globalData.isUpdateUserData = true
            self.path.removeLast()
        } failure: {
            self.isLoading = false
        }
    }
}

