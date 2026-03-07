import 'dart:developer' as developer;
import 'dart:io';

class IpDetector {
  /// Get the local network interface IP address
  /// Returns the first non-loopback IPv4 address found
  static Future<String?> getLocalIp() async {
    try {
      final interfaces = await NetworkInterface.list(
        includeLoopback: false,
        type: InternetAddressType.IPv4,
      );

      if (interfaces.isNotEmpty) {
        // Get the first interface's first address
        final addresses = interfaces.first.addresses;
        if (addresses.isNotEmpty) {
          return addresses.first.address;
        }
      }
    } catch (e) {
      developer.log("🔹 Error detecting local IP: $e");
    }
    return null;
  }

  /// Get all available local IP addresses
  static Future<List<String>> getAllLocalIps() async {
    try {
      final interfaces = await NetworkInterface.list(includeLoopback: false);
      final ips = <String>[];

      for (final interface in interfaces) {
        for (final addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4) {
            ips.add(addr.address);
          }
        }
      }

      return ips;
    } catch (e) {
      developer.log("🔹 Error getting all local IPs: $e");
      return [];
    }
  }
}
