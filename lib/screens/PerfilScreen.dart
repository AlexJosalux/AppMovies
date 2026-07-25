import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pelilex/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nickController;
  late TextEditingController _correoController;
  late TextEditingController _fechaController;
  
  String? _fotoUrl;
  XFile? foto;
  bool _cargando = true;
  bool _actualizando = false;
  bool _modoEdicion = false;

  @override
  void initState() {
    super.initState();
    _nickController = TextEditingController();
    _correoController = TextEditingController();
    _fechaController = TextEditingController();
    _cargarDatos();
  }

  @override
  void dispose() {
    _nickController.dispose();
    _correoController.dispose();
    _fechaController.dispose();
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    
    print('🔄 Recargando datos del usuario...');
    
    try {
      final response = await supabase
          .from('usuarios')
          .select('nick, correo, fecha_nacimiento, foto')
          .eq('id', user.id)
          .maybeSingle();

      if (response != null && mounted) {
        print('Datos recibidos. Foto URL: ${response['foto']}');
        setState(() {
          _nickController.text = response['nick'] ?? '';
          _correoController.text = response['correo'] ?? '';
          _fechaController.text = response['fecha_nacimiento'] ?? '';
          _fotoUrl = response['foto'];
          _cargando = false;
        });
      } else if (mounted) {
        setState(() => _cargando = false);
      }
    } catch (e) {
      print('❌ Error al cargar datos: $e');
      if (mounted) {
        setState(() => _cargando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  void actualizarFoto(XFile nuevaFoto) {
    setState(() { foto = nuevaFoto; });
  }

  Future<void> abrirGaleria(Function actualizarImagen) async {
    final imagen = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (imagen != null) actualizarImagen(imagen);
  }

  Future<void> tomarFoto(Function actualizarImagen) async {
    final imagen = await ImagePicker().pickImage(source: ImageSource.camera);
    if (imagen != null) actualizarImagen(imagen);
  }

  Future<void> subirImagen() async {
    if (foto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una imagen primero'), backgroundColor: Color.fromARGB(255, 0, 55, 255)),
      );
      return;
    }

    final user = supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay usuario autenticado'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _actualizando = true);

    try {
      print('========================================');
      print('INICIANDO SUBIDA');
      print('User ID: ${user.id}');
      print('Archivo: ${foto!.path}');
      
      final avatarFile = File(foto!.path);
      final extension = foto!.path.split('.').last.toLowerCase();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = '${user.id}/avatar.$extension';
      
      print('📂 Bucket: foto');
      print('📍 Path completo: $path');
      print('📦 Tamaño: ${await avatarFile.length()} bytes');
      print('========================================');

      if (!await avatarFile.exists()) {
        throw Exception('El archivo no existe: ${avatarFile.path}');
      }

      print('Subiendo a Supabase...');
      
      final uploadResult = await supabase.storage
          .from('foto')
          .upload(path, avatarFile, fileOptions: const FileOptions(upsert: true));
      
      print('Subida exitosa: $uploadResult');

      final fotoUrl = supabase.storage.from('foto').getPublicUrl(path);
      print('URL generada: $fotoUrl');

      print('Actualizando tabla usuarios...');
      
      final checkResult = await supabase
          .from('usuarios')
          .select('id, nick')
          .eq('id', user.id)
          .single();
      
      print('🔍 Registro verificado: $checkResult');
      
      final updateResult = await supabase
          .from('usuarios')
          .update({'foto': fotoUrl})
          .eq('id', user.id)
          .select();
      
      print('Resultado de actualización: $updateResult');
      print('========================================');

      if (mounted) {
        setState(() {
          _fotoUrl = fotoUrl;
          foto = null;
          _actualizando = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Imagen subida correctamente'), backgroundColor: Colors.green),
        );
        
        await _cargarDatos();
      }
    } catch (e, stackTrace) {
      print('❌ ERROR FATAL: $e');
      print('❌ Stack trace: $stackTrace');
      print('========================================');
      
      if (mounted) {
        setState(() => _actualizando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: ${e.toString()}'),
            backgroundColor: const Color.fromARGB(255, 54, 57, 244),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _actualizarDatos() async {
    if (!_formKey.currentState!.validate()) return;
    final user = supabase.auth.currentUser;
    if (user == null) return;

    setState(() => _actualizando = true);
    try {
      await supabase.from('usuarios').update({
        'nick': _nickController.text.trim(),
        'correo': _correoController.text.trim(),
        'fecha_nacimiento': _fechaController.text.trim(),
        if (_fotoUrl != null) 'foto': _fotoUrl,
      }).eq('id', user.id);

      if (mounted) {
        setState(() { _modoEdicion = false; _actualizando = false; });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil actualizado'), backgroundColor: Colors.blue),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _actualizando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $e'), backgroundColor: const Color(0xFF4936F4)),
        );
      }
    }
  }

  Future<void> _cerrarSesion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2B2B2B),
        title: const Text('Cerrar sesión', style: TextStyle(color: Colors.white)),
        content: const Text('¿Estás seguro?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), style: ElevatedButton.styleFrom(backgroundColor: Colors.blue), child: const Text('Cerrar sesión')),
        ],
      ),
    );
    if (confirmar == true) {
      await supabase.auth.signOut();
      if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Perfil', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          if (!_modoEdicion)
            IconButton(icon: const Icon(Icons.edit, color: Colors.white), onPressed: () => setState(() => _modoEdicion = true)),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator(color: Colors.lightBlue))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 60,
                          backgroundColor: const Color.fromARGB(255, 21, 0, 255),
                          key: ValueKey(_fotoUrl), 
                          backgroundImage: foto != null
                              ? FileImage(File(foto!.path))
                              : (_fotoUrl != null && _fotoUrl!.isNotEmpty
                                  ? NetworkImage('$_fotoUrl?timestamp=${DateTime.now().millisecondsSinceEpoch}') 
                                  : null),
                          child: (foto == null && (_fotoUrl == null || _fotoUrl!.isEmpty))
                              ? const Icon(Icons.person, size: 60, color: Colors.white)
                              : null,
                        ),
                        if (_modoEdicion)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                              child: IconButton(
                                icon: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                                onPressed: () => abrirGaleria(actualizarFoto),
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (_modoEdicion) ...[
                      const SizedBox(height: 15),
                      FilledButton(onPressed: () => abrirGaleria(actualizarFoto), child: const Text('Abrir galería')),
                      const SizedBox(height: 10),
                      FilledButton(onPressed: () => tomarFoto(actualizarFoto), child: const Text('Tomar foto')),
                      const SizedBox(height: 10),
                      ElevatedButton(onPressed: _actualizando ? null : subirImagen, child: Text(_actualizando ? 'Subiendo...' : 'Subir Imagen')),
                    ],
                    const SizedBox(height: 30),
                    TextFormField(
                      controller: _nickController,
                      enabled: _modoEdicion,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      decoration: _inputDecoration('Nick', Icons.badge_outlined),
                      validator: (v) => (v == null || v.isEmpty) ? 'El nick es obligatorio' : null,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _correoController,
                      enabled: _modoEdicion,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      decoration: _inputDecoration('Correo', Icons.email_outlined),
                      validator: (v) => (v == null || v.isEmpty || !v.contains('@')) ? 'Correo inválido' : null,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _fechaController,
                      enabled: _modoEdicion,
                      readOnly: true,
                      onTap: _modoEdicion
                          ? () async {
                              DateTime? fecha = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(1900),
                                lastDate: DateTime.now(),
                              );
                              if (fecha != null) {
                                setState(() => _fechaController.text = '${fecha.day}/${fecha.month}/${fecha.year}');
                              }
                            }
                          : null,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      decoration: _inputDecoration('Fecha de nacimiento', Icons.calendar_today),
                    ),
                    const SizedBox(height: 40),
                    if (_modoEdicion) ...[
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _actualizando ? null : _actualizarDatos,
                          icon: _actualizando
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.save),
                          label: Text(_actualizando ? 'Actualizando...' : 'Guardar cambios'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700], foregroundColor: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _modoEdicion = false;
                              foto = null;
                            });
                            _cargarDatos();
                          },
                          child: const Text('Cancelar'),
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54)),
                        ),
                      ),
                    ] else ...[
                      ListTile(leading: const Icon(Icons.feedback, color: Colors.white70), title: const Text('Enviar sugerencia', style: TextStyle(color: Colors.white)), onTap: () {}),
                      const Divider(color: Colors.white24),
                      ListTile(leading: const Icon(Icons.logout, color: Colors.blue), title: const Text('Cerrar sesión', style: TextStyle(color: Colors.blue)), onTap: _cerrarSesion),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.white54),
      filled: true,
      fillColor: const Color(0xFF2B2B2B),
      prefixIcon: Icon(icon, color: Colors.white54),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.lightBlue, width: 2)),
    );
  }
}