import UIKit

final class ViewController: UIViewController {
    private let navy = UIColor(red: 0.055, green: 0.12, blue: 0.22, alpha: 1)
    private let accent = UIColor(red: 0.20, green: 0.68, blue: 0.91, alpha: 1)
    private let emailField = UITextField()
    private let passwordField = UITextField()
    private let loginButton = UIButton(type: .system)
    private let messageLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        buildUI()
    }

    private func buildUI() {
        view.backgroundColor = navy
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        let content = UIView()
        content.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(content)
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: scroll.topAnchor),
            content.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            content.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            content.widthAnchor.constraint(equalTo: scroll.widthAnchor)
        ])

        let logo = UIImageView(image: UIImage(systemName: "bag.fill"))
        logo.tintColor = navy
        logo.backgroundColor = accent
        logo.contentMode = .scaleAspectFit
        logo.layer.cornerRadius = 22
        logo.clipsToBounds = true
        logo.translatesAutoresizingMaskIntoConstraints = false
        logo.contentMode = .center
        let logoConfig = UIImage.SymbolConfiguration(pointSize: 34, weight: .bold)
        logo.image = UIImage(systemName: "bag.fill", withConfiguration: logoConfig)
        
        let brand = UILabel()
        brand.text = "PhoneWala"
        brand.font = .systemFont(ofSize: 31, weight: .bold)
        brand.textColor = .white

        let tagline = UILabel()
        tagline.text = "Welcome back"
        tagline.font = .systemFont(ofSize: 26, weight: .semibold)
        tagline.textColor = .white

        let subtitle = UILabel()
        subtitle.text = "Sign in to your account to continue."
        subtitle.font = .systemFont(ofSize: 15)
        subtitle.textColor = UIColor.white.withAlphaComponent(0.65)

        let emailLabel = makeLabel("Email or phone number")
        styleField(emailField, placeholder: "Enter email or phone", icon: "person")
        emailField.keyboardType = .emailAddress
        emailField.autocapitalizationType = .none
        emailField.textContentType = .username

        let passwordLabel = makeLabel("Password")
        styleField(passwordField, placeholder: "Enter your password", icon: "lock")
        passwordField.isSecureTextEntry = true
        passwordField.textContentType = .password

        let eye = UIButton(type: .system)
        eye.setImage(UIImage(systemName: "eye"), for: .normal)
        eye.tintColor = .gray
        eye.addTarget(self, action: #selector(togglePassword), for: .touchUpInside)
        passwordField.rightView = eye
        passwordField.rightViewMode = .always

        let forgot = UIButton(type: .system)
        forgot.setTitle("Forgot password?", for: .normal)
        forgot.setTitleColor(accent, for: .normal)
        forgot.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        forgot.contentHorizontalAlignment = .right
        forgot.addTarget(self, action: #selector(forgotPassword), for: .touchUpInside)

        loginButton.setTitle("Sign In", for: .normal)
        loginButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .bold)
        loginButton.setTitleColor(navy, for: .normal)
        loginButton.backgroundColor = accent
        loginButton.layer.cornerRadius = 15
        loginButton.translatesAutoresizingMaskIntoConstraints = false
        loginButton.heightAnchor.constraint(equalToConstant: 54).isActive = true
        loginButton.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)

        messageLabel.text = ""
        messageLabel.textColor = UIColor.white.withAlphaComponent(0.6)
        messageLabel.font = .systemFont(ofSize: 13)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        let footer = UILabel()
        footer.text = "Secure sign-in • PhoneWala"
        footer.font = .systemFont(ofSize: 13)
        footer.textColor = UIColor.white.withAlphaComponent(0.4)
        footer.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [logo, brand, tagline, subtitle, emailLabel, emailField, passwordLabel, passwordField, forgot, loginButton, messageLabel, footer])
        stack.axis = .vertical
        stack.spacing = 15
        stack.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(stack)
        logo.heightAnchor.constraint(equalToConstant: 72).isActive = true
        logo.widthAnchor.constraint(equalToConstant: 72).isActive = true
        logo.leadingAnchor.constraint(equalTo: stack.leadingAnchor).isActive = true
        emailField.heightAnchor.constraint(equalToConstant: 54).isActive = true
        passwordField.heightAnchor.constraint(equalToConstant: 54).isActive = true

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: content.safeAreaLayoutGuide.topAnchor, constant: 40),
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 28),
            stack.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -28),
            stack.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -35)
        ])
    }

    private func makeLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.textColor = UIColor.white.withAlphaComponent(0.85)
        return label
    }

    private func styleField(_ field: UITextField, placeholder: String, icon: String) {
        field.placeholder = placeholder
        field.backgroundColor = UIColor.white
        field.layer.cornerRadius = 14
        field.layer.borderWidth = 1
        field.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        field.leftView = UIImageView(image: UIImage(systemName: icon))
        if let iconView = field.leftView as? UIImageView {
            iconView.tintColor = .gray
            iconView.contentMode = .center
            iconView.frame = CGRect(x: 0, y: 0, width: 46, height: 54)
        }
        field.leftViewMode = .always
        field.font = .systemFont(ofSize: 16)
        field.textColor = .black
        field.clearButtonMode = .whileEditing
        field.translatesAutoresizingMaskIntoConstraints = false
    }

    @objc private func togglePassword() {
        passwordField.isSecureTextEntry.toggle()
    }

    @objc private func forgotPassword() {
        let alert = UIAlertController(title: "Forgot password?", message: "Password reset needs to be connected to your account service.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func loginTapped() {
        guard let email = emailField.text, !email.trimmingCharacters(in: .whitespaces).isEmpty,
              let password = passwordField.text, !password.isEmpty else {
            messageLabel.text = "Please enter both your email/phone and password."
            return
        }
        messageLabel.text = ""
        let alert = UIAlertController(title: "Login UI ready", message: "The login screen is ready, but authentication must be connected to your backend before sign-in can work.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
