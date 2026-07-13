class Formatters {
  static String telefone(String? value) {
    final digits = _digits(value);
    if (digits.length == 11) {
      return '(${digits.substring(0, 2)}) ${digits.substring(2, 7)}-${digits.substring(7)}';
    }
    if (digits.length == 10) {
      return '(${digits.substring(0, 2)}) ${digits.substring(2, 6)}-${digits.substring(6)}';
    }
    return value ?? '';
  }

  static String cnpj(String? value) {
    final digits = _digits(value);
    if (digits.length == 14) {
      return '${digits.substring(0, 2)}.${digits.substring(2, 5)}.${digits.substring(5, 8)}/${digits.substring(8, 12)}-${digits.substring(12)}';
    }
    return value ?? '';
  }

  static String cpf(String? value) {
    final digits = _digits(value);
    if (digits.length == 11) {
      return '${digits.substring(0, 3)}.${digits.substring(3, 6)}.${digits.substring(6, 9)}-${digits.substring(9)}';
    }
    return value ?? '';
  }

  static String cep(String? value) {
    final digits = _digits(value);
    if (digits.length == 8) {
      return '${digits.substring(0, 5)}-${digits.substring(5)}';
    }
    return value ?? '';
  }

  static String _digits(String? value) {
    return (value ?? '').replaceAll(RegExp(r'\D'), '');
  }
}
