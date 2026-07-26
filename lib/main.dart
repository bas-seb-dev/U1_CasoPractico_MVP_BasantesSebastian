import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; 
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadItems(); // carga la lista guardada
  runApp(MyApp());
}
 
// Lista global compartida
List<String> items = [];
 
class MyApp extends StatelessWidget {
  const MyApp({super.key});
 
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ejemplo 3 páginas con formulario',
      initialRoute: '/',
      routes: {
        '/': (context) => Pagina1(),
        '/pagina2': (context) => Pagina2(),
        '/pagina3': (context) => Pagina3(),
      },
    );
  }
}
 
class Pagina1 extends StatelessWidget {
  const Pagina1({super.key});
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Caso Práctico 1")),
      backgroundColor: const Color.fromARGB(255, 183, 191, 114),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // centra verticalmente
          children: [
            // 👇 Imagen arriba
            Image.asset('assets/logo.png', width: 150, height: 150),
            const SizedBox(height: 20), // espacio entre imagen y botón
            // 👇 Botón debajo
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/pagina2');
              },
              child: const Text("Ir a Pendientes"),
            ),
          ],
        ),
      ),
    );
  }
}
 
class Pagina2 extends StatefulWidget {
  const Pagina2({super.key});
 
  @override
  _Pagina2State createState() => _Pagina2State();
}
 
class _Pagina2State extends State<Pagina2> {
  @override
  void initState() {
    super.initState();
    loadItems().then((_) {
      setState(() {}); // refresca la UI con lo cargado
    });
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Listado de Pendientes")),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: items.map((item) {
                return ListTile(
                  leading: Icon(Icons.check_circle, color: Colors.blue),
                  title: Text(item),
                );
              }).toList(),
            ),
          ),
          SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/pagina3').then((_) {
                setState(() {}); // refresca la lista al volver
                loadItems();
              });
            },
            child: Text("Nueva Tarea"),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}
 
class Pagina3 extends StatefulWidget {
  const Pagina3({super.key});
 
  @override
  _Pagina3State createState() => _Pagina3State();
}
 
class _Pagina3State extends State<Pagina3> {
  final _formKey = GlobalKey<FormState>();
 
  final TextEditingController _servicioController = TextEditingController();
  final TextEditingController _numeroController = TextEditingController();
  final TextEditingController _personaController = TextEditingController();
 
  void _agregarElemento() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        items.add(
          "${_servicioController.text} - ${_personaController.text} (${_numeroController.text})",
        );
        _servicioController.clear();
        _numeroController.clear();
        _personaController.clear();
      });
      await saveItems(); //  guarda la lista en SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('items', items);
      print(items);
 
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("NNueva tarea agregada a la lista")));
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ingreso de nueva tarea")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey, // clave del formulario
          child: Column(
            children: [
              TextFormField(
                controller: _servicioController,
                decoration: InputDecoration(
                  labelText: "Titulo de la tarea",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "El campo titulo de la tarea es obligatorio";
                  }
                  return null;
                },
              ),
              SizedBox(height: 15),
              TextFormField(
                controller: _numeroController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: "Fecha del pendiente",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "El campo fecha del pendiente es obligatorio";
                  }
                  return null;
                },
              ),
              SizedBox(height: 15),
              TextFormField(
                controller: _personaController,
                decoration: InputDecoration(
                  labelText: "Descripción de la tarea",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "El campo descripción de la tarea es obligatorio";
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _agregarElemento,
                child: Text("Agregar a la lista de pendientes"),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // volver a Página 2
                },
                child: Text("Regresar a la lista de pendientes"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
 
Future<void> saveItems() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList('items', items);
}
 
Future<void> loadItems() async {
  final prefs = await SharedPreferences.getInstance();
  final savedItems = prefs.getStringList('items');
  if (savedItems != null) {
    items = savedItems;
  }
}