import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});
  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();
  File? _imageFile;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) setState(() => _imageFile = File(pickedFile.path));
  }

  Future<void> _publishProduct() async {
    if (_imageFile == null || _nameController.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final supabase = Supabase.instance.client;
      // 1. Upload de l'image
      final fileName = DateTime.now().millisecondsSinceEpoch.toString();
      final path = 'public/$fileName.png';
      await supabase.storage.from('images_produits').upload(path, _imageFile!);

      // 2. Récupération de l'URL publique
      final imageUrl = supabase.storage.from('images_produits').getPublicUrl(path);

      // 3. Insertion en base de données
      await supabase.from('produits').insert({
        'nom': _nameController.text,
        'prix': double.parse(_priceController.text),
        'description': _descController.text,
        'image_url': imageUrl,
        'user_id': supabase.auth.currentUser!.id,
      });

      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur : $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Vendre un article")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 200, width: double.infinity,
                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(15)),
                child: _imageFile != null ? Image.file(_imageFile!, fit: BoxFit.cover) : const Icon(Icons.add_a_photo, size: 50),
              ),
            ),
            const SizedBox(height: 20),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Nom du produit")),
            TextField(controller: _priceController, decoration: const InputDecoration(labelText: "Prix (FCFA)"), keyboardType: TextInputType.number),
            TextField(controller: _descController, decoration: const InputDecoration(labelText: "Description"), maxLines: 3),
            const SizedBox(height: 30),
            _isLoading ? const CircularProgressIndicator() : ElevatedButton(
              onPressed: _publishProduct,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, minimumSize: const Size(double.infinity, 50)),
              child: const Text("PUBLIER L'ARTICLE", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}