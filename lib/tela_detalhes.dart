import 'package:flutter/material.dart';

class TelaDetalhes extends StatelessWidget {
  final String nome;
  final String especie;
  final String idade;
  final String emoji;

  const TelaDetalhes({
    super.key,
    required this.nome,
    required this.especie,
    required this.idade,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do Pet'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF8F5FC),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(20),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 65,
                  backgroundColor: Colors.deepPurple.shade50,
                  child: Text(
                    emoji,
                    style: const TextStyle(fontSize: 65),
                  ),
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
                Text(
                  especie,
                  style: const TextStyle(fontSize: 18),
                ),
                Text(
                  idade,
                  style: const TextStyle(fontSize: 18),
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
    );
  }
}