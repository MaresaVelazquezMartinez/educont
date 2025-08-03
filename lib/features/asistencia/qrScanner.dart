import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class QRScannerScreen extends StatelessWidget {
  const QRScannerScreen({super.key});

  Future<void> _handleQRCode(String qrCode, BuildContext context) async {
    final supabase = Supabase.instance.client;

    try {
      // Obtener usuario autenticado
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) throw Exception("Usuario no autenticado");

      // Buscar id_alumno relacionado al id del usuario
      final alumnoData = await supabase
          .from('alumno')
          .select('id_alumno')
          .eq('id_auth', userId) // Asegúrate que tengas este campo en tu tabla
          .maybeSingle();

      if (alumnoData == null) throw Exception("Alumno no encontrado");

      final idAlumno = alumnoData['id_alumno'];

      // Obtener id_grupo desde el QR
      final idGrupo = int.tryParse(qrCode);
      if (idGrupo == null) throw Exception("Código QR no válido");

      // Verificar si ya está inscrito
      final yaExiste = await supabase
          .from('alumno_grupo')
          .select()
          .eq('id_alumno', idAlumno)
          .eq('id_grupo', idGrupo)
          .maybeSingle();

      if (yaExiste != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Ya estás inscrito en este grupo")),
        );
        Navigator.pop(context);
        return;
      }

      // Insertar en alumno_grupo
      await supabase.from('alumno_grupo').insert({
        'id_alumno': idAlumno,
        'id_grupo': idGrupo,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Te has inscrito correctamente al grupo")),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear QR')),
      body: MobileScanner(
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          if (barcodes.isNotEmpty) {
            final String? code = barcodes.first.rawValue;
            if (code != null) {
              _handleQRCode(code, context);
            }
          }
        },
      ),
    );
  }
}
