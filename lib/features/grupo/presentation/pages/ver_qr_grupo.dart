import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
class VerQRGrupoScreen extends StatelessWidget {
  final int idGrupo;

  const VerQRGrupoScreen({super.key, required this.idGrupo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A2A),
      appBar: AppBar(
        title: const Text('Código QR del Grupo'),
        backgroundColor: Colors.lightBlue,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            QrImageView(
              data: idGrupo.toString(),
              version: QrVersions.auto,
              size: 200.0,
            ),
            const SizedBox(height: 20),
            Text(
              'ID del grupo: $idGrupo',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
