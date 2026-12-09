import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'tela_detalhes.dart';
import 'admin.dart';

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

class TelaInicial extends StatefulWidget {
  const TelaInicial({super.key});

  @override
  State<TelaInicial> createState() => _TelaInicialState();
}

class _TelaInicialState extends State<TelaInicial> {
  final List<Map<String, dynamic>> pets = [
    {'nome': 'Rex', 'especie': 'Cachorro', 'idade': '2 anos', 'emoji': '🐶', 'descricao': 'Um cachorro muito carinhoso.'},
    {'nome': 'Luna', 'especie': 'Gato', 'idade': '1 ano', 'emoji': '🐱', 'descricao': 'Uma gatinha dócil.'},
    {'nome': 'Bidu', 'especie': 'Cachorro', 'idade': '3 anos', 'emoji': '🐕', 'descricao': 'Um amigo brincalhão.'},
    {'nome': 'Mel', 'especie': 'Cachorro', 'idade': '4 meses', 'emoji': '🐕', 'descricao': 'Uma filhote muito alegre.'},
    {'nome': 'Mimi', 'especie': 'Gato', 'idade': '6 meses', 'emoji': '🐱', 'descricao': 'Uma gatinha carinhosa.'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FC),
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        title: const Text('Pets para Adoção'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Admin(
                    onPetCadastrado: (pet) {
                      setState(() {
                        pets.add(pet);
                      });
                    },
                  ),
                ),
              );
            },
            child: const Text(
              'Área Administrativa',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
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
          ...pets.map((pet) {
            return petCard(
              context,
              pet['nome'] as String,
              pet['especie'] as String,
              pet['idade'] as String,
              pet['descricao'] as String? ?? '',
              pet['emoji'] as String,
              pet['imagem'] as Uint8List?,
            );
          }),
        ],
      ),
    );
  }

  Widget petCard(
    BuildContext context,
    String nome,
    String especie,
    String idade,
    String descricao,
    String emoji,
    Uint8List? imagemBytes,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          radius: 35,
          backgroundColor: Colors.deepPurple.shade50,
          backgroundImage: imagemBytes != null
              ? MemoryImage(imagemBytes)
              : null,
          child: imagemBytes == null
              ? Text(
                  emoji,
                  style: const TextStyle(fontSize: 30),
                )
              : null,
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
                  imagemBytes: imagemBytes,
                  descricao: descricao,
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
        
        
        
        
        
        
        
        
        
      
      
