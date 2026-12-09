import 'dart:typed_data';
import 'package:flutter/material.dart';

class TelaDetalhes extends StatelessWidget {
  final String nome;
  final String especie;
  final String idade;
  final String emoji;
  final Uint8List? imagemBytes;
  final String? imagemUrl;
  final String descricao;

  const TelaDetalhes({
    super.key,
    required this.nome,
    required this.especie,
    required this.idade,
    required this.emoji,
    this.imagemBytes,
    this.imagemUrl,
    required this.descricao,
  });

  @override
  Widget build(BuildContext context) {
    Widget imagem;

    if (imagemBytes != null) {
      imagem = Image.memory(
        imagemBytes!,
        width: 220,
        height: 220,
        fit: BoxFit.cover,
      );
    } else if (imagemUrl != null && imagemUrl!.isNotEmpty) {
      imagem = Image.network(
        imagemUrl!,
        width: 220,
        height: 220,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 220,
            height: 220,
            color: Colors.deepPurple.shade50,
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 65)),
            ),
          );
        },
      );
    } else {
      imagem = Container(
        width: 220,
        height: 220,
        color: Colors.deepPurple.shade50,
        child: Center(
          child: Text(emoji, style: const TextStyle(fontSize: 65)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do Pet'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF8F5FC),
      body: Center(
        child: SingleChildScrollView(
          child: Card(
            margin: const EdgeInsets.all(20),
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: imagem,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    nome,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(especie, style: const TextStyle(fontSize: 18)),
                  Text(idade, style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 20),
                  const Text(
                    'Sobre este pet:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    descricao,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Estou esperando por uma família cheia de amor!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Obrigado pelo interesse na adoção!',
                          ),
                        ),
                      );
                    },
                    child: const Text('Tenho interesse em adotar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}