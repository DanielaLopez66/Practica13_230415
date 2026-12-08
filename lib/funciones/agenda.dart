import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

import '../permisos/bitacora.dart';
import '../permisos/gestor_permisos.dart';
import '../permisos/recursos.dart';
import '../tema.dart';
import 'comun.dart';

/// READ_CONTACTS → elegir el contacto responsable. Alternativa: captura manual.
class Agenda extends StatefulWidget {
  const Agenda({super.key});

  @override
  State<Agenda> createState() => _AgendaState();
}

class _AgendaState extends State<Agenda> {
  final nombreManual = TextEditingController();
  final telefonoManual = TextEditingController();
  List<Contact>? lista;
  String filtro = '';
  String? responsable;
  String origen = '';
  bool cargando = false;
  bool rechazado = false;

  Future<void> abrirAgenda() async {
    final ok = await solicitarPermiso(context, contactos);
    if (!mounted) return;
    if (!ok) {
      setState(() => rechazado = true);
      return;
    }
    setState(() {
      cargando = true;
      rechazado = false;
    });
    try {
      // Lectura selectiva: solo nombre y teléfono
      final todos = await FlutterContacts.getAll(properties: {ContactProperty.phone});
      todos.sort((a, b) => (a.displayName ?? '').compareTo(b.displayName ?? ''));
      bitacora.registrar(contactos.nombre, 'Función', '${todos.length} contactos leídos',
          TipoEvento.aprobado);
      setState(() => lista = todos);
    } catch (e) {
      setState(() => lista = []);
      bitacora.registrar(contactos.nombre, 'Función', 'Error: $e', TipoEvento.rechazado);
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  void elegir(String nombre, String telefono, String desde) {
    setState(() {
      responsable = telefono.isEmpty ? nombre : '$nombre · $telefono';
      origen = desde;
    });
    bitacora.registrar(contactos.nombre,
        desde.contains('manual') ? 'Alternativa' : 'Función', 'Responsable: $nombre');
  }

  void registrarManual() {
    final nombre = nombreManual.text.trim();
    if (nombre.isEmpty) return;
    elegir(nombre, telefonoManual.text.trim(), 'Captura manual (sin permiso)');
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    nombreManual.dispose();
    telefonoManual.dispose();
    super.dispose();
  }

  Widget listaContactos() {
    final todos = lista;
    if (cargando) return const Center(child: CircularProgressIndicator());
    if (todos == null) return Salida.texto('Pulsa el botón para abrir tu agenda.');
    if (todos.isEmpty) return Salida.texto('No hay contactos en el teléfono.');
    final visibles = todos
        .where((c) => (c.displayName ?? '').toLowerCase().contains(filtro.toLowerCase()))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Buscar contacto',
          ),
          onChanged: (v) => setState(() => filtro = v),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 300,
          child: ListView.builder(
            itemCount: visibles.length,
            itemBuilder: (_, i) {
              final c = visibles[i];
              final nombre = c.displayName ?? 'Sin nombre';
              final tel = c.phones.isEmpty ? '' : c.phones.first.number;
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colores.tealSuave,
                  child: Text(nombre.characters.first.toUpperCase(),
                      style: const TextStyle(color: Colores.teal)),
                ),
                title: Text(nombre),
                subtitle: tel.isEmpty ? null : Text(tel),
                onTap: () => elegir(nombre, tel, 'Agenda (permiso READ_CONTACTS)'),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Pagina(
      titulo: contactos.nombre,
      children: [
        Encabezado(
          etiqueta: 'Recurso sensible · Contactos',
          titulo: 'Contacto responsable',
          descripcion: contactos.funcion,
        ),
        const TarjetaJustificacion(contactos),
        if (responsable != null)
          Salida(
            estado: Estado.ok,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Responsable: $responsable',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                Text(origen, style: const TextStyle(fontWeight: FontWeight.w400)),
              ],
            ),
          ),
        if (responsable != null) const SizedBox(height: 16),
        Tarjeta(
          titulo: 'Mi agenda',
          icono: Icons.contacts,
          pista: 'Solo lectura: no se modifica ni se sube ningún contacto.',
          children: [
            FilledButton.icon(
              onPressed: cargando ? null : abrirAgenda,
              icon: const Icon(Icons.contacts),
              label: const Text('Elegir de mi agenda'),
            ),
            const SizedBox(height: 14),
            listaContactos(),
          ],
        ),
        TarjetaAlternativa(
          recurso: contactos,
          resaltar: rechazado,
          children: [
            TextField(
              controller: nombreManual,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: telefonoManual,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Teléfono'),
              onSubmitted: (_) => registrarManual(),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: registrarManual,
              child: const Text('Guardar responsable'),
            ),
          ],
        ),
      ],
    );
  }
}
