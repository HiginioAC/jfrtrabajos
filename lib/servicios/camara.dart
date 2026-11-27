import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Sensor de cámara con `image_picker` para la foto de perfil.
///
/// La foto se reduce (máx. 1080 px, calidad 80 %) y se copia a la carpeta
/// privada de la app; en SQLite solo se guarda su ruta.
abstract final class Camara {
  static final _selector = ImagePicker();

  /// Devuelve la ruta de la foto guardada o `null` si el usuario canceló.
  /// Lanza `PlatformException` con código `camera_access_denied` si el
  /// usuario negó el permiso de cámara.
  static Future<String?> obtenerFoto({required bool desdeGaleria}) async {
    final foto = await _selector.pickImage(
      source: desdeGaleria ? ImageSource.gallery : ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      maxWidth: 1080,
      imageQuality: 80,
    );
    if (foto == null) return null;

    final carpeta = Directory(
      p.join((await getApplicationDocumentsDirectory()).path, 'fotos'),
    );
    await carpeta.create(recursive: true);
    final destino = p.join(
      carpeta.path,
      'perfil_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await foto.saveTo(destino);
    return destino;
  }
}
