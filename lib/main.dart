import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import 'detalle_y_admin.dart';
import 'nosotros_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
  runApp(const FelvarStudioApp());
}

class FelvarStudioApp extends StatelessWidget {
  const FelvarStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Felvar Studio | Tienda de Apps',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0284C7),
          brightness: Brightness.light,
        ),
      ),
      home: const CatalogoPublicoPage(),
    );
  }
}

class CatalogoPublicoPage extends StatefulWidget {
  const CatalogoPublicoPage({super.key});

  @override
  State<CatalogoPublicoPage> createState() => _CatalogoPublicoPageState();
}

class _CatalogoPublicoPageState extends State<CatalogoPublicoPage> {
  List<Map<String, dynamic>> _todasLasApps = [];
  StreamSubscription? _appsSub;
  StreamSubscription? _authSub;
  String _busqueda = '';
  String _categoriaSeleccionada = 'Todas';
  bool _cargando = true;
  @override
  void initState() {
    super.initState();
    _escucharAppsEnTiempoReal();
    _authSub = SupabaseService.client.auth.onAuthStateChange.listen((_) {
      if (mounted) setState(() {});
    });
  }

  void _escucharAppsEnTiempoReal() {
    _appsSub = SupabaseService.client
        .from('aplicaciones')
        .stream(primaryKey: ['id'])
        .order('orden', ascending: true)
        .listen((datos) {
      if (mounted) {
        final listaOrdenada = List<Map<String, dynamic>>.from(datos)
          ..sort((a, b) => ((a['orden'] ?? 0) as int).compareTo((b['orden'] ?? 0) as int));
        setState(() {
          _todasLasApps = listaOrdenada;
          _cargando = false;
        });
      }
    }, onError: (_) {
      if (mounted) setState(() => _cargando = false);
    });
  }

  @override
  void dispose() {
    _appsSub?.cancel();
    _authSub?.cancel();
    super.dispose();
  }

  List<String> get _categoriasDisponibles {
    final cats = <String>{'Todas'};
    for (final app in _todasLasApps) {
      if ((app['activo'] ?? false) == true) {
        final cat = (app['categoria'] ?? '').toString().trim();
        if (cat.isNotEmpty) cats.add(cat);
      }
    }
    return cats.toList();
  }

  List<Map<String, dynamic>> get _appsFiltradas {
    return _todasLasApps.where((app) {
      final activa = (app['activo'] ?? false) == true;
      if (!activa) return false;

      if (_categoriaSeleccionada != 'Todas' &&
          (app['categoria'] ?? '').toString().trim() != _categoriaSeleccionada) {
        return false;
      }

      if (_busqueda.isNotEmpty) {
        final q = _busqueda.toLowerCase();
        final titulo = (app['titulo'] ?? '').toString().toLowerCase();
        final sub = (app['subtitulo'] ?? '').toString().toLowerCase();
        final cat = (app['categoria'] ?? '').toString().toLowerCase();
        return titulo.contains(q) || sub.contains(q) || cat.contains(q);
      }

      return true;
    }).toList();
  }
  void _mostrarLoginAdmin() {
    final emailCtrl = TextEditingController(text: SupabaseService.adminEmail);
    final passCtrl = TextEditingController();
    bool cargando = false;
    bool verClave = false;
    String? errorMsg;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateModal) {
          Future<void> iniciarSesion() async {
            setStateModal(() {
              cargando = true;
              errorMsg = null;
            });
            try {
              await SupabaseService.client.auth.signInWithPassword(
                email: emailCtrl.text.trim(),
                password: passCtrl.text.trim(),
              );
              if (ctx.mounted) Navigator.of(ctx).pop();
            } on AuthException catch (e) {
              setStateModal(() => errorMsg = e.message);
            } catch (_) {
              setStateModal(() => errorMsg = 'Error al conectar con el servidor.');
            } finally {
              if (ctx.mounted) setStateModal(() => cargando = false);
            }
          }

          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.admin_panel_settings_rounded, color: Color(0xFF0284C7)),
                SizedBox(width: 8),
                Text(
                  'Acceso Administrador',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
              ],
            ),
            content: SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Correo Admin',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passCtrl,
                    obscureText: !verClave,
                    onSubmitted: (_) => iniciarSesion(),
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      isDense: true,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(verClave ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setStateModal(() => verClave = !verClave),
                      ),
                    ),
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 10),
                    Text(errorMsg!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12)),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: cargando ? null : iniciarSesion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0284C7),
                  foregroundColor: Colors.white,
                ),
                child: cargando
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Entrar'),
              ),
            ],
          );
        },
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final apps = _appsFiltradas;
    final esAdmin = SupabaseService.esAdmin;

    return Scaffold(
      backgroundColor: const Color(0xFFE2E8F0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0.5,
        shadowColor: Colors.black12,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2FE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.apps_rounded, color: Color(0xFF0284C7), size: 22),
            ),
            const SizedBox(width: 10),
            const Text(
              'Felvar Studio',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.bold,
                fontSize: 20,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        actions: [

           // --- BOTÓN NUEVO: QUIÉNES SOMOS Y CONTACTO ---
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NosotrosPage()),
              );
            },
            icon: const Icon(Icons.person_outline_rounded, size: 19),
            label: const Text(
              '¿Quienes Somos?',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF0F172A),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
          const SizedBox(width: 4),
          // --- FIN BOTÓN NUEVO ---


          if (esAdmin) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ElevatedButton.icon(
                onPressed: () => mostrarPanelAdminApps(context, _todasLasApps),
                icon: const Icon(Icons.dashboard_customize_rounded, size: 18),
                label: const Text('Gestionar Apps'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0284C7),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Cerrar sesión Admin',
              icon: const Icon(Icons.logout_rounded, color: Color(0xFF64748B)),
              onPressed: () => SupabaseService.client.auth.signOut(),
            ),
          ] else
            IconButton(
              tooltip: 'Acceso Administrador',
              icon: const Icon(Icons.lock_outline_rounded, color: Color(0xFF94A3B8), size: 20),
              onPressed: _mostrarLoginAdmin,
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1150),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final esAncho = constraints.maxWidth > 680;
                    return Flex(
                      direction: esAncho ? Axis.horizontal : Axis.vertical,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: esAncho ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Aplicaciones y Herramientas',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Explora nuestras soluciones digitales, descarga utilidades y consulta sus manuales.',
                              style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                        if (!esAncho) const SizedBox(height: 16),
                        SizedBox(
                          width: esAncho ? 300 : double.infinity,
                          child: TextField(
                            onChanged: (val) => setState(() => _busqueda = val),
                            decoration: InputDecoration(
                              hintText: 'Buscar aplicación...',
                              hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF64748B), size: 20),
                              filled: true,
                              fillColor: Colors.white,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                if (_categoriasDisponibles.length > 1)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _categoriasDisponibles.map((cat) {
                        final seleccionada = _categoriaSeleccionada == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(cat),
                            selected: seleccionada,
                            selectedColor: const Color(0xFF0284C7),
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: seleccionada ? const Color(0xFF0284C7) : const Color(0xFFE2E8F0),
                            ),
                            labelStyle: TextStyle(
                              color: seleccionada ? Colors.white : const Color(0xFF334155),
                              fontWeight: seleccionada ? FontWeight.bold : FontWeight.w500,
                              fontSize: 13,
                            ),
                            onSelected: (_) => setState(() => _categoriaSeleccionada = cat),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                const SizedBox(height: 20),

                Expanded(
                  child: _cargando
                      ? const Center(child: CircularProgressIndicator(color: Color(0xFF0284C7)))
                      : apps.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.inventory_2_outlined, size: 54, color: Color(0xFFCBD5E1)),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Aún no hay aplicaciones publicadas en esta sección.',
                                    style: TextStyle(color: Color(0xFF64748B), fontSize: 15),
                                  ),
                                  if (esAdmin) ...[
                                    const SizedBox(height: 14),
                                    ElevatedButton.icon(
                                      onPressed: () => mostrarPanelAdminApps(context, _todasLasApps),
                                      icon: const Icon(Icons.add),
                                      label: const Text('Publicar mi primera App'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF0284C7),
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                int columnas = 1;
                                if (constraints.maxWidth >= 950) {
                                  columnas = 3;
                                } else if (constraints.maxWidth >= 600) {
                                  columnas = 2;
                                }

                                return GridView.builder(
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columnas,
                                    crossAxisSpacing: 18,
                                    mainAxisSpacing: 18,
                                    childAspectRatio: 1.05,
                                  ),
                                  itemCount: apps.length,
                                  itemBuilder: (context, index) => _TarjetaApp(app: apps[index]),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
class _TarjetaApp extends StatelessWidget {
  final Map<String, dynamic> app;
  const _TarjetaApp({required this.app});

  @override
  Widget build(BuildContext context) {
    final String? imgPortada = app['imagen_portada'];
    final String titulo = app['titulo'] ?? 'Sin título';
    final String subtitulo = app['subtitulo'] ?? '';
    final String categoria = app['categoria'] ?? 'General';

    void abrirDetalle() {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => DetalleAppPage(app: app)),
      );
    }

        return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2), // <-- BORDE MÁS DEFINIDO
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.08), // <-- SOMBRA MÁS NÍTIDA
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(

        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                       Expanded(
              flex: 5,
              child: InkWell(
                onTap: abrirDetalle,
                child: Container(
                  color: const Color(0xFFF1F5F9),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (imgPortada != null && imgPortada.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Image.network(
                            imgPortada,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => _placeholderPortada(),
                          ),
                        )
                      else
                        _placeholderPortada(),

                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          categoria,
                          style: const TextStyle(
                            color: Color(0xFF0284C7),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: abrirDetalle,
                          child: Text(
                            titulo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitulo.isEmpty ? 'Haz clic para ver capturas, manual y descarga.' : subtitulo,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), height: 1.3),
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: abrirDetalle,
                        icon: const Icon(Icons.visibility_outlined, size: 17),
                        label: const Text('Ver detalles y manual'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF0284C7),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderPortada() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.widgets_rounded, size: 48, color: Color(0xFF0284C7)),
      ),
    );
  }
}
