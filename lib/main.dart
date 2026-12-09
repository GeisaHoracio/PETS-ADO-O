import 'package:flutter/material.dart';
import 'tela_detalhes.dart';

void main() {
  runApp(const PetsApp());
}

class PetsApp extends StatelessWidget {
  const PetsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pets para Adoção',
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const TelaInicial(),
    );
  }
}

class TelaInicial extends StatelessWidget {
  const TelaInicial({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FC),
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        title: const Text('Pets para Adoção'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Encontre seu novo melhor amigo!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Conheça os animais que estão esperando por um lar.',
            style: TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 24),
          const Text(
            'Pets disponíveis',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          petCard(context, 'Rex', 'Cachorro', '2 anos', '🐶'),
          petCard(context, 'Luna', 'Gato', '1 ano', '🐱'),
          petCard(context, 'Bidu', 'Cachorro', '3 anos', '🐕'),
          petCard(context, 'Mel', 'Cachorro', '4 meses', '🐕'),
          petCard(context, 'Mimi', 'Gato', '6 meses', '🐱'),
        ],
      ),
    );
  }

  Widget petCard(
    BuildContext context,
    String nome,
    String especie,
    String idade,
    String emoji,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          radius: 30,
          backgroundColor: Colors.deepPurple.shade50,
          child: Text(
            emoji,
            style: const TextStyle(fontSize: 30),
          ),
        ),
        title: Text(
          nome,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        subtitle: Text('$especie • $idade'),
        trailing: TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TelaDetalhes(
                  nome: nome,
                  especie: especie,
                  idade: idade,
                  emoji: emoji,
                ),
              ),
            );
          },
          child: const Text('Ver detalhes'),
        ),
      ),
    );
  }
}
        
        
        
        
        
        
        
        
        
        
        
      
      
