import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

class HashUtils {
  HashUtils._();

  static String sha256OfBytes(Uint8List bytes) {
    return sha256.convert(bytes).toString();
  }

  static String sha256OfString(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }
}
