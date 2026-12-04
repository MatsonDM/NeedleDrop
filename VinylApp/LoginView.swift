//
//  LoginView.swift
//  VinylApp
//
//  Created by Swift Class User on 11/30/26.
//

import SwiftUI
import FirebaseAuth

// A plop-in login screen for email / password sign-in with Firebase Authentication.
// It does not open the next screen itself. ContentView is listening to Firebase and
// switches screens as soon as a sign up or log in succeeds.
struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var alertMessage = ""
    @State private var alertIsPresented = false

    var body: some View {
        VStack {
            Image("Needledrop") // add an image named "logo" to the Assets catalog
                .resizable()
                .scaledToFit()
            HStack {
                Text("Needle")
                    .font(.custom("Shrikhand-Regular", size: 50))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Text("Drop")
                    .foregroundStyle(.orange)
                    .font(.custom("Shrikhand-Regular", size: 50))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            }

            TextField("email", text: $email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never) // do not capitalize the first letter of an email
                .autocorrectionDisabled()

            SecureField("password (6 or more characters)", text: $password) // a TextField that hides what is typed

            HStack {
                Button("Sign Up") {
                    signUp()
                }
                Button("Log In") {
                    logIn()
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(email.isEmpty || password.count < 6) // Firebase requires at least 6 characters
            .padding(.top)
            .tint(.orange)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(white: 0.15).ignoresSafeArea())
        .textFieldStyle(.roundedBorder)
        .font(.title2)
        .alert(alertMessage, isPresented: $alertIsPresented) { // a pop-up message, shown when alertIsPresented is true
            Button("OK") { }
        }
    }

    func signUp() {
        Task {
            do {
                try await Auth.auth().createUser(withEmail: email, password: password) // creates the account AND signs in
            } catch {
                print("😡 ERROR: Sign up failed for \(email). \(error.localizedDescription)")
                alertMessage = "Sign up failed. \(error.localizedDescription)"
                alertIsPresented = true
            }
        }
    }

    func logIn() {
        Task {
            do {
                try await Auth.auth().signIn(withEmail: email, password: password)
            } catch {
                print("😡 ERROR: Log in failed for \(email). \(error.localizedDescription)")
                alertMessage = "Log in failed. \(error.localizedDescription)"
                alertIsPresented = true
            }
        }
    }
}

#Preview {
    LoginView()
}
