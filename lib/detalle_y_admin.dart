import 'dart:js_interop';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'supabase_service.dart';

@JS('window.open')
external void _abrirEnlaceExterno(JSString url, JSString target);

String? _normalizarUrl(String? entrada) {
  if (entrada == null) return null;
  final limpio = entrada.trim();
  if (limpio.isEmpty) return null;
  if (limpio.startsWith('http://') || limpio.startsWith('https://')) {
    return limpio;
  }
  return 'https://$limpio';
}

class DetalleAppPage extends StatelessWidget {
  final Map<String, dynamic> app;
  const DetalleAppPage({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final String titulo = app['titulo'] ?? 'Aplicación';
    final String subtitulo = app['subtitulo'] ?? '';
    final String categoria = app['categoria'] ?? 'General';
    final String descLarga = app['descripcion_larga'] ?? '';
    final String manualUso = app['manual_uso'] ?? '';
    final String? imgPortada = app['imagen_portada'];
    final String? enlaceUrl = _normalizarUrl(app['enlace_url']);
    final String textoBoton = (app['texto_boton'] ?? '').toString().trim().isEmpty
        ? 'Abrir Aplicación'
        : app['texto_boton'];

    final List<String> galeria = (app['galeria_imagenes'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();

        void abrirVisorZoom(String url) {
      showDialog(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.black87,
          insetPadding: const EdgeInsets.all(12),
          child: Stack(
            alignment: Alignment.center,
            children: [
              InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.5,
                child: Image.network(url, fit: BoxFit.contain),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0.5,
        shadowColor: Colors.black12,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          titulo,
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          if (SupabaseService.esAdmin)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton.icon(
                onPressed: () async {
                  final todas = await SupabaseService.client
                      .from('aplicaciones')
                      .select()
                      .order('orden', ascending: true);
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    mostrarPanelAdminApps(
                      context,
                      List<Map<String, dynamic>>.from(todas),
                      appPreseleccionada: app,
                    );
                  }
                },
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Editar App'),
                style: TextButton.styleFrom(foregroundColor: const Color(0xFF0284C7)),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final esAncho = constraints.maxWidth > 620;
                        final widgetImagen = ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: esAncho ? 240 : double.infinity,
                            height: 200,
                            color: const Color(0xFFF1F5F9),
                            child: (imgPortada != null && imgPortada.isNotEmpty)
                                ? InkWell(
                                    onTap: () => abrirVisorZoom(imgPortada),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Image.network(imgPortada, fit: BoxFit.contain),
                                        ),
                                        Positioned(
                                          bottom: 8,
                                          right: 8,
                                          child: Container(
                                            padding: const EdgeInsets.all(5),
                                            decoration: BoxDecoration(
                                              color: Colors.black54,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Icon(Icons.zoom_in_rounded, color: Colors.white, size: 18),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : const Icon(Icons.apps_rounded, size: 54, color: Color(0xFF0284C7)),
                          ),
                        );


                        final widgetInfo = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0F2FE),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                categoria,
                                style: const TextStyle(
                                  color: Color(0xFF0284C7),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              titulo,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            if (subtitulo.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                subtitulo,
                                style: const TextStyle(fontSize: 15, color: Color(0xFF475569), height: 1.4),
                              ),
                            ],
                            const SizedBox(height: 16),
                            if (enlaceUrl != null)
                              ElevatedButton.icon(
                                onPressed: () => _abrirEnlaceExterno(enlaceUrl.toJS, '_blank'.toJS),
                                icon: const Icon(Icons.open_in_new_rounded, size: 19),
                                label: Text(
                                  textoBoton,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0284C7),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                          ],
                        );

                        if (esAncho) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              widgetImagen,
                              const SizedBox(width: 24),
                              Expanded(child: widgetInfo),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            widgetImagen,
                            const SizedBox(height: 16),
                            widgetInfo,
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 22),
                                   if (galeria.isNotEmpty) ...[
                    const Text(
                      'Capturas de pantalla (toca para ampliar)',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 270,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: galeria.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (context, idx) {
                          final urlFoto = galeria[idx];
                          return GestureDetector(
                            onTap: () => abrirVisorZoom(urlFoto),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: 210,
                                height: 270,
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.network(urlFoto, fit: BoxFit.contain),
                                    Positioned(
                                      bottom: 6,
                                      right: 6,
                                      child: Container(
                                        padding: const EdgeInsets.all(5),
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Icon(Icons.zoom_in_rounded, color: Colors.white, size: 16),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 22),
                  ],

                  if (descLarga.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.info_outline_rounded, color: Color(0xFF0284C7), size: 22),
                              SizedBox(width: 8),
                              Text(
                                'Acerca de esta aplicación',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            descLarga,
                            style: const TextStyle(fontSize: 14.5, color: Color(0xFF334155), height: 1.6),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  if (manualUso.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFBAE6FD), width: 1.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.menu_book_rounded, color: Color(0xFF0284C7), size: 22),
                              SizedBox(width: 8),
                              Text(
                                'Manual de Uso y Guía Rápida',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                              ),
                            ],
                          ),
                          const Divider(height: 24, color: Color(0xFFE2E8F0)),
                          Text(
                            manualUso,
                            style: const TextStyle(fontSize: 14.5, color: Color(0xFF1E293B), height: 1.65),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
Future<void> mostrarPanelAdminApps(
  BuildContext context,
  List<Map<String, dynamic>> appsIniciales, {
  Map<String, dynamic>? appPreseleccionada,
}) async {

  final tituloCtrl = TextEditingController();
  final subtituloCtrl = TextEditingController();
  final categoriaCtrl = TextEditingController(text: 'Productividad');
  final descLargaCtrl = TextEditingController();
  final manualCtrl = TextEditingController();
  final urlCtrl = TextEditingController();
  final textoBotonCtrl = TextEditingController(text: 'Abrir Aplicación');
  final tokenGithubCtrl = TextEditingController();

  String? idEditando;
  String? portadaExistente;
  Uint8List? bytesPortadaNueva;
  String? nombrePortadaNueva;

  List<String> galeriaExistente = [];
  List<({Uint8List bytes, String nombre})> galeriaNueva = [];

  bool guardando = false;
  bool subiendoGithub = false;
  
  bool tokenGuardado = false;
  List<Map<String, dynamic>> listaApps = List<Map<String, dynamic>>.from(appsIniciales);

    void cargarAppEnFormulario(Map<String, dynamic> app) {
    idEditando = app['id'].toString();
    tituloCtrl.text = app['titulo'] ?? '';
    subtituloCtrl.text = app['subtitulo'] ?? '';
    categoriaCtrl.text = app['categoria'] ?? 'General';
    descLargaCtrl.text = app['descripcion_larga'] ?? '';
    manualCtrl.text = app['manual_uso'] ?? '';
    urlCtrl.text = app['enlace_url'] ?? '';
    textoBotonCtrl.text = app['texto_boton'] ?? 'Abrir Aplicación';
    portadaExistente = app['imagen_portada'];
    bytesPortadaNueva = null;
    nombrePortadaNueva = null;
    galeriaExistente = (app['galeria_imagenes'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    galeriaNueva = [];
  }

  if (appPreseleccionada != null) {
    cargarAppEnFormulario(appPreseleccionada);
  }


  SupabaseService.obtenerTokenGithub().then((val) {
    if (val != null && val.isNotEmpty) {
      tokenGithubCtrl.text = val;
      tokenGuardado = true;
    }
    
  });

  void limpiarFormulario() {
    idEditando = null;
    tituloCtrl.clear();
    subtituloCtrl.clear();
    categoriaCtrl.text = 'Productividad';
    descLargaCtrl.clear();
    manualCtrl.clear();
    urlCtrl.clear();
    textoBotonCtrl.text = 'Abrir Aplicación';
    portadaExistente = null;
    bytesPortadaNueva = null;
    nombrePortadaNueva = null;
    galeriaExistente = [];
    galeriaNueva = [];
  }

  Future<void> recargarLista(void Function(void Function()) setStateModal) async {
    final datos = await SupabaseService.client
        .from('aplicaciones')
        .select()
        .order('orden', ascending: true);
    setStateModal(() {
      listaApps = List<Map<String, dynamic>>.from(datos);
    });
  }

  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setStateModal) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.dashboard_customize_rounded, color: Color(0xFF0284C7), size: 26),
                  SizedBox(width: 10),
                  Text(
                    'Gestor de Aplicaciones',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    leading: Icon(
                      tokenGuardado ? Icons.verified_user_rounded : Icons.vpn_key_outlined,
                      color: tokenGuardado ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                    ),
                    title: Text(
                      tokenGuardado
                          ? 'Token de GitHub configurado (Listo para subir archivos)'
                          : 'Configurar Token de GitHub (Para subir PDF/APK/EXE)',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: tokenGithubCtrl,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'github_pat_...',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () async {
                              if (tokenGithubCtrl.text.trim().isEmpty) return;
                              await SupabaseService.guardarTokenGithub(tokenGithubCtrl.text);
                              setStateModal(() => tokenGuardado = true);
                              if (ctx.mounted) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  const SnackBar(content: Text('Token de GitHub guardado de forma segura.')),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0284C7),
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Guardar'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                  const Divider(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        idEditando == null ? '➕ Publicar nueva aplicación' : '✏️ Editando aplicación',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: idEditando == null ? const Color(0xFF0284C7) : const Color(0xFFD97706),
                        ),
                      ),
                      if (idEditando != null)
                        TextButton(
                          onPressed: () => setStateModal(limpiarFormulario),
                          child: const Text('Cancelar edición', style: TextStyle(fontSize: 12)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: tituloCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nombre de la App *',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: categoriaCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Categoría',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                                    TextField(
                    controller: subtituloCtrl,
                    decoration: InputDecoration(
                      labelText: 'Descripción corta (se muestra en la tarjeta)',
                      isDense: true,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: 'Borrar texto',
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () => setStateModal(() => subtituloCtrl.clear()),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                                    TextField(
                    controller: descLargaCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Descripción detallada (pantalla de detalle)',
                      isDense: true,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: 'Borrar texto',
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () => setStateModal(() => descLargaCtrl.clear()),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                                    TextField(
                    controller: manualCtrl,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: 'Manual de Uso / Instrucciones paso a paso',
                      hintText: '1. Inicia sesión...\n2. Configura...',
                      isDense: true,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: 'Borrar texto',
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () => setStateModal(() => manualCtrl.clear()),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                  Row(
                    children: [
                                            Expanded(
                        flex: 3,
                        child: TextField(
                          controller: urlCtrl,
                          decoration: InputDecoration(
                            labelText: 'URL de la App o Descarga',
                            hintText: 'https://...',
                            isDense: true,
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              tooltip: 'Borrar URL',
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () => setStateModal(() => urlCtrl.clear()),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: textoBotonCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Texto del botón',
                            hintText: 'Abrir Web / Descargar APK',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  OutlinedButton.icon(
                    onPressed: (subiendoGithub || guardando)
                        ? null
                        : () async {
                            final resultado = await FilePicker.platform.pickFiles(
                              withData: true,
                              type: FileType.any,
                            );
                            if (resultado == null || resultado.files.isEmpty) return;
                            final archivo = resultado.files.first;
                            if (archivo.bytes == null) return;

                            setStateModal(() => subiendoGithub = true);
                            try {
                              final urlDescarga = await SupabaseService.subirArchivoAGithubRelease(
                                bytes: archivo.bytes!,
                                nombreArchivo: archivo.name,
                                nombreApp: tituloCtrl.text.trim().isEmpty ? 'App' : tituloCtrl.text.trim(),
                              );
                              setStateModal(() {
                                urlCtrl.text = urlDescarga;
                                if (textoBotonCtrl.text == 'Abrir Aplicación') {
                                  textoBotonCtrl.text = 'Descargar ${archivo.extension?.toUpperCase() ?? 'Archivo'}';
                                }
                              });
                              if (ctx.mounted) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  const SnackBar(
                                    content: Text('¡Archivo subido a GitHub Releases y URL vinculada!'),
                                  ),
                                );
                              }
                            } catch (e) {
                              if (ctx.mounted) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(content: Text('Error al subir a GitHub: $e')),
                                );
                              }
                            } finally {
                              setStateModal(() => subiendoGithub = false);
                            }
                          },
                    icon: subiendoGithub
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cloud_upload_outlined, color: Color(0xFF0284C7)),
                    label: Text(
                      subiendoGithub
                          ? 'Subiendo archivo a GitHub Releases...'
                          : 'Subir ejecutable / APK / PDF directo a GitHub (Auto-URL)',
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 40),
                      side: const BorderSide(color: Color(0xFF0284C7)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                                            Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.image_outlined, size: 18),
                                label: Text(
                                  nombrePortadaNueva != null
                                      ? 'Portada: $nombrePortadaNueva'
                                      : (portadaExistente != null ? 'Cambiar Portada' : 'Elegir Portada'),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                onPressed: () async {
                                  final picker = ImagePicker();
                                  final img = await picker.pickImage(
                                    source: ImageSource.gallery,
                                    maxWidth: 1200,
                                    imageQuality: 85,
                                  );
                                  if (img != null) {
                                    final bytes = await img.readAsBytes();
                                    setStateModal(() {
                                      bytesPortadaNueva = bytes;
                                      nombrePortadaNueva = img.name;
                                    });
                                  }
                                },
                              ),
                            ),
                            if (portadaExistente != null || bytesPortadaNueva != null)
                              IconButton(
                                tooltip: 'Eliminar imagen de portada',
                                icon: const Icon(Icons.delete_outline, color: Color(0xFFDC2626), size: 20),
                                onPressed: () async {
                                  if (portadaExistente != null) {
                                    await SupabaseService.borrarImagen(portadaExistente);
                                    if (idEditando != null) {
                                      await SupabaseService.client
                                          .from('aplicaciones')
                                          .update({'imagen_portada': null})
                                          .eq('id', idEditando!);
                                    }
                                  }
                                  setStateModal(() {
                                    portadaExistente = null;
                                    bytesPortadaNueva = null;
                                    nombrePortadaNueva = null;
                                  });
                                },
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.collections_outlined, size: 18),
                          label: Text(
                            'Capturas (${galeriaExistente.length + galeriaNueva.length})',
                            overflow: TextOverflow.ellipsis,
                          ),
                          onPressed: () async {
                            final picker = ImagePicker();
                            final imgs = await picker.pickMultiImage(
                              maxWidth: 1400,
                              imageQuality: 85,
                            );
                            if (imgs.isNotEmpty) {
                              for (final f in imgs) {
                                final b = await f.readAsBytes();
                                galeriaNueva.add((bytes: b, nombre: f.name));
                              }
                              setStateModal(() {});
                            }
                          },
                        ),
                      ),
                    ],
                  ),

                  if (galeriaExistente.isNotEmpty || galeriaNueva.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ...List.generate(galeriaExistente.length, (i) {
                          return Chip(
                            label: Text('Captura ${i + 1}', style: const TextStyle(fontSize: 11)),
                            onDeleted: () async {
                              final urlBorrar = galeriaExistente[i];
                              await SupabaseService.borrarImagen(urlBorrar);
                              setStateModal(() => galeriaExistente.removeAt(i));
                            },
                          );
                        }),
                        ...List.generate(galeriaNueva.length, (i) {
                          return Chip(
                            backgroundColor: const Color(0xFFE0F2FE),
                            label: Text('Nueva: ${galeriaNueva[i].nombre}', style: const TextStyle(fontSize: 11)),
                            onDeleted: () => setStateModal(() => galeriaNueva.removeAt(i)),
                          );
                        }),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton.icon(
                      icon: guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Icon(idEditando == null ? Icons.publish_rounded : Icons.save_rounded),
                      label: Text(
                        guardando
                            ? 'Guardando y subiendo imágenes...'
                            : (idEditando == null ? 'Publicar Aplicación' : 'Guardar Cambios'),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: idEditando == null ? const Color(0xFF0284C7) : const Color(0xFFD97706),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: (guardando || subiendoGithub)
                          ? null
                          : () async {
                              final titulo = tituloCtrl.text.trim();
                              if (titulo.isEmpty) return;

                              setStateModal(() => guardando = true);
                              try {
                                String? urlPortadaFinal = portadaExistente;
                                if (bytesPortadaNueva != null) {
                                  if (portadaExistente != null) {
                                    await SupabaseService.borrarImagen(portadaExistente);
                                  }
                                  urlPortadaFinal = await SupabaseService.subirImagen(
                                    bytesPortadaNueva!,
                                    nombrePortadaNueva ?? 'portada.jpg',
                                    prefijo: 'portada',
                                  );
                                }

                                final List<String> galeriaFinal = [...galeriaExistente];
                                for (final item in galeriaNueva) {
                                  final urlCap = await SupabaseService.subirImagen(
                                    item.bytes,
                                    item.nombre,
                                    prefijo: 'captura',
                                  );
                                  galeriaFinal.add(urlCap);
                                }

                                final payload = {
                                  'titulo': titulo,
                                  'subtitulo': subtituloCtrl.text.trim().isEmpty ? null : subtituloCtrl.text.trim(),
                                  'categoria': categoriaCtrl.text.trim().isEmpty ? 'General' : categoriaCtrl.text.trim(),
                                  'descripcion_larga': descLargaCtrl.text.trim().isEmpty ? null : descLargaCtrl.text.trim(),
                                  'manual_uso': manualCtrl.text.trim().isEmpty ? null : manualCtrl.text.trim(),
                                  'imagen_portada': urlPortadaFinal,
                                  'galeria_imagenes': galeriaFinal,
                                  'enlace_url': _normalizarUrl(urlCtrl.text),
                                  'texto_boton': textoBotonCtrl.text.trim().isEmpty
                                      ? 'Abrir Aplicación'
                                      : textoBotonCtrl.text.trim(),
                                };

                                if (idEditando == null) {
                                  final maxOrden = listaApps.isEmpty
                                      ? 1
                                      : listaApps
                                              .map((e) => (e['orden'] ?? 0) as int)
                                              .reduce((a, b) => a > b ? a : b) +
                                          1;
                                  await SupabaseService.client.from('aplicaciones').insert({
                                    ...payload,
                                    'activo': true,
                                    'orden': maxOrden,
                                  });
                                } else {
                                  await SupabaseService.client
                                      .from('aplicaciones')
                                      .update(payload)
                                      .eq('id', idEditando!);
                                }

                                limpiarFormulario();
                                await recargarLista(setStateModal);
                              } finally {
                                setStateModal(() => guardando = false);
                              }
                            },
                    ),
                  ),
                  const Divider(height: 28),
                  Text(
                    'Aplicaciones publicadas (${listaApps.length}):',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 8),
                  if (listaApps.isEmpty)
                    const Text('No hay aplicaciones aún.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13))
                  else
                    ...List.generate(listaApps.length, (index) {
                      final app = listaApps[index];
                      final bool activa = app['activo'] ?? false;
                      return Card(
                        color: const Color(0xFFF8FAFC),
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          child: Row(
                            children: [
                              Column(
                                children: [
                                  InkWell(
                                    onTap: index == 0
                                        ? null
                                        : () async {
                                            final actual = listaApps[index];
                                            final arriba = listaApps[index - 1];
                                            await SupabaseService.client
                                                .from('aplicaciones')
                                                .update({'orden': index - 1})
                                                .eq('id', actual['id']);
                                            await SupabaseService.client
                                                .from('aplicaciones')
                                                .update({'orden': index})
                                                .eq('id', arriba['id']);
                                            await recargarLista(setStateModal);
                                          },
                                    child: Icon(
                                      Icons.keyboard_arrow_up_rounded,
                                      color: index == 0 ? Colors.black12 : const Color(0xFF0284C7),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: index == listaApps.length - 1
                                        ? null
                                        : () async {
                                            final actual = listaApps[index];
                                            final abajo = listaApps[index + 1];
                                            await SupabaseService.client
                                                .from('aplicaciones')
                                                .update({'orden': index + 1})
                                                .eq('id', actual['id']);
                                            await SupabaseService.client
                                                .from('aplicaciones')
                                                .update({'orden': index})
                                                .eq('id', abajo['id']);
                                            await recargarLista(setStateModal);
                                          },
                                    child: Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: index == listaApps.length - 1 ? Colors.black12 : const Color(0xFF0284C7),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${index + 1}. ${app['titulo'] ?? ''}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                                    ),
                                    Text(
                                      '${app['categoria'] ?? 'General'} • ${(app['galeria_imagenes'] as List? ?? []).length} capturas',
                                      style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: activa,
                                activeThumbColor: const Color(0xFF16A34A),
                                onChanged: (val) async {
                                  await SupabaseService.client
                                      .from('aplicaciones')
                                      .update({'activo': val})
                                      .eq('id', app['id']);
                                  await recargarLista(setStateModal);
                                },
                              ),
                              IconButton(
                                tooltip: 'Editar',
                                icon: const Icon(Icons.edit_outlined, color: Color(0xFF0284C7), size: 20),
                                onPressed: () {
                                  setStateModal(() {
                                    idEditando = app['id'].toString();
                                    tituloCtrl.text = app['titulo'] ?? '';
                                    subtituloCtrl.text = app['subtitulo'] ?? '';
                                    categoriaCtrl.text = app['categoria'] ?? 'General';
                                    descLargaCtrl.text = app['descripcion_larga'] ?? '';
                                    manualCtrl.text = app['manual_uso'] ?? '';
                                    urlCtrl.text = app['enlace_url'] ?? '';
                                    textoBotonCtrl.text = app['texto_boton'] ?? 'Abrir Aplicación';
                                    portadaExistente = app['imagen_portada'];
                                    bytesPortadaNueva = null;
                                    nombrePortadaNueva = null;
                                    galeriaExistente = (app['galeria_imagenes'] as List<dynamic>? ?? [])
                                        .map((e) => e.toString())
                                        .toList();
                                    galeriaNueva = [];
                                  });
                                },
                              ),
                              IconButton(
                                tooltip: 'Eliminar',
                                icon: const Icon(Icons.delete_outline, color: Color(0xFFDC2626), size: 20),
                                onPressed: () async {
                                  if (idEditando == app['id'].toString()) limpiarFormulario();
                                  await SupabaseService.borrarImagen(app['imagen_portada']);
                                  for (final cap in (app['galeria_imagenes'] as List<dynamic>? ?? [])) {
                                    await SupabaseService.borrarImagen(cap.toString());
                                  }
                                  await SupabaseService.client
                                      .from('aplicaciones')
                                      .delete()
                                      .eq('id', app['id']);
                                  await recargarLista(setStateModal);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
