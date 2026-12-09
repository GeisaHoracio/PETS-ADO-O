import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
  final supabase = Supabase.instance.client;
  final picker = ImagePicker();

  final emailController = TextEditingController();
  final senhaController = TextEditingController();
  final nomeController = TextEditingController();
  final idadeController = TextEditingController();
  final descricaoController = TextEditingController();

  List<Map<String, dynamic>> pets = [];

  Uint8List? imagemBytes;
  XFile? imagemSelecionada;
  String? imagemUrlAtual;
  Map<String, dynamic>? petEditando;

  String especie = 'Cachorro';

  bool logado = false;
  bool carregando = false;
  bool salvando = false;

  @override
  void initState() {
    super.initState();

    logado = supabase.auth.currentUser != null;

    if (logado) {
      carregarPets();
    }
  }

  void mensagem(String texto) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
    );
  }

  // LOGIN
  Future<void> entrar() async {
    if (emailController.text.trim().isEmpty ||
        senhaController.text.isEmpty) {
      mensagem('Informe o e-mail e a senha.');
      return;
    }

    setState(() => carregando = true);

    try {
      await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: senhaController.text,
      );

      if (!mounted) return;

      setState(() => logado = true);
      await carregarPets();
    } catch (erro) {
      mensagem('Erro ao entrar: $erro');
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  // SAIR
  Future<void> sair() async {
    await supabase.auth.signOut();

    if (!mounted) return;

    setState(() {
      logado = false;
      pets.clear();
    });

    limparFormulario();
  }

  // CARREGAR PETS
  Future<void> carregarPets() async {
    if (mounted) setState(() => carregando = true);

    try {
      final dados = await supabase
          .from('Pets')
          .select()
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        pets = List<Map<String, dynamic>>.from(dados);
      });
    } catch (erro) {
      mensagem('Erro ao carregar pets: $erro');
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  // ESCOLHER FOTO
  Future<void> selecionarImagem() async {
    final imagem = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (imagem == null) return;

    final bytes = await imagem.readAsBytes();

    if (!mounted) return;

    setState(() {
      imagemSelecionada = imagem;
      imagemBytes = bytes;
    });
  }

  // ENVIAR FOTO
  Future<String> enviarImagem() async {
    final extensao = imagemSelecionada!.name.contains('.')
        ? imagemSelecionada!.name.split('.').last
        : 'jpg';

    final nomeArquivo =
        '${DateTime.now().microsecondsSinceEpoch}.$extensao';

    final caminho = 'pets/$nomeArquivo';

    await supabase.storage.from('fotos-pets').uploadBinary(
      caminho,
      imagemBytes!,
      fileOptions: FileOptions(
        contentType: imagemSelecionada!.mimeType ?? 'image/jpeg',
      ),
    );

    return supabase.storage
        .from('fotos-pets')
        .getPublicUrl(caminho);
  }

  // LOCALIZAR FOTO NO STORAGE
  String? caminhoDaImagem(String? url) {
    if (url == null || url.isEmpty) return null;

    final segmentos = Uri.parse(url).pathSegments;
    final indice = segmentos.indexOf('fotos-pets');

    if (indice == -1 || indice + 1 >= segmentos.length) {
      return null;
    }

    return segmentos.skip(indice + 1).join('/');
  }

  // EXCLUIR FOTO DO STORAGE
  Future<void> excluirFoto(String? url) async {
    final caminho = caminhoDaImagem(url);

    if (caminho == null) return;

    try {
      await supabase.storage
          .from('fotos-pets')
          .remove([caminho]);
    } catch (_) {
      // Não interrompe a operação se a foto não puder ser removida.
    }
  }

  // CADASTRAR OU EDITAR PET
  Future<void> salvarPet() async {
    if (nomeController.text.trim().isEmpty ||
        idadeController.text.trim().isEmpty ||
        descricaoController.text.trim().isEmpty) {
      mensagem('Preencha todos os campos!');
      return;
    }

    setState(() => salvando = true);

    try {
      String? novaImagemUrl = imagemUrlAtual;

      if (imagemBytes != null && imagemSelecionada != null) {
        novaImagemUrl = await enviarImagem();
      }

      final dadosPet = {
        'nome': nomeController.text.trim(),
        'especie': especie,
        'idade': idadeController.text.trim(),
        'descricao': descricaoController.text.trim(),
        'imagem_url': novaImagemUrl,
      };

      if (petEditando == null) {
        final dados = await supabase
            .from('Pets')
            .insert(dadosPet)
            .select()
            .single();

        widget.onPetCadastrado(dados);

        mensagem('Pet cadastrado com sucesso!');
      } else {
        await supabase
            .from('Pets')
            .update(dadosPet)
            .eq('id', petEditando!['id']);

        if (novaImagemUrl != imagemUrlAtual) {
          await excluirFoto(imagemUrlAtual);
        }

        mensagem('Pet atualizado com sucesso!');
      }

      limparFormulario();
      await carregarPets();
    } catch (erro) {
      mensagem('Erro ao salvar pet: $erro');
    } finally {
      if (mounted) setState(() => salvando = false);
    }
  }

  // PREPARAR EDIÇÃO
  void editarPet(Map<String, dynamic> pet) {
    setState(() {
      petEditando = pet;

      nomeController.text = pet['nome'] ?? '';
      idadeController.text = pet['idade']?.toString() ?? '';
      descricaoController.text = pet['descricao'] ?? '';

      especie = pet['especie'] ?? 'Cachorro';
      imagemUrlAtual = pet['imagem_url'];

      imagemBytes = null;
      imagemSelecionada = null;
    });

    mensagem('Altere as informações e clique em Salvar.');
  }

  // EXCLUIR PET
  Future<void> excluirPet(Map<String, dynamic> pet) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir pet?'),
        content: Text(
          'Deseja realmente excluir ${pet['nome']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await supabase
          .from('Pets')
          .delete()
          .eq('id', pet['id']);

      await excluirFoto(pet['imagem_url']);

      if (petEditando?['id'] == pet['id']) {
        limparFormulario();
      }

      mensagem('Pet excluído com sucesso!');
      await carregarPets();
    } catch (erro) {
      mensagem('Erro ao excluir pet: $erro');
    }
  }

  // LIMPAR FORMULÁRIO
  void limparFormulario() {
    nomeController.clear();
    idadeController.clear();
    descricaoController.clear();

    setState(() {
      petEditando = null;
      imagemBytes = null;
      imagemSelecionada = null;
      imagemUrlAtual = null;
      especie = 'Cachorro';
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    senhaController.dispose();
    nomeController.dispose();
    idadeController.dispose();
    descricaoController.dispose();
    super.dispose();
  }

  // TELA DE LOGIN
  Widget telaLogin() {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FC),
      appBar: AppBar(
        title: const Text('Área Administrativa'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(
                Icons.lock,
                size: 75,
                color: Colors.deepPurple,
              ),
              const SizedBox(height: 20),
              const Text(
                'Login Administrativo',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: senhaController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Senha',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: carregando ? null : entrar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                  ),
                  child: Text(
                    carregando ? 'Entrando...' : 'Entrar',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // FORMULÁRIO DE CADASTRO E EDIÇÃO
  Widget formulario() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              petEditando == null ? 'Cadastro de Pets' : 'Editar Pet',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),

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
                if (valor != null) {
                  setState(() => especie = valor);
                }
              },
            ),
            const SizedBox(height: 12),

            TextField(
              controller: idadeController,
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
            const SizedBox(height: 14),

            OutlinedButton.icon(
              onPressed: salvando ? null : selecionarImagem,
              icon: const Icon(Icons.image),
              label: const Text('Escolher foto do pet'),
            ),

            if (imagemBytes != null) ...[
              const SizedBox(height: 12),
              Image.memory(
                imagemBytes!,
                height: 170,
                fit: BoxFit.contain,
              ),
            ] else if (imagemUrlAtual != null) ...[
              const SizedBox(height: 12),
              Image.network(
                imagemUrlAtual!,
                height: 170,
                fit: BoxFit.contain,
              ),
            ],

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: salvando ? null : salvarPet,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
              child: Text(
                salvando
                    ? 'Salvando...'
                    : petEditando == null
                        ? 'Cadastrar Pet'
                        : 'Salvar Alterações',
              ),
            ),

            if (petEditando != null) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: limparFormulario,
                child: const Text('Cancelar edição'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // LISTA DE PETS
  Widget listaPets() {
    if (pets.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: Text('Nenhum pet cadastrado ainda.'),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Text(
            'Pets cadastrados',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        ...pets.map((pet) {
          final url = pet['imagem_url']?.toString() ?? '';

          return Card(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  if (url.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        url,
                        width: 75,
                        height: 75,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) {
                          return const Icon(
                            Icons.pets,
                            size: 55,
                          );
                        },
                      ),
                    )
                  else
                    const Icon(
                      Icons.pets,
                      size: 55,
                      color: Colors.deepPurple,
                    ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pet['nome'] ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        Text(pet['especie'] ?? ''),
                        Text('Idade: ${pet['idade'] ?? ''}'),
                      ],
                    ),
                  ),

                  IconButton(
                    tooltip: 'Editar',
                    onPressed: () => editarPet(pet),
                    icon: const Icon(
                      Icons.edit,
                      color: Colors.deepPurple,
                    ),
                  ),

                  IconButton(
                    tooltip: 'Excluir',
                    onPressed: () => excluirPet(pet),
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // TELA PRINCIPAL ADMINISTRATIVA
  @override
  Widget build(BuildContext context) {
    if (!logado) {
      return telaLogin();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FC),
      appBar: AppBar(
        title: const Text('Área Administrativa'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: sair,
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: carregando && pets.isEmpty
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  formulario(),
                  const SizedBox(height: 12),
                  listaPets(),
                ],
              ),
            ),
    );
  }
}