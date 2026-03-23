class SignUpViewModel {
  String fullName = '';
  String email = '';
  String password = '';
  String confirmPassword = '';
  bool isLoading = false;
  String? errorMessage;

  bool validateFullName() {
    if (fullName.isEmpty) {
      errorMessage = 'Full name is required';
      return false;
    }
    return true;
  }

  bool validateEmail() {
    if (email.isEmpty) {
      errorMessage = 'Email is required';
      return false;
    }
    if (!email.contains('@')) {
      errorMessage = 'Please enter a valid email';
      return false;
    }
    return true;
  }

  bool validatePassword() {
    if (password.isEmpty) {
      errorMessage = 'Password is required';
      return false;
    }
    if (password.length < 6) {
      errorMessage = 'Password must be at least 6 characters';
      return false;
    }
    return true;
  }

  bool validateConfirmPassword() {
    if (confirmPassword.isEmpty) {
      errorMessage = 'Please confirm your password';
      return false;
    }
    if (password != confirmPassword) {
      errorMessage = 'Passwords do not match';
      return false;
    }
    return true;
  }

  bool validate() {
    return validateFullName() &&
        validateEmail() &&
        validatePassword() &&
        validateConfirmPassword();
  }

  Future<bool> signUp() async {
    if (!validate()) {
      return false;
    }

    isLoading = true;
    errorMessage = null;

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));
      isLoading = false;
      return true;
    } catch (e) {
      isLoading = false;
      errorMessage = 'Sign up failed. Please try again.';
      return false;
    }
  }

  void clear() {
    fullName = '';
    email = '';
    password = '';
    confirmPassword = '';
    errorMessage = null;
    isLoading = false;
  }
}
