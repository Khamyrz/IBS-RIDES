part of '../main.dart';

const riderVehiclePhotoMaxBytes = 3 * 1024 * 1024;

bool isSupportedRiderPhotoBytes(Uint8List bytes) {
  const pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  final isPng =
      bytes.length >= pngSignature.length &&
      Iterable<int>.generate(pngSignature.length)
          .every((index) => bytes[index] == pngSignature[index]);
  final isJpeg =
      bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF;
  final isWebp =
      bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50;
  return isPng || isJpeg || isWebp;
}

class _RiderRegistrationPage extends StatelessWidget {
  const _RiderRegistrationPage({required this.body, required this.onBack});

  final Widget body;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    key: const ValueKey('rider-registration-page'),
    appBar: AppBar(
      automaticallyImplyLeading: false,
      leading: IconButton(
        key: const ValueKey('rider-registration-back'),
        tooltip: 'Back to dashboard',
        onPressed: onBack,
        icon: const Icon(Icons.arrow_back),
      ),
      title: const Text('Apply to become a Rider'),
    ),
    body: body,
  );
}
