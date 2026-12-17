import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScannerScreen extends StatefulWidget {
  final String expectedBusNo;

  const QrScannerScreen({super.key, required this.expectedBusNo});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _isScanned = false;

  // SECRET KEY (Same jo generator mein hai)
  static const String _secretKey = 'CUI2026';

  void _handleQrCode(String scannedCode) {
    if (_isScanned) return;

    // Expected QR Data (Bus No + Secret Key)
    final String expectedQrData = '${widget.expectedBusNo}-$_secretKey';

    // Check karein ke scanned QR sahi hai ya nahi
    if (scannedCode != expectedQrData) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid QR Code! This is not a valid bus QR.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isScanned = true);

    final now = DateTime.now();
    final formattedTime = "${now.hour}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}";

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Bus ${widget.expectedBusNo} verified & scanned at $formattedTime'),
        backgroundColor: Colors.green,
      ),
    );

    // Time wapas bhejein
    Navigator.pop(context, formattedTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: (BarcodeCapture capture) {
              final List<Barcode> barcodes = capture.barcodes;
              if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                _handleQrCode(barcodes.first.rawValue!);
              }
            },
          ),

          // Scanner Frame
          Center(
            child: Container(
              width: 250, height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blueAccent, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          // Top Text
          Positioned(
            top: 60, left: 0, right: 0,
            child: Center(
              child: Column(
                children: [
                  Text(
                    'Scan QR for Bus',
                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    widget.expectedBusNo,
                    style: GoogleFonts.poppins(color: Colors.greenAccent, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),

          // Security Info
          Positioned(
            bottom: 60, left: 20, right: 20,
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.security, color: Colors.greenAccent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Only secure QR codes with secret key will be accepted.',
                      style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Back Button
          Positioned(
            top: 50, left: 20,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}