//
//  WelcomeViewController.swift
//  papaBubaApp
//
//  Created by Vadim Bashurov on 04.09.2025.
//

import Foundation
import UIKit
import FirebaseAuth

final class WelcomeViewController: UIViewController {
  @IBOutlet weak var nameLabel: UILabel!

  override func viewDidLoad() {
    super.viewDidLoad()
    let name = Auth.auth().currentUser?.displayName
            ?? Auth.auth().currentUser?.email
            ?? "User"
    nameLabel.text = "Welcome, \(name)"
  }

  @IBAction func logoutTapped(_ sender: Any) {
    do {
      try Auth.auth().signOut()
    } catch {
      print("Sign-out error:", error)
    }
    navigationController?.popToRootViewController(animated: true)
  }
}
