import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'supabase_service.dart';

@JS('window.open')
external void _abrirEnlaceExterno(JSString url, JSString target);
class NosotrosPage extends StatefulWidget {
  const NosotrosPage({super.key});

  @override
  State<NosotrosPage> createState() => _NosotrosPageState();
}

class _NosotrosPageState extends State<NosotrosPage> {
  Map<String, dynamic>? _info;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarInfo();
  }

  Future<void> _cargarInfo() async {
    setState(() => _cargando = true);
    final datos = await SupabaseService.obtenerInfoNosotros();
    if (mounted) {
      setState(() {
        _info = datos;
        _cargando = false;
      });
    }
  }
  void _abrirWhatsApp(String numeroRaw) {
    final soloDigitos = numeroRaw.replaceAll(RegExp(r'[^0-9]'), '');
    if (soloDigitos.isEmpty) return;
    final numeroFinal = soloDigitos.length == 10 ? '52$soloDigitos' : soloDigitos;
    final mensaje = Uri.encodeComponent('Hola, vengo de la página de Felvar Studio y me gustaría más información.');
    final enlaceWa = 'https://' 'wa.me/$numeroFinal?text=$mensaje';
    _abrirEnlaceExterno(enlaceWa.toJS, '_blank'.toJS);

  }

  void _llamarTelefono(String numeroRaw) {
    final limpio = numeroRaw.replaceAll(RegExp(r'[^0-9+]'), '');
    if (limpio.isEmpty) return;
    _abrirEnlaceExterno('tel:$limpio'.toJS, '_self'.toJS);
  }

  void _enviarCorreo(String correo) {
    if (correo.trim().isEmpty) return;
    final asunto = Uri.encodeComponent('Contacto desde Felvar Studio');
    _abrirEnlaceExterno('mailto:${correo.trim()}?subject=$asunto'.toJS, '_self'.toJS);
  }

  void _abrirVisorZoom(String url) {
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
              maxScale: 4.0,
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
  @override
  Widget build(BuildContext context) {
    final esAdmin = SupabaseService.esAdmin;
    final titulo = (_info?['titulo'] ?? 'Felvar Studio').toString();
    final subtitulo = (_info?['subtitulo'] ?? '').toString();
    final descripcion = (_info?['descripcion'] ?? '').toString();
    final fotoUrl = (_info?['foto_url'] ?? '').toString();
    final correo = (_info?['correo'] ?? '').toString().trim();
    final telefono = (_info?['telefono'] ?? '').toString().trim();
    final whatsapp = (_info?['whatsapp'] ?? '').toString().trim();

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
        title: const Text(
          'Quiénes Somos y Contacto',
          style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          if (esAdmin && _info != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ElevatedButton.icon(
                onPressed: () async {
                  await mostrarModalEditarNosotros(context, _info!, onGuardado: _cargarInfo);
                },
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('Editar Información'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0284C7),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0284C7)))
          : SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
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
                              final widgetFoto = Center(
                                child: GestureDetector(
                                  onTap: fotoUrl.isNotEmpty ? () => _abrirVisorZoom(fotoUrl) : null,
                                  child: Container(
                                    width: 170,
                                    height: 170,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFFE0F2FE),
                                      border: Border.all(color: const Color(0xFFBAE6FD), width: 4),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF0284C7).withValues(alpha: 0.12),
                                          blurRadius: 16,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: ClipOval(
                                      child: fotoUrl.isNotEmpty
                                          ? Image.network(
                                              fotoUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Icon(
                                                Icons.person_rounded,
                                                size: 76,
                                                color: Color(0xFF0284C7),
                                              ),
                                            )
                                          : const Icon(
                                              Icons.person_rounded,
                                              size: 76,
                                              color: Color(0xFF0284C7),
                                            ),
                                    ),
                                  ),
                                ),
                              );
                              final widgetTexto = Column(
                                crossAxisAlignment: esAncho ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE0F2FE),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      'Acerca de Nosotros',
                                      style: TextStyle(
                                        color: Color(0xFF0284C7),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    titulo,
                                    textAlign: esAncho ? TextAlign.left : TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  if (subtitulo.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      subtitulo,
                                      textAlign: esAncho ? TextAlign.left : TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF0284C7),
                                      ),
                                    ),
                                  ],
                                  if (descripcion.isNotEmpty) ...[
                                    const SizedBox(height: 14),
                                    Text(
                                      descripcion,
                                      textAlign: esAncho ? TextAlign.left : TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Color(0xFF334155),
                                        height: 1.65,
                                      ),
                                    ),
                                  ],
                                ],
                              );

                              if (esAncho) {
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    widgetFoto,
                                    const SizedBox(width: 28),
                                    Expanded(child: widgetTexto),
                                  ],
                                );
                              }
                              return Column(
                                children: [
                                  widgetFoto,
                                  const SizedBox(height: 20),
                                  widgetTexto,
                                ],
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Canales de Contacto Directo',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '¿Tienes un proyecto en mente o necesitas soporte con alguna aplicación? Contáctanos directamente:',
                          style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 16),

                        LayoutBuilder(
                          builder: (context, constraints) {
                            final tarjetas = <Widget>[
                              if (whatsapp.isNotEmpty)
                                _TarjetaContacto(
                                  icono: Icons.chat_rounded,
                                  colorIcono: const Color(0xFF16A34A),
                                  colorFondoIcono: const Color(0xFFDCFCE7),
                                  titulo: 'WhatsApp Directo',
                                  valor: whatsapp,
                                  textoBoton: 'Enviar Mensaje',
                                  colorBoton: const Color(0xFF16A34A),
                                  onTap: () => _abrirWhatsApp(whatsapp),
                                ),
                              if (telefono.isNotEmpty)
                                _TarjetaContacto(
                                  icono: Icons.phone_in_talk_rounded,
                                  colorIcono: const Color(0xFF0284C7),
                                  colorFondoIcono: const Color(0xFFE0F2FE),
                                  titulo: 'Teléfono',
                                  valor: telefono,
                                  textoBoton: 'Llamar Ahora',
                                  colorBoton: const Color(0xFF0284C7),
                                  onTap: () => _llamarTelefono(telefono),
                                  onCopiar: () {
                                    Clipboard.setData(ClipboardData(text: telefono));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Teléfono copiado al portapapeles')),
                                    );
                                  },
                                ),
                              if (correo.isNotEmpty)
                                _TarjetaContacto(
                                  icono: Icons.email_outlined,
                                  colorIcono: const Color(0xFFD97706),
                                  colorFondoIcono: const Color(0xFFFEF3C7),
                                  titulo: 'Correo Electrónico',
                                  valor: correo,
                                  textoBoton: 'Enviar Correo',
                                  colorBoton: const Color(0xFFD97706),
                                  onTap: () => _enviarCorreo(correo),
                                  onCopiar: () {
                                    Clipboard.setData(ClipboardData(text: correo));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Correo copiado al portapapeles')),
                                    );
                                  },
                                ),
                            ];

                            if (tarjetas.isEmpty) {
                              return Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: const Text(
                                  'Aún no se han configurado medios de contacto.',
                                  style: TextStyle(color: Color(0xFF64748B)),
                                ),
                              );
                            }

                            final esAncho = constraints.maxWidth > 680;
                            if (esAncho) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: tarjetas
                                    .map((t) => Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 6),
                                            child: t,
                                          ),
                                        ))
                                    .toList(),
                              );
                            }
                            return Column(
                              children: tarjetas
                                  .map((t) => Padding(
                                        padding: const EdgeInsets.only(bottom: 12),
                                        child: t,
                                      ))
                                  .toList(),
                            );
                          },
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
class _TarjetaContacto extends StatelessWidget {
  final IconData icono;
  final Color colorIcono;
  final Color colorFondoIcono;
  final String titulo;
  final String valor;
  final String textoBoton;
  final Color colorBoton;
  final VoidCallback onTap;
  final VoidCallback? onCopiar;

  const _TarjetaContacto({
    required this.icono,
    required this.colorIcono,
    required this.colorFondoIcono,
    required this.titulo,
    required this.valor,
    required this.textoBoton,
    required this.colorBoton,
    required this.onTap,
    this.onCopiar,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorFondoIcono,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icono, color: colorIcono, size: 24),
              ),
              if (onCopiar != null)
                IconButton(
                  tooltip: 'Copiar',
                  icon: const Icon(Icons.copy_rounded, size: 18, color: Color(0xFF64748B)),
                  onPressed: onCopiar,
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            titulo,
            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          SelectableText(
            valor,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorBoton,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(textoBoton, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
            ),
          ),
        ],
      ),
    );
  }
}
Future<void> mostrarModalEditarNosotros(
  BuildContext context,
  Map<String, dynamic> datosActuales, {
  VoidCallback? onGuardado,
}) async {
  final tituloCtrl = TextEditingController(text: datosActuales['titulo'] ?? 'Felvar Studio');
  final subtituloCtrl = TextEditingController(text: datosActuales['subtitulo'] ?? '');
  final descCtrl = TextEditingController(text: datosActuales['descripcion'] ?? '');
  final correoCtrl = TextEditingController(text: datosActuales['correo'] ?? '');
  final telCtrl = TextEditingController(text: datosActuales['telefono'] ?? '');
  final waCtrl = TextEditingController(text: datosActuales['whatsapp'] ?? '');

  String? fotoExistente = (datosActuales['foto_url'] ?? '').toString().isEmpty
      ? null
      : datosActuales['foto_url'].toString();
  Uint8List? bytesFotoNueva;
  String? nombreFotoNueva;
  bool guardando = false;

  await showDialog(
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
                  Icon(Icons.badge_outlined, color: Color(0xFF0284C7), size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Editar Quiénes Somos y Contacto',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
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
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: const Color(0xFFE0F2FE),
                        backgroundImage: bytesFotoNueva != null
                            ? MemoryImage(bytesFotoNueva!)
                            : (fotoExistente != null ? NetworkImage(fotoExistente!) as ImageProvider : null),
                        child: (bytesFotoNueva == null && fotoExistente == null)
                            ? const Icon(Icons.person_rounded, size: 34, color: Color(0xFF0284C7))
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.photo_camera_outlined, size: 18),
                          label: Text(
                            nombreFotoNueva != null
                                ? 'Seleccionada: $nombreFotoNueva'
                                : (fotoExistente != null ? 'Cambiar Foto' : 'Subir Mi Foto'),
                            overflow: TextOverflow.ellipsis,
                          ),
                          onPressed: () async {
                            final picker = ImagePicker();
                            final img = await picker.pickImage(
                              source: ImageSource.gallery,
                              maxWidth: 900,
                              imageQuality: 85,
                            );
                            if (img != null) {
                              final bytes = await img.readAsBytes();
                              setStateModal(() {
                                bytesFotoNueva = bytes;
                                nombreFotoNueva = img.name;
                              });
                            }
                          },
                        ),
                      ),
                      if (fotoExistente != null || bytesFotoNueva != null)
                        IconButton(
                          tooltip: 'Quitar foto',
                          icon: const Icon(Icons.delete_outline, color: Color(0xFFDC2626)),
                          onPressed: () async {
                            if (fotoExistente != null) {
                              await SupabaseService.borrarImagen(fotoExistente);
                            }
                            setStateModal(() {
                              fotoExistente = null;
                              bytesFotoNueva = null;
                              nombreFotoNueva = null;
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: tituloCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre o Estudio *',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: subtituloCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Subtítulo / Especialidad',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Descripción (¿Quiénes somos?)',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Datos de Contacto:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                     controller: waCtrl,

                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'WhatsApp (ej. 442 123 4567)',
                      prefixIcon: Icon(Icons.chat_outlined, size: 19),
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: telCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono para llamadas',
                      prefixIcon: Icon(Icons.phone_outlined, size: 19),
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: correoCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.email_outlined, size: 19),
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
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
                          : const Icon(Icons.save_rounded),
                      label: Text(guardando ? 'Guardando...' : 'Guardar Información'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0284C7),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: guardando
                          ? null
                          : () async {
                              if (tituloCtrl.text.trim().isEmpty) return;
                              setStateModal(() => guardando = true);
                              try {
                                String? urlFotoFinal = fotoExistente;
                                if (bytesFotoNueva != null) {
                                  if (fotoExistente != null) {
                                    await SupabaseService.borrarImagen(fotoExistente);
                                  }
                                  urlFotoFinal = await SupabaseService.subirImagen(
                                    bytesFotoNueva!,
                                    nombreFotoNueva ?? 'perfil.jpg',
                                    prefijo: 'nosotros',
                                  );
                                }

                                await SupabaseService.guardarInfoNosotros(
                                  titulo: tituloCtrl.text,
                                  subtitulo: subtituloCtrl.text,
                                  descripcion: descCtrl.text,
                                  fotoUrl: urlFotoFinal,
                                  correo: correoCtrl.text,
                                  telefono: telCtrl.text,
                                  whatsapp: waCtrl.text,
                                );

                                onGuardado?.call();
                                if (ctx.mounted) Navigator.of(ctx).pop();
                              } finally {
                                if (ctx.mounted) setStateModal(() => guardando = false);
                              }
                            },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
