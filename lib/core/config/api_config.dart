/// Configuración del backend HTTP (reemplaza a Supabase).
///
/// La URL base se puede sobreescribir en build/run con:
///   flutter run -d chrome --dart-define=API_BASE_URL=https://mi-api.com/api
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api-biblioteca.yavirac.edu.ec/api',
  );

  /// Dominio/base de archivos en MinIO (portadas y PDFs). Se sobreescribe con:
  ///   flutter run -d chrome --dart-define=MINIO_URL=https://minio.midominio.com/biblioteca
  static const String minioUrl = String.fromEnvironment(
    'MINIO_URL',
    defaultValue: 'https://api-minio.yavirac.edu.ec/biblioteca',
  );

  /// Concatena [minioUrl] con una ruta relativa de archivo (ej. `covers/x.png`
  /// o `books/x.pdf`). Si el valor ya es una URL absoluta (tiene esquema) se
  /// devuelve tal cual, para no romper portadas externas o antigua colección.
  static String minioFileUrl(String value) {
    final url = value.trim();
    if (url.isEmpty) return url;
    final parsed = Uri.tryParse(url);
    if (parsed != null && parsed.hasScheme) return url;
    // Quita prefijos aplanados ('/api/storage/', 'api/storage/', '/', 'uploads/...')
    final clean = url
        .replaceFirst(RegExp(r'^/?api/storage/'), '')
        .replaceFirst(RegExp(r'^uploads/'), '');
    return '$minioUrl/${clean.split('/').where((s) => s.isNotEmpty).join('/')}';
  }

  /// Convierte cualquier ruta de archivo (local de `/uploads` o el almacenamiento
  /// `api/storage/...`) en una URL absoluta usando el mismo servidor configurado
  /// para la API.
  ///
  /// También corrige registros antiguos guardados como `uploads/...` o con
  /// otro host (por ejemplo, `http://localhost:4000/uploads/...`).
  static String resolvePublicUrl(String value) {
    final url = value.trim();
    if (url.isEmpty) return url;

    final parsed = Uri.tryParse(url);
    String? path;

    // Formas relativas del almacenamiento (books/covers).
    if (url.startsWith('/api/storage/')) {
      path = url;
    } else if (url.startsWith('api/storage/')) {
      path = '/$url';
    }
    // Formas legacy de /uploads.
    else if (url.startsWith('/uploads/')) {
      path = url;
    } else if (url.startsWith('uploads/')) {
      path = '/$url';
    }
    // URLs absolutas con esquema cuyo camino apunta a storage o uploads.
    else if (parsed != null &&
        parsed.hasScheme &&
        (parsed.path.startsWith('/api/storage/') ||
            parsed.path.startsWith('/uploads/'))) {
      path = parsed.path;
    }

    if (path == null) return url;

    final apiUri = Uri.parse(baseUrl);
    var basePath = apiUri.path.replaceFirst(RegExp(r'/api/?$'), '');
    if (basePath.endsWith('/')) {
      basePath = basePath.substring(0, basePath.length - 1);
    }

    final publicUri = apiUri.replace(
      path: '$basePath$path',
      query: null,
      fragment: null,
    );
    return publicUri.toString();
  }

  /// Devuelve la forma relativa canónica de una ruta de almacenamiento:
  /// `api/storage/<folder>/<archivo>` (sin "/" inicial).
  ///
  /// Acepta URL absoluta, `/api/storage/...` o `api/storage/...`. Si el valor no
  /// pertenece al almacenamiento local se devuelve tal cual (p. ej. URLs externas).
  static String storagePath(String value) {
    final url = value.trim();
    if (url.isEmpty) return url;

    final parsed = Uri.tryParse(url);
    if (parsed != null &&
        parsed.hasScheme &&
        parsed.path.startsWith('/api/storage/')) {
      return parsed.path.substring(1);
    }
    if (url.startsWith('/api/storage/')) return url.substring(1);
    if (url.startsWith('api/storage/')) return url;
    return url;
  }
}
