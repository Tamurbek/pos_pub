import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import '../models/pos_models.dart';
import '../core/exceptions.dart';

abstract class IPrinterService {
  Future<List<int>> generateReceipt(Order order, {String? storeName, String? logoAsset});
  Future<void> printToBluetooth(List<int> bytes, String address);
}

class PrinterService implements IPrinterService {
  @override
  Future<List<int>> generateReceipt(Order order, {String? storeName, String? logoAsset}) async {
    try {
      final profile = await CapabilityProfile.load();
      final generator = Generator(PaperSize.mm80, profile);
      List<int> bytes = [];

      bytes += generator.text(storeName ?? 'POS SYSTEM', styles: const PosStyles(align: PosAlign.center, bold: true, height: PosTextSize.size2));
      bytes += generator.text('Date: ${order.createdAt}', styles: const PosStyles(align: PosAlign.center));
      bytes += generator.hr(ch: '-');

      for (var item in order.items) {
        bytes += generator.row([
          PosColumn(text: item.product.name, width: 8),
          PosColumn(text: '${item.quantity}x', width: 2),
          PosColumn(text: item.total.toStringAsFixed(2), width: 2, styles: const PosStyles(align: PosAlign.right)),
        ]);
      }

      bytes += generator.hr();
      bytes += generator.row([
        PosColumn(text: 'TOTAL', width: 8, styles: const PosStyles(bold: true)),
        PosColumn(text: order.totalAmount.toStringAsFixed(2), width: 4, styles: const PosStyles(align: PosAlign.right, bold: true)),
      ]);

      bytes += generator.feed(2);
      try {
        bytes += generator.qrcode(order.id);
      } catch (_) {
        bytes += generator.text('ID: ${order.id}');
      }
      bytes += generator.feed(2);
      bytes += generator.cut();

      return bytes;
    } catch (e) {
      throw PrinterException('Failed to generate receipt: $e');
    }
  }

  @override
  Future<void> printToBluetooth(List<int> bytes, String address) async {
    // This part requires esc_pos_bluetooth and bluetooth permissions.
    // For a library, it's typically provided as a plugin interaction.
  }
}
