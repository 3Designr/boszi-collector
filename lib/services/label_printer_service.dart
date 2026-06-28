import 'dart:typed_data';
import 'package:flutter/services.dart';

class BrotherPrinterService {
  BrotherPrinterService._();

  static final instance = BrotherPrinterService._();

  static const _channel = MethodChannel('brother_printer_service');

  Future<void> setPrinterIp(String ip) async {
    await _channel.invokeMethod('setPrinterIp', {'ip': ip});
  }

  Future<void> printPng(Uint8List pngBytes) async {
    await _channel.invokeMethod('printPng', {'bytes': pngBytes});
  }

  Future<void> close() async {
    await _channel.invokeMethod('close');
  }
}
