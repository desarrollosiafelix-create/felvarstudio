import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String supabaseUrl = 'https://fspnxqbxyqzihrtaytxz.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZzcG54cWJ4eXF6aWhydGF5dHh6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTU5OTQxMjYsImV4cCI6MjExMTU3MDEyNn0.6bIf_Fihp4CRzNJ4Kwjn_ritQZyScowNVkcbfG2gT_Q';
  static const String adminEmail = 'desarrollosia.felix@gmail.com';

  // Configuración del repositorio de GitHub para Releases automáticos
  static const String githubOwner = 'desarrollosiafelix-create';
  static const String githubRepo = 'felvarstudio';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;

  static bool get esAdmin =>
      client.auth.currentUser?.email?.toLowerCase() == adminEmail.toLowerCase();

  // Subir imagen (portada o captura) al bucket público "apps-media"
  static Future<String> subirImagen(Uint8List bytes, String nombreOriginal, {String prefijo = 'img'}) async {
    final ext = nombreOriginal.contains('.') ? nombreOriginal.split('.').last : 'jpg';
    final ruta = '${prefijo}_${DateTime.now().millisecondsSinceEpoch}.$ext';

    await client.storage.from('apps-media').uploadBinary(
          ruta,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );

    return client.storage.from('apps-media').getPublicUrl(ruta);
  }

  // Borrar imagen del bucket cuando se reemplaza o elimina una app
  static Future<void> borrarImagen(String? urlImagen) async {
    if (urlImagen == null || urlImagen.isEmpty) return;
    try {
      const marcador = '/apps-media/';
      final idx = urlImagen.indexOf(marcador);
      if (idx != -1) {
        final nombreArchivo = Uri.decodeComponent(urlImagen.substring(idx + marcador.length).split('?').first);
        if (nombreArchivo.isNotEmpty) {
          await client.storage.from('apps-media').remove([nombreArchivo]);
        }
      }
    } catch (_) {}
  }

  // Leer el Token de GitHub guardado en la tabla privada config_admin
  static Future<String?> obtenerTokenGithub() async {
    try {
      final res = await client
          .from('config_admin')
          .select('valor')
          .eq('clave', 'github_token')
          .maybeSingle();
      return res?['valor'] as String?;
    } catch (_) {
      return null;
    }
  }

  // Guardar o actualizar el Token de GitHub en config_admin
  static Future<void> guardarTokenGithub(String token) async {
    await client.from('config_admin').upsert({
      'clave': 'github_token',
      'valor': token.trim(),
      'actualizado_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  // Subir automáticamente un archivo (PDF, APK, EXE, ZIP) a GitHub Releases y devolver su URL directa
  static Future<String> subirArchivoAGithubRelease({
    required Uint8List bytes,
    required String nombreArchivo,
    required String nombreApp,
  }) async {
    final token = await obtenerTokenGithub();
    if (token == null || token.isEmpty) {
      throw Exception('Primero configura tu Token de GitHub en el panel Admin.');
    }

    final headersJson = {
      'Authorization': 'Bearer $token',
      'Accept': 'application/vnd.github+json',
      'X-GitHub-Api-Version': '2022-11-28',
      'Content-Type': 'application/json',
    };

    // 1. Buscar si ya existe un Release contenedor llamado "descargas-felvarstudio"
    const tagContenedor = 'descargas-felvarstudio';
    String? uploadUrl;

    final getReleaseResp = await http.get(
      Uri.parse('https://github.com'),
      headers: headersJson,
    );

    if (getReleaseResp.statusCode == 200) {
      final data = jsonDecode(getReleaseResp.body);
      uploadUrl = (data['upload_url'] as String).split('{').first;
    } else {
      // 2. Crear el Release contenedor si aún no existe
      final createReleaseResp = await http.post(
        Uri.parse('https://github.com'),
        headers: headersJson,
        body: jsonEncode({
          'tag_name': tagContenedor,
          'name': 'Archivos y Descargas - Felvar Studio',
          'body': 'Repositorio automático de ejecutables, APKs y manuales PDF de Felvar Studio.',
          'draft': false,
          'prerelease': false,
        }),
      );

      if (createReleaseResp.statusCode != 201) {
        throw Exception('No se pudo crear el Release en GitHub (${createReleaseResp.statusCode}): ${createReleaseResp.body}');
      }
      final data = jsonDecode(createReleaseResp.body);
      uploadUrl = (data['upload_url'] as String).split('{').first;
    }

    // 3. Limpiar nombre del archivo para evitar caracteres inválidos en URL
    final limpio = nombreArchivo.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final nombreFinalAsset = '${DateTime.now().millisecondsSinceEpoch}_$limpio';

    // 4. Subir el archivo binario al Release
    final uploadResp = await http.post(
      Uri.parse('$uploadUrl?name=${Uri.encodeComponent(nombreFinalAsset)}'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
        'Content-Type': 'application/octet-stream',
      },
      body: bytes,
    );

    if (uploadResp.statusCode != 201) {
      throw Exception('Error al subir archivo a GitHub (${uploadResp.statusCode}): ${uploadResp.body}');
    }

    final assetData = jsonDecode(uploadResp.body);
    return assetData['browser_download_url'] as String;
  }
}
