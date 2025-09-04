//
//  LoginViewController.swift
//  papaBubaApp
//
//  Created by Vadim Bashurov on 04.09.2025.
//

import Foundation
import UIKit
import AuthenticationServices
import FirebaseAuth

final class LoginViewController: UIViewController {
    @IBOutlet weak var googleButton: UIButton!
    @IBOutlet weak var appleButtonContainer: UIView!
    @IBOutlet weak var spinner: UIActivityIndicatorView!
    @IBOutlet weak var termsTextView: UITextView!
    
    
    private let vm = LoginViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        spinner.hidesWhenStopped = true
        setupAppleButton()
        googleButton.layer.cornerRadius = 6
        setupTerms()
        // If already signed-in (e.g., app relaunch) and you want to skip:
        /*
         Auth.auth().addStateDidChangeListener { [weak self] _, user in
         guard let self = self else { return }
         if user != nil {
         Task { try? await self.vm.finalizeBackendLogin(); self.routeIfReady() }
         }
         }
         */
    }
    
    
      
private func setupTerms() {
    
    let text = "By continuing, you agree to the Terms of Service and Privacy Policy."
    let attr = NSMutableAttributedString(string: text, attributes: [
        .foregroundColor: UIColor.black,
        .font: UIFont.systemFont(ofSize: 15)
    ])
    attr.addAttributes([
        .link: URL(string: "https://example.com/terms")!,
        .foregroundColor: UIColor.systemBlue,
        .underlineStyle: NSUnderlineStyle.single.rawValue
    ], range: (text as NSString).range(of: "Terms of Service"))
    
    attr.addAttributes([
        .link: URL(string: "https://example.com/privacy")!,
        .foregroundColor: UIColor.systemBlue,
        .underlineStyle: NSUnderlineStyle.single.rawValue
    ], range: (text as NSString).range(of: "Privacy Policy"))
    
    termsTextView.attributedText = attr
    termsTextView.isEditable = false
    termsTextView.isScrollEnabled = false
    termsTextView.textContainerInset = .zero
    termsTextView.textContainer.lineFragmentPadding = 0
    termsTextView.linkTextAttributes = [.foregroundColor: UIColor.systemBlue]
}

  private func setupAppleButton() {
      let btn = ASAuthorizationAppleIDButton(type: .continue, style: .white)
    btn.addTarget(self, action: #selector(appleTapped), for: .touchUpInside)
    btn.frame = appleButtonContainer.bounds
  
    btn.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      btn.layer.cornerRadius = 12
    
    appleButtonContainer.addSubview(btn)
  }

  @IBAction func googleTapped(_ sender: UIButton) {
    Task { [weak self] in
      guard let self = self else { return }
      self.spinner.startAnimating()
      await self.vm.signInWithGoogle(presenting: self)
      self.spinner.stopAnimating()
      self.routeIfReady()
      if let err = self.vm.errorText { self.showError(err) }
    }
  }

  @objc private func appleTapped() {
    let provider = ASAuthorizationAppleIDProvider()
    let request = provider.createRequest()
    vm.startApple(request: request)
    let controller = ASAuthorizationController(authorizationRequests: [request])
    controller.delegate = self
    controller.presentationContextProvider = self
    controller.performRequests()
  }

  private func routeIfReady() {
    guard vm.me != nil else { return }
    let vc = storyboard!.instantiateViewController(withIdentifier: "WelcomeViewController")
    navigationController?.setViewControllers([vc], animated: true)
  }

  private func showError(_ message: String) {
    let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "OK", style: .default))
    present(alert, animated: true)
  }
}

extension LoginViewController: ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
  func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor { view.window! }

  func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
    Task { [weak self] in
      guard let self = self else { return }
      self.spinner.startAnimating()
      await self.vm.handleAppleCompletion(authorization: authorization)
      self.spinner.stopAnimating()
      self.routeIfReady()
      if let err = self.vm.errorText { self.showError(err) }
    }
  }

  func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
    showError(error.localizedDescription)
  }
}
