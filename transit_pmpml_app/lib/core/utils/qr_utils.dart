import 'dart:convert';
import 'package:crypto/crypto.dart';

class QRUtils {
  static String generateTicketQRPayload({
    required String ticketId,
    required String userId,
    required String routeId,
    required int passengerCount,
    required DateTime validFrom,
    required DateTime validUntil,
    required String secret,
  }) {
    final payload = {
      'tid': ticketId,
      'uid': userId,
      'rid': routeId,
      'pax': passengerCount,
      'vf': validFrom.millisecondsSinceEpoch ~/ 1000,
      'vu': validUntil.millisecondsSinceEpoch ~/ 1000,
    };
    
    final dataStr = '${payload['tid']}.${payload['uid']}.${payload['vf']}.${payload['vu']}';
    final sig = Hmac(sha256, utf8.encode(secret))
                    .convert(utf8.encode(dataStr))
                    .toString();

    payload['sig'] = sig;
    return base64Url.encode(utf8.encode(jsonEncode(payload)));
  }

  static bool validateTicketQR(String qrData, String storedHash) {
    try {
      final decoded = jsonDecode(utf8.decode(base64Url.decode(qrData)));
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      if (decoded['vu'] < now) return false; // expired
      return decoded['sig'] == storedHash;
    } catch (_) {
      return false;
    }
  }

  static String generatePassQRPayload({
    required String passId,
    required String userId,
    required String refreshSecret,
    required int timestamp, // minutes since epoch or division-by-60000
  }) {
    final data = '$passId.$userId.$timestamp';
    final sig = Hmac(sha256, utf8.encode(refreshSecret))
                    .convert(utf8.encode(data))
                    .toString();

    return base64Url.encode(utf8.encode(jsonEncode({
      'pid': passId,
      'uid': userId,
      'ts':  timestamp,
      'sig': sig,
    })));
  }
}
