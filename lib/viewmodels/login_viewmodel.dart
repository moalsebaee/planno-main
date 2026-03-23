class LoginViewModel {
  String email = '';
  String password = '';
  bool isLoading = false;
  String? errorMessage;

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

  bool validate() {
    return validateEmail() && validatePassword();
  }

  Future<bool> login() async {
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
      errorMessage = 'Login failed. Please try again.';
      return false;
    }
  }

  void clear() {
    email = '';
    password = '';
    errorMessage = null;
    isLoading = false;
  }
}
