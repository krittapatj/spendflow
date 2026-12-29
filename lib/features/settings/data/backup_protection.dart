import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:spendflow/core/errors/app_exception.dart';

/// V1: signature + version, salt, nonce, ciphertext, authentication tag.
/// All fields preceding the ciphertext are authenticated as associated data.
abstract final class BackupProtection {
  static const _signature = 'SpendFlow';
  static const _version = 1;
  static const _saltLength = 16;
  static const _nonceLength = 12;
  static const _tagLength = 16;
  static const _unreadable = AppException(
    'รหัสผ่านไม่ถูกต้องหรือไฟล์สำรองเสียหาย',
  );

  static Future<bool> isEncrypted(File file) async {
    final input = await file.open();
    try {
      final prefix = await input.read(_signature.length + 1);
      if (!latin1.decode(prefix).startsWith(_signature)) return false;
      if (prefix.length <= _signature.length || prefix.last != _version) {
        throw const AppException('ไม่รองรับไฟล์สำรองรุ่นนี้');
      }
      return true;
    } finally {
      await input.close();
    }
  }

  static Future<void> encrypt(File source, File destination, String password) =>
      Isolate.run(() => _process(source, destination, password, encrypt: true));

  static Future<void> decrypt(File source, File destination, String password) =>
      Isolate.run(
        () => _process(source, destination, password, encrypt: false),
      );

  static Future<void> _process(
    File source,
    File destination,
    String password, {
    required bool encrypt,
  }) async {
    final cipher = AesGcm.with256bits();
    final prefix = [...ascii.encode(_signature), _version];
    final headerLength = prefix.length + _saltLength + _nonceLength;
    final length = await source.length();
    final Uint8List header;
    Mac? tag;
    if (encrypt) {
      if (password.trim().isEmpty) {
        throw const AppException('กรุณาตั้งรหัสผ่าน');
      }
      final random = Random.secure();
      header = Uint8List.fromList([
        ...prefix,
        for (var i = 0; i < _saltLength; i++) random.nextInt(256),
        ...cipher.newNonce(),
      ]);
    } else {
      if (length <= headerLength + _tagLength || !await isEncrypted(source)) {
        throw _unreadable;
      }
      final input = await source.open();
      try {
        header = await input.read(headerLength);
        await input.setPosition(length - _tagLength);
        tag = Mac(await input.read(_tagLength));
      } finally {
        await input.close();
      }
    }
    final salt = header.sublist(prefix.length, prefix.length + _saltLength);
    final nonce = header.sublist(prefix.length + _saltLength);
    // Parameters belong to the file version and never come from untrusted input.
    final key = await Argon2id(
      parallelism: 1,
      memory: 19 * 1024,
      iterations: 2,
      hashLength: 32,
    ).deriveKeyFromPassword(password: password, nonce: salt);
    try {
      await destination.create(exclusive: true);
      try {
        final output = await destination.open(mode: FileMode.write);
        try {
          final Stream<List<int>> stream;
          if (encrypt) {
            await output.writeFrom(header);
            stream = cipher.encryptStream(
              source.openRead(),
              secretKey: key,
              nonce: nonce,
              aad: header,
              onMac: (value) => tag = value,
            );
          } else {
            // The private file must never reach SQLite before authentication.
            stream = cipher.decryptStream(
              source.openRead(headerLength, length - _tagLength),
              secretKey: key,
              nonce: nonce,
              aad: header,
              mac: tag!,
            );
          }
          await for (final chunk in stream) {
            await output.writeFrom(chunk);
          }
          if (encrypt) await output.writeFrom(tag!.bytes);
        } finally {
          await output.close();
        }
      } catch (error) {
        if (await destination.exists()) await destination.delete();
        if (error is SecretBoxAuthenticationError) throw _unreadable;
        rethrow;
      }
    } finally {
      key.destroy();
    }
  }
}
