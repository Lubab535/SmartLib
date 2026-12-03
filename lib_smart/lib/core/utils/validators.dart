String? requiredTextValidator(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Bagian ini wajib diisi.';
  }
  return null;
}

String? emailValidator(String? value) {
  final requiredError = requiredTextValidator(value);
  if (requiredError != null) {
    return requiredError;
  }
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value!.trim())) {
    return 'Masukkan alamat email yang valid.';
  }
  return null;
}

String? passwordValidator(String? value) {
  if (value == null || value.length < 8) {
    return 'Kata sandi minimal 8 karakter.';
  }
  return null;
}
