import 'package:flutter/material.dart';
import '../../domain/models/dog.dart';
import '../../application/use_cases/manage_dogs_use_case.dart';

class DogListScreen extends StatefulWidget {
  final ManageDogsUseCase useCase;

  const DogListScreen({super.key, required this.useCase});

  @override
  State<DogListScreen> createState() => _DogListScreenState();
}

class _DogListScreenState extends State<DogListScreen> {
  List<Dog> _dogs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshDogs();
  }

  Future<void> _refreshDogs() async {
    setState(() => _isLoading = true);
    try {
      final dogs = await widget.useCase.listDogs();
      setState(() {
        _dogs = dogs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Error de base de datos: $e');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E293B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0xFF334155)),
        ),
      ),
    );
  }

  Future<void> _showAddEditDialog([Dog? dog]) async {
    final isEditing = dog != null;
    final formKey = GlobalKey<FormState>();
    final idController = TextEditingController(text: isEditing ? dog.id.toString() : '');
    final nameController = TextEditingController(text: isEditing ? dog.name : '');
    final ageController = TextEditingController(text: isEditing ? dog.age.toString() : '');

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFF334155)),
          ),
          title: Text(
            isEditing ? 'Actualizar Registro' : 'Registrar Nuevo Perro',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: idController,
                    decoration: const InputDecoration(
                      labelText: 'ID (Único)',
                      prefixIcon: Icon(Icons.pin_outlined, size: 20),
                    ),
                    keyboardType: TextInputType.number,
                    enabled: !isEditing,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Ingrese el ID';
                      if (int.tryParse(val) == null) return 'El ID debe ser numérico';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre',
                      prefixIcon: Icon(Icons.abc, size: 20),
                    ),
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Ingrese el nombre';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: ageController,
                    decoration: const InputDecoration(
                      labelText: 'Edad (Años)',
                      prefixIcon: Icon(Icons.numbers_outlined, size: 20),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Ingrese la edad';
                      if (int.tryParse(val) == null) return 'La edad debe ser numérica';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: Color(0xFF94A3B8))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final newDog = Dog(
                    id: int.parse(idController.text),
                    name: nameController.text,
                    age: int.parse(ageController.text),
                  );

                  if (isEditing) {
                    await widget.useCase.editDog(newDog);
                    _showSnackBar('Registro de ${newDog.name} actualizado');
                  } else {
                    final exists = _dogs.any((d) => d.id == newDog.id);
                    if (exists) {
                      _showSnackBar('El ID ya se encuentra registrado');
                      return;
                    }
                    await widget.useCase.addDog(newDog);
                    _showSnackBar('Registro de ${newDog.name} insertado');
                  }
                  
                  if (context.mounted) Navigator.pop(context);
                  _refreshDogs();
                }
              },
              child: Text(isEditing ? 'Guardar Cambios' : 'Registrar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteDog(Dog dog) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Confirmar Eliminación'),
        content: Text('¿Está seguro que desea eliminar a ${dog.name} de la base de datos?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar', style: TextStyle(color: Color(0xFF94A3B8))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await widget.useCase.removeDog(dog.id);
      _showSnackBar('${dog.name} eliminado de la base de datos');
      _refreshDogs();
    }
  }

  Future<void> _runLabDemo() async {
    setState(() => _isLoading = true);
    try {
      var fido = const Dog(id: 99, name: 'Fido (Lab)', age: 35);
      await widget.useCase.addDog(fido);
      await _refreshDogs();
      _showSnackBar('Consola: Fido (35) insertado');
      
      await Future.delayed(const Duration(seconds: 2));
      fido = Dog(id: 99, name: 'Fido (Lab)', age: fido.age + 7);
      await widget.useCase.editDog(fido);
      await _refreshDogs();
      _showSnackBar('Consola: Edad de Fido actualizada a 42');

      await Future.delayed(const Duration(seconds: 2));
      await widget.useCase.removeDog(fido.id);
      await _refreshDogs();
      _showSnackBar('Consola: Fido eliminado de la BD');
    } catch (e) {
      _showSnackBar('Error en flujo de prueba: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalDogs = _dogs.length;
    final avgAge = widget.useCase.calculateAverageAge(_dogs);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mantenimiento de Canes', style: TextStyle(fontWeight: FontWeight.w500)),
        centerTitle: true,
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFF1E293B), height: 1),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_outlined),
            onPressed: _refreshDogs,
            tooltip: 'Sincronizar base de datos',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Panel de estadísticas minimalista
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('Canes Registrados', totalDogs.toString()),
                  Container(width: 1, height: 35, color: const Color(0xFF334155)),
                  _buildStatItem('Edad Promedio', '${avgAge.toStringAsFixed(1)} años'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            
            // Subcabecera
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Registros locales (SQLite)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF94A3B8)),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.science_outlined, size: 16),
                  label: const Text('Flujo de Prueba'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF94A3B8),
                    side: const BorderSide(color: Color(0xFF334155)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  onPressed: _runLabDemo,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Lista de perros
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _dogs.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          itemCount: _dogs.length,
                          itemBuilder: (context, idx) {
                            final dog = _dogs[idx];
                            return _buildDogCard(dog);
                          },
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tooltip: 'Agregar Perro',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 48,
            color: const Color(0xFF475569).withOpacity(0.6),
          ),
          const SizedBox(height: 12),
          const Text(
            'Sin registros en base de datos',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF475569)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Presione el botón "+" para insertar un registro',
            style: TextStyle(color: Color(0xFF475569), fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildDogCard(Dog dog) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Icon(
            Icons.pets,
            color: Color(0xFF64748B),
            size: 20,
          ),
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dog.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      'Código: ${dog.id}',
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                    ),
                    const SizedBox(width: 12),
                    const Text('|', style: TextStyle(color: Color(0xFF334155), fontSize: 12)),
                    const SizedBox(width: 12),
                    Text(
                      'Edad: ${dog.age} años',
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Color(0xFF64748B), size: 20),
            onPressed: () => _showAddEditDialog(dog),
            tooltip: 'Editar registro',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444), size: 20),
            onPressed: () => _deleteDog(dog),
            tooltip: 'Eliminar registro',
          ),
        ],
      ),
    );
  }
}
