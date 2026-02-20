import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/post_service.dart';

class ActorPostScreen extends StatefulWidget {
  const ActorPostScreen({super.key});

  @override
  State<ActorPostScreen> createState() => _ActorPostScreenState();
}

class _ActorPostScreenState extends State<ActorPostScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _roleController = TextEditingController();
  final _directorController = TextEditingController();
  final _yearController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedType = 'Movie';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _titleController.dispose();
    _roleController.dispose();
    _directorController.dispose();
    _yearController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine screen size for responsiveness
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 600;

    return Container(
      width: double.infinity,
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 32.0),
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Card(
                  elevation: 6,
                  shadowColor: Colors.black.withOpacity(0.1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                        // Header Section
                        Text(
                          "Add Professional Experience",
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Add a project to your professional resume",
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).disabledColor,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Divider(color: Theme.of(context).dividerColor.withOpacity(0.1)),
                        const SizedBox(height: 24),

                        // Form Fields
                        _buildLabel(context, "Project Details"),
                        const SizedBox(height: 12),
                        _buildTextField(
                          context,
                          controller: _titleController,
                          label: "Project Title",
                          icon: Icons.movie_outlined,
                          placeholder: "e.g. Inception",
                          validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        _buildDropdownField(
                          context,
                          label: "Project Type",
                          icon: Icons.category_outlined,
                          items: ["Movie", "Web Series", "Ad", "Short Film", "Theatre"],
                        ),
                        const SizedBox(height: 24),

                        _buildLabel(context, "Role Info"),
                        const SizedBox(height: 12),
                        _buildTextField(
                          context,
                          controller: _roleController,
                          label: "Role / Character Name",
                          icon: Icons.person_outline,
                          placeholder: "e.g. Dom Cobb",
                          validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          context,
                          controller: _directorController,
                          label: "Director / Production House",
                          icon: Icons.business_outlined,
                          placeholder: "e.g. Christopher Nolan",
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          context,
                          controller: _yearController,
                          label: "Year",
                          icon: Icons.calendar_today_outlined,
                          placeholder: "e.g. 2024",
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 24),

                        _buildLabel(context, "About the Role"),
                        const SizedBox(height: 12),
                        _buildTextField(
                          context,
                          controller: _descriptionController,
                          label: "Role Description",
                          icon: Icons.description_outlined,
                          placeholder: "Briefly describe your responsibilities and experience...",
                          maxLines: 4,
                        ),
                        const SizedBox(height: 40),

                        // Action Buttons
                        isDesktop
                            ? Row(
                                children: [
                                  Expanded(child: _buildCancelButton(context)),
                                  const SizedBox(width: 16),
                                  Expanded(child: _buildPostButton(context)),
                                ],
                              )
                            : Column(
                                children: [
                                  _buildPostButton(context),
                                  const SizedBox(height: 12),
                                  _buildCancelButton(context),
                                ],
                              ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context, String text) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
        color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
      ),
    );
  }

  Widget _buildTextField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? placeholder,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: placeholder,
        hintStyle: TextStyle(color: Theme.of(context).disabledColor.withOpacity(0.5), fontSize: 14),
        prefixIcon: Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary.withOpacity(0.7)),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).dividerColor.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
        ),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.light 
            ? Colors.grey[50] 
            : Theme.of(context).cardColor.withOpacity(0.5),
      ),
    );
  }

  Widget _buildDropdownField(
    BuildContext context, {
    required String label,
    required IconData icon,
    required List<String> items,
  }) {
    return DropdownButtonFormField<String>(
      value: _selectedType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary.withOpacity(0.7)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).dividerColor.withOpacity(0.1)),
        ),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.light 
            ? Colors.grey[50] 
            : Theme.of(context).cardColor.withOpacity(0.5),
      ),
      items: items.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
      onChanged: (val) {
        if (val != null) {
          setState(() => _selectedType = val);
        }
      },
    );
  }

  Widget _buildPostButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : () async {
          if (!_formKey.currentState!.validate()) return;

          final user = context.read<AuthProvider>().user;
          if (user == null) return;

          setState(() => _isLoading = true);

          try {
            await PostService().createPost(
              actorId: user.uid,
              actorName: user.displayName.isNotEmpty ? user.displayName : user.email,
              projectTitle: _titleController.text.trim(),
              projectType: _selectedType,
              roleName: _roleController.text.trim(),
              director: _directorController.text.trim(),
              year: _yearController.text.trim(),
              description: _descriptionController.text.trim(),
            );

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Post Created Successfully!"),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pop(context);
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Failed to create post: $e"),
                  backgroundColor: Colors.red,
                ),
              );
            }
          } finally {
            if (mounted) {
              setState(() => _isLoading = false);
            }
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          foregroundColor: Colors.white,
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text("Post to Portfolio", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildCancelButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Theme.of(context).dividerColor),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
        ),
        child: const Text("Cancel", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
