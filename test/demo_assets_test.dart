import 'package:entrega_1/ui/espacios/viewmodels/espacios_view_model.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('todas las imagenes de espacios estan incluidas en el bundle', () async {
    final espacios = EspaciosViewModel().espacios;
    final imagenes = espacios.expand(
      (espacio) => espacio.imagenesAssets.isEmpty
          ? [espacio.imagenAsset]
          : espacio.imagenesAssets,
    );

    for (final imagen in imagenes) {
      final datos = await rootBundle.load(imagen);
      expect(datos.lengthInBytes, greaterThan(0), reason: imagen);
    }
  });
}
