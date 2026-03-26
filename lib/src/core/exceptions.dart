class PosException implements Exception {
  final String message;
  final String? code;

  PosException(this.message, {this.code});

  @override
  String toString() => 'PosException: [$code] $message';
}

class StorageException extends PosException {
  StorageException(super.message, {super.code});
}

class PrinterException extends PosException {
  PrinterException(super.message, {super.code});
}

class PaymentException extends PosException {
  PaymentException(super.message, {super.code});
}
