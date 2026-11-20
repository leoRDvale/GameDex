import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _sair(BuildContext context) async {
    try {
      await AuthService().logout();
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro ao sair da conta: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? usuario = AuthService().currentUser;

    final String nome = usuario?.displayName?.isNotEmpty == true
        ? usuario!.displayName!
        : 'Usuário Gamedex';

    final String email = usuario?.email ?? 'E-mail não disponível';

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Meu Perfil'),
        centerTitle: true,
        backgroundColor: const Color(0xFF121212),
      ),
      body: usuario == null
          ? const Center(child: Text('Nenhum usuário autenticado.'))
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 30),

                  CircleAvatar(
                    radius: 55,
                    backgroundColor: const Color(0xFF8B5CF6),
                    backgroundImage: usuario.photoURL != null
                        ? NetworkImage(usuario.photoURL!)
                        : null,
                    child: usuario.photoURL == null
                        ? const Icon(
                            Icons.person,
                            size: 60,
                            color: Colors.white,
                          )
                        : null,
                  ),

                  const SizedBox(height: 20),

                  Text(
                    nome,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    email,
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),

                  const SizedBox(height: 35),

                  _infoCard(
                    icon: Icons.person_outline,
                    titulo: 'Nome',
                    valor: nome,
                  ),

                  _infoCard(
                    icon: Icons.email_outlined,
                    titulo: 'E-mail',
                    valor: email,
                  ),

                  _infoCard(
                    icon: Icons.login,
                    titulo: 'Método de acesso',
                    valor: usuario.providerData
                        .map((provider) => provider.providerId)
                        .join(', '),
                  ),

                  const Spacer(),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _sair(context),
                      icon: const Icon(Icons.logout),
                      label: const Text('Sair da conta'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String titulo,
    required String valor,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF8B5CF6), size: 25),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  valor,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
