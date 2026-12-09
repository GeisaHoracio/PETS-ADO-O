import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'tela_detalhes.dart';
import 'admin.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://eacwpfosspekndmvcrjn.supabase.co',
    publishableKey: 'sb_publishable_cuPpI6RdntQz6lcc_0LCxA_H3-msf5y',
  );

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
  final List<Map<String, dynamic>> pets = [];

  bool carregando = true;

  @override
  void initState() {
    super.initState();
    buscarPets();
  }

  Future<void> buscarPets() async {
    try {
      final dados = await Supabase.instance.client
          .from('Pets')
          .select();

      if (!mounted) return;

      setState(() {
        pets.clear();

        for (final pet in dados) {
          pets.add({
            'id': pet['id'],
            'nome': pet['nome'],
            'especie': pet['especie'],
            'idade': pet['idade'].toString(),
            'descricao': pet['descricao'],
            'emoji': pet['especie'] == 'Gato' ? '🐱' : '🐶',
            'imagem_url': pet['imagem_url'],
          });
        }

        carregando = false;
      });
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        carregando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao carregar pets: $erro'),
        ),
      );
    }
  }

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
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Admin(
                    onPetCadastrado: (pet) {},
                  ),
                ),
              );

              buscarPets();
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

          if (carregando)
            const Center(
              child: CircularProgressIndicator(),
            )
          else if (pets.isEmpty)
            const Text('Nenhum pet cadastrado ainda.')
          else
            ...pets.map((pet) {
              return petCard(
                context,
                pet['nome'] as String,
                pet['especie'] as String,
                pet['idade'] as String,
                pet['descricao'] as String? ?? '',
                pet['emoji'] as String,
                pet['imagem_url'] as String?,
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
    String? imagemUrl,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: ClipOval(
          child: SizedBox(
            width: 70,
            height: 70,
            child: imagemUrl != null && imagemUrl.isNotEmpty
                ? Image.network(
                    imagemUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, erro, stackTrace) {
                      return Container(
                        color: Colors.deepPurple.shade50,
                        alignment: Alignment.center,
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 30),
                        ),
                      );
                    },
                  )
                : Container(
                    color: Colors.deepPurple.shade50,
                    alignment: Alignment.center,
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 30),
                    ),
                  ),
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
                  imagemBytes: null,
                  imagemUrl: imagemUrl,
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