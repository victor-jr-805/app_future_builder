import 'dart:convert'; // Para decodificar las respuestas JSON del servidor

import 'package:flutter/material.dart'; // Librería oficial de widgets Material Design
import 'package:http/http.dart'
    as http; // Paquete para peticiones HTTP

void main() {
  runApp(
    const MiAppProfesional(),
  ); // Inicia la aplicacion
}

// StattelessWidget: La estructura principal de la app no cambia de estado directamente
class MiAppProfesional extends StatelessWidget {
  const MiAppProfesional({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner:
          false, // Desactiva la barra roja debug
      title: 'Demo FutureBuilder',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal, // Define la paleta de colores teal (verde azulado)
      ),
      home: const PantallaFutureBuilder(), // Pantalla principal
    );
  }
}

class PantallaFutureBuilder extends StatefulWidget {
  const PantallaFutureBuilder({super.key});

  @override
  State createState() => _PantallaFutureBuilderState();
}

class _PantallaFutureBuilderState extends State {
  // Variable donde almacenamos el Future de la peticion a la red
  late Future _futuroUsuarios;

  // Funcion encargada unicamente de la llamada HTTP y retorno de datos
  Future consultarApiUsuarios() async {
    final url = Uri.parse(
      'https://jsonplaceholder.typicode.com/users',
    );
    final respuesta = await http.get(url);

    if (respuesta.statusCode == 200) {
      // Retornamos directamente la lista convertida
      return jsonDecode(respuesta.body);
    } else {
      // Si el servidor falla, lanzamos una excepcion capturable por FutureBuilder
      throw Exception(
        'Error al cargar ususarios. Codigo: ${respuesta.statusCode}',
      );
    }
  }

  @override
  void initState() {
    super.initState();
    // Inicializamos la peticion HTTP cuando se crea la pantalla por primera vez
    _futuroUsuarios = consultarApiUsuarios();
  }

  // Permite recargar la peticion en pantalla cuando el usuario lo pida
  void _recargarDatos() {
    setState(() {
      _futuroUsuarios = consultarApiUsuarios();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold: Estructura basica visual de una pantalla
    // (Barra superior, cuerpo, botones)
    return Scaffold(
      appBar: AppBar(
        title: const Text('Usuarios con FutureBuilder'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          // Boton en la barra superior para recargar los datos
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _recargarDatos, // Llama a la funcion de refresco
            tooltip: 'Recargar Datos',
          ),
        ],
      ),
      // FutureBuilder: El widget estrella.
      // Se encarga de gestionar el ciclo de vida del Future
      body: FutureBuilder(
        future: _futuroUsuarios, // Le pasamos la promesa asincrona que debe escuchar
        builder: (context, snapshot) {
          // ESTADO 1: La peticion HTTP esta viajando por la red (CARGANDO)
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  // CircularProgressIndicator: Muestra un circulo animado de carga
                  CircularProgressIndicator(),
                  SizedBox(height: 15),
                  Text('Conectando con el servidor'),
                ],
              ),
            );
          }

          // ESTADO 2: La peticion fallo o hubo un error de conexion (ERROR)
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 60,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Ocurrio un Error: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: _recargarDatos,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          // ESTADO 3: Peticion completada con exito (DATOS RECIBIDOS)
          if (snapshot.hasData) {
            final usuarios = snapshot.data; // Obtenemos la lista garantizada de usuarios

            // ListView.builder: Dibuja eficientemente listas largas en pantalla
            return ListView.builder(
              itemCount: usuarios.length,
              itemBuilder: (context, index) {
                final usuario = usuarios[index];

                // CARD: COntenedor con borde suavizado y sombra visual
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  elevation:
                      2, // Controla el nivel de sombra
                  child: ListTile(
                    // ListTile: Widget prediseñado para filas con icono, titulo y subtitulo
                    leading: CircleAvatar(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      child: Text(usuario['name'][0]), // Toma la primera letra del nombre
                    ),
                    title: Text(
                      usuario['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${usuario['email']}\n📞 ${usuario['phone']}',
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                    ), // Icono a la derecha
                  ),
                );
              },
            );
          }

          // Caso por defecto si no cae en ninguno de los anteriores
          return const Center(
            child: Text('No hay datos disponibles'),
          );
        },
      ),
    );
  }
}

