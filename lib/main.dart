import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://klbqlbhhdgqzvodukjzw.supabase.co',
    publishableKey: 'sb_publishable_d1FyJ8GoFJ-_ha87ZUPq2g_B7Td-Bom',
  );

  runApp(const DirectoDelCampoApp());
}

class DirectoDelCampoApp extends StatelessWidget {
  const DirectoDelCampoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Directo del Campo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
        ),
        useMaterial3: true,
      ),
      home: const InicioPage(),
    );
  }
}

class InicioPage extends StatelessWidget {
  const InicioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        title: const Text(
          'Directo del Campo',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.agriculture,
                size: 90,
                color: Color(0xFF2E7D32),
              ),
              const SizedBox(height: 20),
              const Text(
                'Del campo a tu negocio',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF245C29),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Conectamos productores agrícolas '
                'con compradores comerciales.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                    );
                  },
                  child: const Text('Ingresar'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RegistroPage(),
                      ),
                    );
                  },
                  child: const Text('Registrarse'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _cargando = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  
  Future<void> _iniciarSesion() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() {
    _cargando = true;
  });

  try {
    // 1. Autenticar al usuario
    final respuesta = await Supabase.instance.client.auth.signInWithPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    final usuario = respuesta.user;

    if (usuario == null) {
      throw Exception('No se pudo identificar al usuario.');
    }

    // 2. Consultar su perfil y su rol
    final perfil = await Supabase.instance.client
        .from('profiles')
        .select('full_name, role')
        .eq('id', usuario.id)
        .single();

    if (!mounted) return;

    final nombre = perfil['full_name'] as String;
    final rol = perfil['role'] as String;

    // 3. Abrir el panel correspondiente
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => DashboardPage(
          fullName: nombre,
          role: rol,
        ),
      ),
    );
  } on AuthException catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error de inicio de sesión: ${error.message}'),
      ),
    );
  } catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('No se pudo cargar tu perfil: $error'),
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        _cargando = false;
      });
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text('Iniciar sesión'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Icon(
                  Icons.agriculture,
                  size: 75,
                  color: Color(0xFF2E7D32),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Bienvenido de nuevo',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa tu correo electrónico';
                    }
                    if (!value.contains('@') || !value.contains('.')) {
                      return 'Ingresa un correo válido';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa tu contraseña';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _cargando ? null : _iniciarSesion,
                    child: _cargando
                        ? const CircularProgressIndicator()
                        : const Text('Ingresar'),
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


class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final _formKey = GlobalKey<FormState>();

  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String _rol = 'Productor';
  bool _cargando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _registrarUsuario() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _cargando = true;
    });

    try {
      final respuesta = await Supabase.instance.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        data: {
          'full_name': _nombreController.text.trim(),
          'role': _rol.toLowerCase(),
        },
      );

      if (!mounted) return;

      if (respuesta.user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Registro exitoso. Revisa tu correo si se solicita confirmación.',
            ),
          ),
        );
      }
    } on AuthException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error de registro: ${error.message}')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error inesperado: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text('Crear cuenta'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Icon(
                  Icons.person_add,
                  size: 75,
                  color: Color(0xFF2E7D32),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Regístrate en Directo del Campo',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),

                TextFormField(
                  controller: _nombreController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa tu nombre';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa tu correo';
                    }
                    if (!value.contains('@') || !value.contains('.')) {
                      return 'Ingresa un correo válido';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                DropdownButtonFormField<String>(
                  initialValue: _rol,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de usuario',
                    prefixIcon: Icon(Icons.badge),
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Productor',
                      child: Text('Productor'),
                    ),
                    DropdownMenuItem(
                      value: 'Comprador',
                      child: Text('Comprador'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _rol = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 18),

                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa una contraseña';
                    }
                    if (value.length < 8) {
                      return 'Debe tener al menos 8 caracteres';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _cargando ? null : _registrarUsuario,
                    child: _cargando
                        ? const CircularProgressIndicator()
                        : const Text('Crear cuenta'),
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

class DashboardPage extends StatelessWidget {
  final String fullName;
  final String role;

  const DashboardPage({
    super.key,
    required this.fullName,
    required this.role,
  });

  Future<void> _cerrarSesion(BuildContext context) async {
    try {
      await Supabase.instance.client.auth.signOut();

      if (!context.mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const InicioPage(),
        ),
        (route) => false,
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cerrar sesión: $error'),
        ),
      );
    }
  }

  void _mostrarPendiente(BuildContext context, String modulo) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$modulo estará disponible en el siguiente módulo.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esProductor = role == 'productor';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),

      appBar: AppBar(
        title: const Text('Directo del Campo'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => _cerrarSesion(context),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.agriculture,
              size: 65,
              color: Color(0xFF2E7D32),
            ),

            const SizedBox(height: 15),

            Text(
              '¡Bienvenido, $fullName!',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              esProductor
                  ? 'Panel de Productor'
                  : 'Panel de Comprador',
              style: const TextStyle(
                fontSize: 18,
                color: Color(0xFF2E7D32),
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              '¿Qué deseas hacer?',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            if (esProductor) ...[
              _crearOpcion(
                context,
                icono: Icons.add_box,
                titulo: 'Publicar producto',
                descripcion: 'Ofrece tus productos agrícolas.',
                modulo: 'Publicar producto',
              ),

              _crearOpcion(
                context,
                icono: Icons.inventory,
                titulo: 'Mis productos',
                descripcion: 'Consulta tus productos publicados.',
                modulo: 'Mis productos',
              ),

              _crearOpcion(
                context,
                icono: Icons.assignment,
                titulo: 'Solicitudes de pedidos',
                descripcion: 'Revisa las solicitudes de los compradores.',
                modulo: 'Solicitudes de pedidos',
              ),
            ] else ...[
              _crearOpcion(
                context,
                icono: Icons.store,
                titulo: 'Consultar productos',
                descripcion: 'Explora los productos agrícolas disponibles.',
                modulo: 'Consultar productos',
              ),

              _crearOpcion(
                context,
                icono: Icons.shopping_cart,
                titulo: 'Mis pedidos',
                descripcion: 'Consulta el estado de tus solicitudes.',
                modulo: 'Mis pedidos',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _crearOpcion(
    BuildContext context, {
    required IconData icono,
    required String titulo,
    required String descripcion,
    required String modulo,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),

        leading: Icon(
          icono,
          color: const Color(0xFF2E7D32),
          size: 35,
        ),

        title: Text(
          titulo,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(descripcion),
        ),

        trailing: const Icon(Icons.arrow_forward_ios),


onTap: () {
  Widget? pagina;

  switch (modulo) {
    case 'Publicar producto':
      pagina = const PublicarProductoPage();
      break;

    case 'Mis productos':
      pagina = const MisProductosPage();
      break;

    case 'Consultar productos':
      pagina = const CatalogoProductosPage();
      break;

    case 'Mis pedidos':
      pagina = const MisPedidosPage();
      break;

    case 'Solicitudes de pedidos':
      pagina = const SolicitudesPedidosPage();
      break;
  }

  if (pagina != null) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => pagina!),
    );
  } else {
    _mostrarPendiente(context, modulo);
  }
},

      ),
    );
  }
}


class PublicarProductoPage extends StatefulWidget {
  const PublicarProductoPage({super.key});

  @override
  State<PublicarProductoPage> createState() =>
      _PublicarProductoPageState();
}

class _PublicarProductoPageState extends State<PublicarProductoPage> {
  final _formKey = GlobalKey<FormState>();

  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _precioController = TextEditingController();
  final _cantidadController = TextEditingController();

  String _unidad = 'Kilogramo (kg)';
  bool _cargando = false;

  final List<String> _unidades = [
    'Kilogramo (kg)',
    'Arroba',
    'Bulto',
    'Unidad',
    'Tonelada',
    'Litro',
  ];

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _precioController.dispose();
    _cantidadController.dispose();
    super.dispose();
  }

  Future<void> _guardarProducto() async {
    if (!_formKey.currentState!.validate()) return;

    final usuario = Supabase.instance.client.auth.currentUser;

    if (usuario == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes iniciar sesión para publicar.'),
        ),
      );
      return;
    }

    setState(() => _cargando = true);

    try {
      await Supabase.instance.client.from('products').insert({
        'producer_id': usuario.id,
        'name': _nombreController.text.trim(),
        'description': _descripcionController.text.trim(),
        'price': double.parse(
          _precioController.text.trim().replaceAll(',', '.'),
        ),
        'quantity': double.parse(
          _cantidadController.text.trim().replaceAll(',', '.'),
        ),
        'unit': _unidad,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Producto publicado correctamente!'),
        ),
      );

      Navigator.pop(context);
    } on PostgrestException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar el producto: ${error.message}'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ocurrió un error: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  String? _validarNumero(String? value, String campo) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingresa $campo';
    }

    final numero = double.tryParse(value.trim().replaceAll(',', '.'));

    if (numero == null || !numero.isFinite || numero <= 0) {
      return 'Ingresa un valor numérico mayor que cero';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    const verde = Color(0xFF2E7D32);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text('Publicar producto'),
        backgroundColor: verde,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.agriculture,
                size: 65,
                color: verde,
              ),
              const SizedBox(height: 12),
              const Text(
                'Registra tu producto agrícola',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),

              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del producto',
                  prefixIcon: Icon(Icons.eco),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa el nombre del producto';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descripcionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _precioController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Precio por unidad (COP)',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _validarNumero(value, 'el precio'),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _cantidadController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Cantidad disponible',
                  prefixIcon: Icon(Icons.inventory_2),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _validarNumero(value, 'la cantidad'),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _unidad,
                decoration: const InputDecoration(
                  labelText: 'Unidad de medida',
                  prefixIcon: Icon(Icons.scale),
                  border: OutlineInputBorder(),
                ),
                items: _unidades.map((unidad) {
                  return DropdownMenuItem(
                    value: unidad,
                    child: Text(unidad),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _unidad = value);
                  }
                },
              ),
              const SizedBox(height: 25),

              ElevatedButton.icon(
                onPressed: _cargando ? null : _guardarProducto,
                icon: _cargando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.publish),
                label: Text(
                  _cargando ? 'Guardando...' : 'Publicar producto',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: verde,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class MisProductosPage extends StatefulWidget {
  const MisProductosPage({super.key});

  @override
  State<MisProductosPage> createState() => _MisProductosPageState();
}

class _MisProductosPageState extends State<MisProductosPage> {
  late Future<List<Map<String, dynamic>>> _productosFuture;

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  void _cargarProductos() {
    final usuario = Supabase.instance.client.auth.currentUser;

    if (usuario == null) {
      _productosFuture = Future.value([]);
      return;
    }

    _productosFuture = Supabase.instance.client
        .from('products')
        .select()
        .eq('producer_id', usuario.id)
        .order('created_at', ascending: false);
  }

  Future<void> _actualizarProductos() async {
    setState(() {
      _cargarProductos();
    });
    await _productosFuture;
  }

  @override
  Widget build(BuildContext context) {
    const verde = Color(0xFF2E7D32);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text('Mis productos'),
        backgroundColor: verde,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _productosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No se pudieron cargar los productos:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final productos = snapshot.data ?? [];

          if (productos.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 75,
                      color: verde,
                    ),
                    SizedBox(height: 15),
                    Text(
                      'Todavía no has publicado productos.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Cuando publiques uno, aparecerá aquí.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _actualizarProductos,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: productos.length,
              itemBuilder: (context, index) {
                final producto = productos[index];

                final nombre = producto['name'] ?? 'Sin nombre';
                final descripcion = producto['description'] ?? '';
                final precio = producto['price'];
                final cantidad = producto['quantity'];
                final unidad = producto['unit'] ?? '';
                final disponible = producto['is_available'] == true;

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.eco,
                              color: verde,
                              size: 30,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                nombre.toString(),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (descripcion.toString().isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(descripcion.toString()),
                        ],
                        const SizedBox(height: 12),
                        Text(
                          'Precio: \$${precio ?? 0} COP',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text('Cantidad: $cantidad $unidad'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              disponible
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              color: disponible
                                  ? Colors.green
                                  : Colors.red,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              disponible ? 'Disponible' : 'No disponible',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}


class CatalogoProductosPage extends StatefulWidget {
  const CatalogoProductosPage({super.key});

  @override
  State<CatalogoProductosPage> createState() =>
      _CatalogoProductosPageState();
}

class _CatalogoProductosPageState extends State<CatalogoProductosPage> {
  late Future<List<Map<String, dynamic>>> _productosFuture;

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  void _cargarProductos() {
    _productosFuture = Supabase.instance.client
        .from('products')
        .select()
        .eq('is_available', true)
        .order('created_at', ascending: false);
  }

  Future<void> _solicitarProducto(
    Map<String, dynamic> producto,
  ) async {
    final usuario = Supabase.instance.client.auth.currentUser;

    if (usuario == null) return;

    final controlador = TextEditingController();

    final textoCantidad = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Solicitar ${producto['name']}'),
        content: TextField(
          controller: controlador,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
          decoration: InputDecoration(
            labelText: 'Cantidad (${producto['unit']})',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              controlador.text,
            ),
            child: const Text('Enviar solicitud'),
          ),
        ],
      ),
    );

    controlador.dispose();

    if (textoCantidad == null || !mounted) return;

    final cantidad = double.tryParse(
      textoCantidad.trim().replaceAll(',', '.'),
    );

    if (cantidad == null || !cantidad.isFinite || cantidad <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa una cantidad válida.')),
      );
      return;
    }

    try {
      await Supabase.instance.client.from('order_requests').insert({
        'product_id': producto['id'],
        'buyer_id': usuario.id,
        'quantity': cantidad,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Solicitud enviada correctamente.'),
        ),
      );
    } on PostgrestException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo solicitar: ${error.message}')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $error')),
      );
    }
  }

  Future<void> _actualizar() async {
    setState(_cargarProductos);
    await _productosFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text('Catálogo de productos'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _productosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error al cargar productos: ${snapshot.error}'),
            );
          }

          final productos = snapshot.data ?? [];

          if (productos.isEmpty) {
            return const Center(
              child: Text('Todavía no hay productos disponibles.'),
            );
          }

          return RefreshIndicator(
            onRefresh: _actualizar,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: productos.length,
              itemBuilder: (context, index) {
                final producto = productos[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          producto['name'].toString(),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          producto['description']?.toString() ?? '',
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Precio: \$${producto['price']} COP',
                        ),
                        Text(
                          'Disponible: ${producto['quantity']} '
                          '${producto['unit']}',
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                _solicitarProducto(producto),
                            icon: const Icon(Icons.shopping_cart),
                            label: const Text('Solicitar producto'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2E7D32),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class SolicitudesPedidosPage extends StatefulWidget {
  const SolicitudesPedidosPage({super.key});

  @override
  State<SolicitudesPedidosPage> createState() =>
      _SolicitudesPedidosPageState();
}

class _SolicitudesPedidosPageState
    extends State<SolicitudesPedidosPage> {
  late Future<List<Map<String, dynamic>>> _solicitudesFuture;

  @override
  void initState() {
    super.initState();
    _cargarSolicitudes();
  }

  void _cargarSolicitudes() {
    _solicitudesFuture = Supabase.instance.client
        .from('order_requests')
        .select('id, buyer_id, quantity, status, created_at, products(name, unit)')
        .order('created_at', ascending: false);
  }

  Future<void> _responderPedido(
    String id,
    String estado,
  ) async {
    try {
      await Supabase.instance.client
          .from('order_requests')
          .update({'status': estado})
          .eq('id', id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            estado == 'aceptado'
                ? 'Pedido aceptado correctamente.'
                : 'Pedido rechazado correctamente.',
          ),
        ),
      );

      setState(_cargarSolicitudes);
    } on PostgrestException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${error.message}')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text('Solicitudes de pedidos'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _solicitudesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error al cargar solicitudes: ${snapshot.error}'),
            );
          }

          final solicitudes = snapshot.data ?? [];

          if (solicitudes.isEmpty) {
            return const Center(
              child: Text('No tienes solicitudes de pedidos.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: solicitudes.length,
            itemBuilder: (context, index) {
              final pedido = solicitudes[index];
              final producto =
                  pedido['products'] as Map<String, dynamic>? ?? {};

              final estado = pedido['status'].toString();
              final pendiente = estado == 'pendiente';

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        producto['name']?.toString() ?? 'Producto',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Cantidad solicitada: ${pedido['quantity']} '
                          '${producto['unit'] ?? ''}'),
                      Text(
                        'Comprador: ${pedido['buyer_id']}',
                      ),
                      Text('Estado: ${estado.toUpperCase()}'),
                      if (pendiente) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _responderPedido(
                                  pedido['id'].toString(),
                                  'aceptado',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2E7D32),
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Aceptar'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _responderPedido(
                                  pedido['id'].toString(),
                                  'rechazado',
                                ),
                                child: const Text('Rechazar'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class MisPedidosPage extends StatefulWidget {
  const MisPedidosPage({super.key});

  @override
  State<MisPedidosPage> createState() => _MisPedidosPageState();
}

class _MisPedidosPageState extends State<MisPedidosPage> {
  late Future<List<Map<String, dynamic>>> _pedidosFuture;

  @override
  void initState() {
    super.initState();
    _cargarPedidos();
  }

  void _cargarPedidos() {
    final usuario = Supabase.instance.client.auth.currentUser;

    if (usuario == null) {
      _pedidosFuture = Future.value([]);
      return;
    }

    _pedidosFuture = Supabase.instance.client
        .from('order_requests')
        .select('id, quantity, status, created_at, products(name, unit, price)')
        .eq('buyer_id', usuario.id)
        .order('created_at', ascending: false);
  }

  Future<void> _actualizarPedidos() async {
    setState(_cargarPedidos);
    await _pedidosFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text('Mis pedidos'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _pedidosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error al consultar pedidos: ${snapshot.error}'),
            );
          }

          final pedidos = snapshot.data ?? [];

          if (pedidos.isEmpty) {
            return const Center(
              child: Text('Todavía no has realizado pedidos.'),
            );
          }

          return RefreshIndicator(
            onRefresh: _actualizarPedidos,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pedidos.length,
              itemBuilder: (context, index) {
                final pedido = pedidos[index];
                final producto =
                    pedido['products'] as Map<String, dynamic>? ?? {};

                final estado = pedido['status'].toString();

                final Color colorEstado = switch (estado) {
                  'aceptado' => Colors.green,
                  'rechazado' => Colors.red,
                  _ => Colors.orange,
                };

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          producto['name']?.toString() ?? 'Producto',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Cantidad solicitada: ${pedido['quantity']} '
                          '${producto['unit'] ?? ''}',
                        ),
                        Text('Precio registrado: \$${producto['price']} COP'),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Text(
                              'Estado: ',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              estado.toUpperCase(),
                              style: TextStyle(
                                color: colorEstado,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
