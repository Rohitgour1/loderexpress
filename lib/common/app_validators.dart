class AppValidation {
  static bool emailValidate(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return false;
    RegExp regex = RegExp(
        r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$");
    return regex.hasMatch(trimmed);
  }

  static bool mobileNumberValidate(String mobileNumber) {
    final clean = mobileNumber.replaceAll(RegExp(r'[^0-9]'), '');
    return clean.length >= 10 && clean.length <= 15;
  }

  static bool nameValidate(String name) {
    final trimmed = name.trim();
    if (trimmed.length < 2) return false;
    return RegExp(r"^[a-zA-Z\s.'-]+$").hasMatch(trimmed);
  }

  static bool passwordValidate(String password) {
    return password.length >= 8;
  }
}
