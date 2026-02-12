import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import '../api_service.dart';
import '../models.dart';

class StudentFormScreen extends StatefulWidget {
  final Student? student;

  const StudentFormScreen({super.key, this.student});

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _studentCodeController = TextEditingController();
  final _phoneController = TextEditingController();
  final _careerController = TextEditingController();
  final _semesterController = TextEditingController();
  File? _imageFile;
  String? _imageWebPath;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.student != null) {
      _firstNameController.text = widget.student!.firstName;
      _lastNameController.text = widget.student!.lastName;
      _emailController.text = widget.student!.email;
      _studentCodeController.text = widget.student!.studentCode;
      _phoneController.text = widget.student!.phone ?? '';
      _careerController.text = widget.student!.career ?? '';
      _semesterController.text = widget.student!.semester?.toString() ?? '';
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        if (kIsWeb) {
          _imageWebPath = pickedFile.path;
        } else {
          _imageFile = File(pickedFile.path);
        }
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final student = Student(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        studentCode: _studentCodeController.text.trim(),
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        career: _careerController.text.trim().isEmpty
            ? null
            : _careerController.text.trim(),
        semester: _semesterController.text.trim().isEmpty
            ? null
            : int.tryParse(_semesterController.text.trim()),
      );

      if (widget.student == null) {
        if (kIsWeb) {
          await ApiService.createStudent(student, null);
        } else {
          await ApiService.createStudent(student, _imageFile);
        }
      } else {
        if (kIsWeb) {
          await ApiService.updateStudent(widget.student!.id!, student, null);
        } else {
          await ApiService.updateStudent(
              widget.student!.id!, student, _imageFile);
        }
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.student == null
                ? 'Estudiante creado'
                : 'Estudiante actualizado'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildImagePreview() {
    if (_imageFile == null &&
        _imageWebPath == null &&
        widget.student?.imageUrl != null) {
      return ClipOval(
        child: Image.network(
          '${widget.student!.imageUrl}',
          width: 120,
          height: 120,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.person, size: 60),
        ),
      );
    }

    if (kIsWeb && _imageWebPath != null) {
      return ClipOval(
        child: Image.network(
          _imageWebPath!,
          width: 120,
          height: 120,
          fit: BoxFit.cover,
        ),
      );
    } else if (_imageFile != null) {
      return ClipOval(
        child: Image.file(
          _imageFile!,
          width: 120,
          height: 120,
          fit: BoxFit.cover,
        ),
      );
    }

    return const Icon(Icons.add_a_photo, size: 50);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.student == null ? 'Nuevo Estudiante' : 'Editar Estudiante'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: GestureDetector(
                onTap: kIsWeb ? null : _pickImage,
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey[200],
                  child: _buildImagePreview(),
                ),
              ),
            ),
            if (kIsWeb)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Center(
                  child: Text(
                    'Subida de fotos no disponible en web',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ),
              )
            else
              TextButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.image),
                label: const Text('Cambiar foto'),
              ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _firstNameController,
              decoration: const InputDecoration(
                labelText: 'Nombre *',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Campo requerido' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _lastNameController,
              decoration: const InputDecoration(
                labelText: 'Apellido *',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Campo requerido' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email *',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
                  v == null || v.trim().isEmpty || !v.contains('@')
                      ? 'Email inválido'
                      : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _studentCodeController,
              decoration: const InputDecoration(
                labelText: 'Código *',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Campo requerido' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Teléfono',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _careerController,
              decoration: const InputDecoration(
                labelText: 'Carrera',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _semesterController,
              decoration: const InputDecoration(
                labelText: 'Semestre',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _loading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(widget.student == null
                        ? 'Crear Estudiante'
                        : 'Actualizar Estudiante'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _studentCodeController.dispose();
    _phoneController.dispose();
    _careerController.dispose();
    _semesterController.dispose();
    super.dispose();
  }
}
