import FirebaseAuth
import Foundation
import Observation

@MainActor
@Observable
final class AuthenticationSession {
    private(set) var email: String?
    private(set) var displayName: String?
    private(set) var isSignedIn = false
    var signOutFailed = false

    @ObservationIgnored private var listener: AuthStateDidChangeListenerHandle?

    func start() {
        guard listener == nil else { return }
        let auth = Auth.auth()
        updateUser(auth.currentUser)
        listener = auth.addStateDidChangeListener { [weak self] _, _ in
            Task { @MainActor in
                self?.updateUser(Auth.auth().currentUser)
            }
        }
    }

    func stop() {
        guard let listener else { return }
        Auth.auth().removeStateDidChangeListener(listener)
        self.listener = nil
    }

    func signIn(email: String, password: String) async throws {
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        updateUser(result.user)
    }

    func signUp(email: String, password: String, displayName: String) async throws {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        let profile = result.user.createProfileChangeRequest()
        profile.displayName = displayName
        do {
            try await profile.commitChanges()
        } catch {
            updateUser(Auth.auth().currentUser)
            throw ProfileUpdateError()
        }
        updateUser(Auth.auth().currentUser)
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
            updateUser(nil)
        } catch {
            signOutFailed = true
        }
    }

    private func updateUser(_ user: FirebaseAuth.User?) {
        email = user?.email
        displayName = user?.displayName
        isSignedIn = user != nil
    }

    struct ProfileUpdateError: Error {}
}
