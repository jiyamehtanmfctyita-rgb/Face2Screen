import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../providers/auth_provider.dart';
import '../../providers/portfolio_provider.dart';
import '../../models/project_model.dart';
import '../../utils/theme.dart';

class AddProjectScreen extends StatefulWidget {
  const AddProjectScreen({super.key});

  @override
  State<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _roleController = TextEditingController();
  final TextEditingController _directorController = TextEditingController();
  final TextEditingController _productionHouseController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _skillsController = TextEditingController();
  
  // State variables
  String? _selectedType;
  XFile? _imageFile;
  bool _uploadingImage = false;
  final List<String> _projectTypes = [
    'Movie',
    'Web Series',
    'Short Film',
    'TV Show',
    'Theatre',
    'Advertisement'
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _roleController.dispose();
    _directorController.dispose();
    _productionHouseController.dispose();
    _yearController.dispose();
    _descriptionController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image != null) {
      setState(() => _imageFile = image);
    }
  }

  Future<String?> _uploadProjectImage(String userId) async {
    if (_imageFile == null || userId.isEmpty) return null;
    
    setState(() => _uploadingImage = true);
    try {
      final fileName = 'project_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = FirebaseStorage.instance.ref().child('projects').child(userId).child(fileName);
      
      await ref.putData(await _imageFile!.readAsBytes());
      final url = await ref.getDownloadURL();
      return url;
    } catch (e) {
      debugPrint("Error uploading project image: $e");
      return null;
    } finally {
      setState(() => _uploadingImage = false);
    }
  }

  Future<void> _saveProject() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedType == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a project type')));
        return;
      }

      final user = context.read<AuthProvider>().user;
      if (user == null) return;

      final imageUrl = await _uploadProjectImage(user.uid);

      final project = Project(
        title: _titleController.text.trim(),
        type: _selectedType!,
        role: _roleController.text.trim(),
        director: _directorController.text.trim(),
        productionHouse: _productionHouseController.text.trim().isEmpty ? null : _productionHouseController.text.trim(),
        year: _yearController.text.trim(),
        description: _descriptionController.text.trim(),
        skills: _skillsController.text.split(',').map((e) => e.trim()).toList(),
        mediaUrl: imageUrl, // Save image URL in mediaUrl for now or add a new field
      );

      try {
        await context.read<PortfolioProvider>().addProject(user.uid, project);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Experience posted successfully'), backgroundColor: Colors.green));
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<PortfolioProvider>().isLoading || _uploadingImage;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Add Professional Experience'),
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 800),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Image Picker Section
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            height: 200,
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(20),
                              image: _imageFile != null 
                                ? DecorationImage(image: FileImage(File(_imageFile!.path)), fit: BoxFit.cover)
                                : null,
                              border: Border.all(color: Colors.grey[200]!),
                            ),
                            child: _imageFile == null
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add_photo_alternate_outlined, size: 48, color: Colors.grey[400]),
                                      const SizedBox(height: 12),
                                      Text("Tap to add project card image", style: TextStyle(color: Colors.grey[500])),
                                    ],
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        _buildLabel("Project Name *"),
                        TextFormField(
                          controller: _titleController,
                          decoration: _inputDecoration('e.g. The Grand Escape'),
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 20),

                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel("Project Type *"),
                                  DropdownButtonFormField<String>(
                                    value: _selectedType,
                                    decoration: _inputDecoration('Select Type'),
                                    items: _projectTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                                    onChanged: (v) => setState(() => _selectedType = v),
                                    validator: (v) => v == null ? 'Required' : null,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 1,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabel("Year *"),
                                  TextFormField(
                                    controller: _yearController,
                                    keyboardType: TextInputType.number,
                                    decoration: _inputDecoration('YYYY'),
                                    validator: (v) => v!.isEmpty ? 'Required' : null,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        _buildLabel("Role Played *"),
                        TextFormField(
                          controller: _roleController,
                          decoration: _inputDecoration('e.g. Lead Antagonist'),
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 20),

                        _buildLabel("Director"),
                        TextFormField(
                          controller: _directorController,
                          decoration: _inputDecoration('Director Name'),
                        ),
                        const SizedBox(height: 20),

                        _buildLabel("Description"),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          decoration: _inputDecoration('Tell recruiters about your role...'),
                        ),
                        const SizedBox(height: 32),

                        ElevatedButton(
                          onPressed: _saveProject,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            backgroundColor: const Color(0xFF1B4965),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text("Post to Portfolio", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.grey[50],
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}
