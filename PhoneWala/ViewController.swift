import UIKit

// MARK: - Theme

private enum Theme {
    static let navy = UIColor(red: 0.055, green: 0.12, blue: 0.22, alpha: 1)
    static let bgTop = UIColor(red: 0.03, green: 0.07, blue: 0.14, alpha: 1)
    static let bgBottom = UIColor(red: 0.04, green: 0.17, blue: 0.31, alpha: 1)
    static let accent = UIColor(red: 0.20, green: 0.68, blue: 0.91, alpha: 1)
    static let accentLight = UIColor(red: 0.40, green: 0.83, blue: 0.98, alpha: 1)
    static let error = UIColor(red: 1.0, green: 0.42, blue: 0.45, alpha: 1)
}

private extension UIView {
    func shake() {
        let anim = CAKeyframeAnimation(keyPath: "transform.translation.x")
        anim.timingFunction = CAMediaTimingFunction(name: .linear)
        anim.duration = 0.45
        anim.values = [-10.0, 10.0, -8.0, 8.0, -5.0, 5.0, -2.0, 2.0, 0.0]
        layer.add(anim, forKey: "shake")
    }
}

// MARK: - Reusable views

final class GradientView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }
    var gradientLayer: CAGradientLayer { layer as! CAGradientLayer }
}

/// Soft radial light used as a background glow.
final class GlowView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    init(color: UIColor, intensity: CGFloat) {
        super.init(frame: .zero)
        let g = layer as! CAGradientLayer
        g.type = .radial
        g.colors = [color.withAlphaComponent(intensity).cgColor, color.withAlphaComponent(0).cgColor]
        g.startPoint = CGPoint(x: 0.5, y: 0.5)
        g.endPoint = CGPoint(x: 1, y: 1)
        isUserInteractionEnabled = false
        translatesAutoresizingMaskIntoConstraints = false
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

/// Primary call-to-action button with gradient, press animation and loading state.
final class GradientButton: UIButton {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    private let spinner = UIActivityIndicatorView(style: .medium)
    private var storedTitle: String?

    var isLoading = false {
        didSet {
            guard isLoading != oldValue else { return }
            isUserInteractionEnabled = !isLoading
            setTitle(isLoading ? "" : storedTitle, for: .normal)
            if isLoading { spinner.startAnimating() } else { spinner.stopAnimating() }
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        let g = layer as! CAGradientLayer
        g.colors = [Theme.accentLight.cgColor, Theme.accent.cgColor]
        g.startPoint = CGPoint(x: 0, y: 0)
        g.endPoint = CGPoint(x: 1, y: 1)
        g.cornerRadius = 16
        g.cornerCurve = .continuous
        layer.shadowColor = Theme.accent.cgColor
        layer.shadowOpacity = 0.35
        layer.shadowRadius = 16
        layer.shadowOffset = CGSize(width: 0, height: 8)

        titleLabel?.font = .systemFont(ofSize: 17, weight: .bold)
        setTitleColor(Theme.navy, for: .normal)

        spinner.color = Theme.navy
        spinner.hidesWhenStopped = true
        spinner.translatesAutoresizingMaskIntoConstraints = false
        addSubview(spinner)
        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(title: String) {
        storedTitle = title
        setTitle(title, for: .normal)
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.15) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
                self.alpha = self.isHighlighted ? 0.92 : 1
            }
        }
    }
}

/// Text field with leading icon, focus highlight, error state and optional trailing button.
final class InputField: UIView {
    let textField = UITextField()
    let trailingButton = UIButton(type: .system)
    private let iconView = UIImageView()

    private var hasInputFocus = false
    var hasError = false { didSet { refreshAppearance() } }

    init(icon: String, placeholder: String) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        layer.cornerRadius = 16
        layer.cornerCurve = .continuous
        layer.borderWidth = 1.2

        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 16, weight: .medium)
        iconView.image = UIImage(systemName: icon, withConfiguration: symbolConfig)
        iconView.contentMode = .center
        iconView.widthAnchor.constraint(equalToConstant: 22).isActive = true

        textField.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: UIColor.white.withAlphaComponent(0.35)]
        )
        textField.textColor = .white
        textField.tintColor = Theme.accent
        textField.font = .systemFont(ofSize: 16, weight: .medium)
        textField.autocorrectionType = .no
        textField.keyboardAppearance = .dark

        trailingButton.isHidden = true
        trailingButton.tintColor = UIColor.white.withAlphaComponent(0.5)
        trailingButton.widthAnchor.constraint(equalToConstant: 36).isActive = true
        trailingButton.heightAnchor.constraint(equalToConstant: 44).isActive = true

        let stack = UIStackView(arrangedSubviews: [iconView, textField, trailingButton])
        stack.axis = .horizontal
        stack.spacing = 10
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            heightAnchor.constraint(equalToConstant: 56)
        ])
        refreshAppearance()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func setFocused(_ focused: Bool) {
        hasInputFocus = focused
        refreshAppearance()
    }

    private func refreshAppearance() {
        let borderColor: UIColor
        let fill: UIColor
        let iconColor: UIColor
        if hasError {
            borderColor = Theme.error
            fill = Theme.error.withAlphaComponent(0.08)
            iconColor = Theme.error
        } else if hasInputFocus {
            borderColor = Theme.accent
            fill = UIColor.white.withAlphaComponent(0.11)
            iconColor = Theme.accentLight
        } else {
            borderColor = UIColor.white.withAlphaComponent(0.10)
            fill = UIColor.white.withAlphaComponent(0.06)
            iconColor = UIColor.white.withAlphaComponent(0.5)
        }
        UIView.animate(withDuration: 0.2) {
            self.backgroundColor = fill
            self.iconView.tintColor = iconColor
        }
        layer.borderColor = borderColor.cgColor
    }
}

// MARK: - Login screen

final class ViewController: UIViewController, UITextFieldDelegate {

    private let scroll = UIScrollView()
    private let emailField = InputField(icon: "person", placeholder: "Email or phone number")
    private let passwordField = InputField(icon: "lock", placeholder: "Password")
    private let loginButton = GradientButton()
    private let errorLabel = UILabel()

    private var header = UIView()
    private var card = UIView()
    private var footer = UIView()
    private var activeInput: InputField?
    private var didAnimateIn = false

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    // MARK: Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .dark
        buildBackground()
        buildContent()

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardChanged(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !didAnimateIn else { return }
        didAnimateIn = true
        for (index, item) in [header, card, footer].enumerated() {
            UIView.animate(
                withDuration: 0.7,
                delay: 0.08 + Double(index) * 0.12,
                usingSpringWithDamping: 0.85,
                initialSpringVelocity: 0.4,
                options: [],
                animations: {
                    item.alpha = 1
                    item.transform = .identity
                }
            )
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: Background

    private func buildBackground() {
        let bg = GradientView()
        bg.gradientLayer.colors = [Theme.bgTop.cgColor, Theme.navy.cgColor, Theme.bgBottom.cgColor]
        bg.gradientLayer.startPoint = CGPoint(x: 0.2, y: 0)
        bg.gradientLayer.endPoint = CGPoint(x: 0.8, y: 1)
        bg.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bg)

        let glowTop = GlowView(color: Theme.accent, intensity: 0.40)
        let glowBottom = GlowView(color: UIColor(red: 0.35, green: 0.40, blue: 0.95, alpha: 1), intensity: 0.28)
        view.addSubview(glowTop)
        view.addSubview(glowBottom)

        NSLayoutConstraint.activate([
            bg.topAnchor.constraint(equalTo: view.topAnchor),
            bg.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            bg.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bg.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            glowTop.widthAnchor.constraint(equalToConstant: 420),
            glowTop.heightAnchor.constraint(equalToConstant: 420),
            glowTop.centerXAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            glowTop.centerYAnchor.constraint(equalTo: view.topAnchor, constant: 60),

            glowBottom.widthAnchor.constraint(equalToConstant: 380),
            glowBottom.heightAnchor.constraint(equalToConstant: 380),
            glowBottom.centerXAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            glowBottom.centerYAnchor.constraint(equalTo: view.bottomAnchor, constant: -40)
        ])
    }

    // MARK: Content

    private func buildContent() {
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.keyboardDismissMode = .interactive
        scroll.alwaysBounceVertical = false
        scroll.showsVerticalScrollIndicator = false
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

        let preferredHeight = content.heightAnchor.constraint(equalTo: scroll.frameLayoutGuide.heightAnchor)
        preferredHeight.priority = .defaultLow
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            content.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            content.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
            content.heightAnchor.constraint(greaterThanOrEqualTo: scroll.frameLayoutGuide.heightAnchor),
            preferredHeight
        ])

        header = makeHeader()
        card = makeCard()
        footer = makeFooter()

        let main = UIStackView(arrangedSubviews: [header, card, footer])
        main.axis = .vertical
        main.spacing = 28
        main.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(main)

        let centerY = main.centerYAnchor.constraint(equalTo: content.centerYAnchor)
        centerY.priority = .defaultHigh
        NSLayoutConstraint.activate([
            main.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 24),
            main.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -24),
            main.topAnchor.constraint(greaterThanOrEqualTo: content.topAnchor, constant: 32),
            main.bottomAnchor.constraint(lessThanOrEqualTo: content.bottomAnchor, constant: -32),
            centerY
        ])

        for item in [header, card, footer] {
            item.alpha = 0
            item.transform = CGAffineTransform(translationX: 0, y: 28)
        }
    }

    private func makeHeader() -> UIView {
        let logo = GradientView()
        logo.gradientLayer.colors = [Theme.accentLight.cgColor, Theme.accent.cgColor]
        logo.gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        logo.gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        logo.layer.cornerRadius = 24
        logo.layer.cornerCurve = .continuous
        logo.layer.shadowColor = Theme.accent.cgColor
        logo.layer.shadowOpacity = 0.45
        logo.layer.shadowRadius = 22
        logo.layer.shadowOffset = CGSize(width: 0, height: 10)
        logo.translatesAutoresizingMaskIntoConstraints = false

        let iconConfig = UIImage.SymbolConfiguration(pointSize: 34, weight: .bold)
        let icon = UIImageView(image: UIImage(systemName: "bag.fill", withConfiguration: iconConfig))
        icon.tintColor = Theme.navy
        icon.contentMode = .center
        icon.translatesAutoresizingMaskIntoConstraints = false
        logo.addSubview(icon)
        NSLayoutConstraint.activate([
            logo.widthAnchor.constraint(equalToConstant: 80),
            logo.heightAnchor.constraint(equalToConstant: 80),
            icon.centerXAnchor.constraint(equalTo: logo.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: logo.centerYAnchor)
        ])

        let brand = UILabel()
        brand.text = "PhoneWala"
        brand.font = .systemFont(ofSize: 32, weight: .heavy)
        brand.textColor = .white

        let subtitle = UILabel()
        subtitle.text = "Welcome back! Sign in to continue."
        subtitle.font = .systemFont(ofSize: 15, weight: .regular)
        subtitle.textColor = UIColor.white.withAlphaComponent(0.6)
        subtitle.textAlignment = .center
        subtitle.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [logo, brand, subtitle])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 10
        stack.setCustomSpacing(18, after: logo)
        return stack
    }

    private func makeCard() -> UIView {
        let card = UIView()
        card.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        card.layer.cornerRadius = 28
        card.layer.cornerCurve = .continuous
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor

        // Fields
        emailField.textField.keyboardType = .emailAddress
        emailField.textField.autocapitalizationType = .none
        emailField.textField.textContentType = .username
        emailField.textField.returnKeyType = .next

        passwordField.textField.isSecureTextEntry = true
        passwordField.textField.textContentType = .password
        passwordField.textField.returnKeyType = .go
        passwordField.textField.autocapitalizationType = .none

        let eyeConfig = UIImage.SymbolConfiguration(pointSize: 16, weight: .medium)
        passwordField.trailingButton.setImage(UIImage(systemName: "eye", withConfiguration: eyeConfig), for: .normal)
        passwordField.trailingButton.isHidden = false
        passwordField.trailingButton.accessibilityLabel = "Show password"
        passwordField.trailingButton.addTarget(self, action: #selector(togglePassword), for: .touchUpInside)

        for field in [emailField, passwordField] {
            field.textField.delegate = self
            field.textField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
        }

        let emailGroup = makeGroup(caption: "Email or phone", field: emailField)
        let passwordGroup = makeGroup(caption: "Password", field: passwordField)

        // Forgot password
        let forgot = UIButton(type: .system)
        forgot.setTitle("Forgot password?", for: .normal)
        forgot.setTitleColor(Theme.accentLight, for: .normal)
        forgot.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        forgot.contentHorizontalAlignment = .trailing
        forgot.addTarget(self, action: #selector(forgotPassword), for: .touchUpInside)

        // Error message
        errorLabel.font = .systemFont(ofSize: 13, weight: .medium)
        errorLabel.textColor = Theme.error
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true

        // Primary button
        loginButton.configure(title: "Sign In")
        loginButton.translatesAutoresizingMaskIntoConstraints = false
        loginButton.heightAnchor.constraint(equalToConstant: 56).isActive = true
        loginButton.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)

        // Divider
        let divider = makeDivider(text: "or continue with")

        // Alternative sign-in
        let apple = makeSecondaryButton(title: "Apple", symbol: "apple.logo", filled: true)
        let otp = makeSecondaryButton(title: "OTP", symbol: "message.fill", filled: false)
        apple.addTarget(self, action: #selector(comingSoon), for: .touchUpInside)
        otp.addTarget(self, action: #selector(comingSoon), for: .touchUpInside)
        let social = UIStackView(arrangedSubviews: [apple, otp])
        social.axis = .horizontal
        social.distribution = .fillEqually
        social.spacing = 12

        let stack = UIStackView(arrangedSubviews: [
            emailGroup, passwordGroup, forgot, errorLabel, loginButton, divider, social
        ])
        stack.axis = .vertical
        stack.spacing = 16
        stack.setCustomSpacing(8, after: passwordGroup)
        stack.setCustomSpacing(22, after: errorLabel)
        stack.setCustomSpacing(22, after: loginButton)
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20)
        ])
        return card
    }

    private func makeFooter() -> UIView {
        let label = UILabel()
        label.text = "New to PhoneWala?"
        label.font = .systemFont(ofSize: 15)
        label.textColor = UIColor.white.withAlphaComponent(0.6)

        let signUp = UIButton(type: .system)
        signUp.setTitle("Create account", for: .normal)
        signUp.setTitleColor(Theme.accentLight, for: .normal)
        signUp.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
        signUp.addTarget(self, action: #selector(comingSoon), for: .touchUpInside)

        let row = UIStackView(arrangedSubviews: [label, signUp])
        row.axis = .horizontal
        row.spacing = 6
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false

        let container = UIView()
        container.addSubview(row)
        NSLayoutConstraint.activate([
            row.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            row.topAnchor.constraint(equalTo: container.topAnchor),
            row.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        return container
    }

    // MARK: Builders

    private func makeGroup(caption: String, field: InputField) -> UIView {
        let label = UILabel()
        label.text = caption
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = UIColor.white.withAlphaComponent(0.7)

        let stack = UIStackView(arrangedSubviews: [label, field])
        stack.axis = .vertical
        stack.spacing = 8
        return stack
    }

    private func makeDivider(text: String) -> UIView {
        let left = UIView()
        let right = UIView()
        for line in [left, right] {
            line.backgroundColor = UIColor.white.withAlphaComponent(0.12)
            line.translatesAutoresizingMaskIntoConstraints = false
            line.heightAnchor.constraint(equalToConstant: 1).isActive = true
        }
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor.white.withAlphaComponent(0.45)

        let row = UIStackView(arrangedSubviews: [left, label, right])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 12
        left.widthAnchor.constraint(equalTo: right.widthAnchor).isActive = true
        return row
    }

    private func makeSecondaryButton(title: String, symbol: String, filled: Bool) -> UIButton {
        var config = UIButton.Configuration.plain()
        config.title = title
        config.image = UIImage(systemName: symbol)
        config.imagePadding = 8
        config.baseForegroundColor = filled ? Theme.navy : .white
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
            return outgoing
        }
        let button = UIButton(configuration: config)
        button.backgroundColor = filled ? .white : UIColor.white.withAlphaComponent(0.06)
        button.layer.cornerRadius = 14
        button.layer.cornerCurve = .continuous
        button.layer.borderWidth = filled ? 0 : 1
        button.layer.borderColor = UIColor.white.withAlphaComponent(0.14).cgColor
        button.translatesAutoresizingMaskIntoConstraints = false
        button.heightAnchor.constraint(equalToConstant: 50).isActive = true
        return button
    }

    // MARK: Actions

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func togglePassword() {
        let field = passwordField.textField
        let existing = field.text
        field.isSecureTextEntry.toggle()
        // Re-assigning avoids the text being cleared when toggling secure entry.
        field.text = nil
        field.text = existing

        let name = field.isSecureTextEntry ? "eye" : "eye.slash"
        let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .medium)
        passwordField.trailingButton.setImage(UIImage(systemName: name, withConfiguration: config), for: .normal)
        passwordField.trailingButton.accessibilityLabel = field.isSecureTextEntry ? "Show password" : "Hide password"
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    @objc private func textChanged() {
        emailField.hasError = false
        passwordField.hasError = false
        if !errorLabel.isHidden { setError(nil) }
    }

    @objc private func forgotPassword() {
        showAlert(title: "Forgot password?",
                  message: "Password reset needs to be connected to your account service.")
    }

    @objc private func comingSoon() {
        showAlert(title: "Coming soon", message: "This option isn't available yet.")
    }

    @objc private func loginTapped() {
        view.endEditing(true)
        let identifier = (emailField.textField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let password = passwordField.textField.text ?? ""

        if !isValidIdentifier(identifier) {
            fail(field: emailField, message: "Enter a valid email address or phone number.")
            return
        }
        if password.count < 6 {
            fail(field: passwordField, message: "Password must be at least 6 characters.")
            return
        }

        setError(nil)
        loginButton.isLoading = true
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        // TODO: Replace this simulated delay with your real authentication request.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            guard let self = self else { return }
            self.loginButton.isLoading = false
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            self.showAlert(title: "Login UI ready",
                           message: "The login screen is ready, but authentication must be connected to your backend before sign-in can work.")
        }
    }

    // MARK: Validation & feedback

    private func isValidIdentifier(_ value: String) -> Bool {
        guard !value.isEmpty else { return false }
        if value.contains("@") {
            let pattern = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
            return NSPredicate(format: "SELF MATCHES %@", pattern).evaluate(with: value)
        }
        let allowed = CharacterSet(charactersIn: "+0123456789 -")
        guard value.unicodeScalars.allSatisfy({ allowed.contains($0) }) else { return false }
        let digits = value.filter { $0.isNumber }
        return digits.count >= 10 && digits.count <= 13
    }

    private func fail(field: InputField, message: String) {
        field.hasError = true
        field.shake()
        setError(message)
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }

    private func setError(_ message: String?) {
        UIView.animate(withDuration: 0.25) {
            self.errorLabel.text = message
            self.errorLabel.isHidden = (message == nil)
            self.errorLabel.alpha = (message == nil) ? 0 : 1
            self.card.layoutIfNeeded()
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    // MARK: Keyboard

    @objc private func keyboardChanged(_ note: Notification) {
        guard let value = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else { return }
        let frame = view.convert(value.cgRectValue, from: nil)
        let overlap = max(0, view.bounds.maxY - frame.minY)
        scroll.contentInset.bottom = overlap
        scroll.verticalScrollIndicatorInsets.bottom = overlap

        if overlap > 0, let input = activeInput {
            let rect = input.convert(input.bounds, to: scroll).insetBy(dx: 0, dy: -90)
            scroll.scrollRectToVisible(rect, animated: true)
        }
    }

    // MARK: UITextFieldDelegate

    func textFieldDidBeginEditing(_ textField: UITextField) {
        let input = (textField === emailField.textField) ? emailField : passwordField
        activeInput = input
        input.setFocused(true)
    }

    func textFieldDidEndEditing(_ textField: UITextField) {
        let input = (textField === emailField.textField) ? emailField : passwordField
        input.setFocused(false)
        if activeInput === input { activeInput = nil }
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === emailField.textField {
            passwordField.textField.becomeFirstResponder()
        } else {
            loginTapped()
        }
        return true
    }
}
