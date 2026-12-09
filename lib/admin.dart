import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class Admin extends StatefulWidget {
  final Function(Map<String, dynamic>) onPetCadastrado;

  const Admin({
    super.key,
    required this.onPetCadastrado,
  });

  @override
  State<Admin> createState() => _AdminState();
}

class _AdminState extends State<Admin> {
  final TextEditingController nomeController = TextEditingController();
  final TextEditingController idadeController = TextEditingController();
  final TextEditingController descricaoController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  Uint8List? imagemBytes;
  String especie = 'Cachorro';

  Future<void> selecionarImagem() async {
    final XFile? imagem = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (imagem != null) {
      final bytes = await imagem.readAsBytes();

      setState(() {
        imagemBytes = bytes;
      });
    }
  }

  void cadastrarPet() {
    if (nomeController.text.trim().isEmpty ||
        idadeController.text.trim().isEmpty ||
        descricaoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha todos os campos!'),
        ),
      );
      return;
    }

    widget.onPetCadastrado({
      'nome': nomeController.text.trim(),
      'especie': especie,
      'idade': idadeController.text.trim(),
      'descricao': descricaoController.text.trim(),
      'emoji': especie == 'Gato' ? '🐱' : '🐶',
      'imagem': imagemBytes,
    });

    nomeController.clear();
    idadeController.clear();
    descricaoController.clear();

    setState(() {
      imagemBytes = null;
      especie = 'Cachorro';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pet cadastrado com sucesso!'),
      ),
    );
  }

  @override
  void dispose() {
    nomeController.dispose();
    idadeController.dispose();
    descricaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Área Administrativa'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Cadastro de Pets',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: nomeController,
              decoration: const InputDecoration(
                labelText: 'Nome do pet',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: especie,
              decoration: const InputDecoration(
                labelText: 'Espécie',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Cachorro',
                  child: Text('Cachorro'),
                ),
                DropdownMenuItem(
                  value: 'Gato',
                  child: Text('Gato'),
                ),
              ],
              onChanged: (valor) {
                setState(() {
                  especie = valor!;
                });
              },
            ),
            const SizedBox(height: 12),

            TextField(
              controller: idadeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Idade',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: descricaoController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Descrição do pet',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: selecionarImagem,
              icon: const Icon(Icons.image),
              label: const Text('Escolher foto do pet'),
            ),

            if (imagemBytes != null) ...[
              const SizedBox(height: 12),
              Image.memory(
                imagemBytes!,
                height: 180,
                fit: BoxFit.contain,
              ),
            ],

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: cadastrarPet,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
              child: const Text('Cadastrar Pet'),
            ),
          ],
        ),
      ),
    );
  }
}