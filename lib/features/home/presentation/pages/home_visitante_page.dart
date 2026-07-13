import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/core/di/providers.dart';
import '../../../../app/routes/app_routes.dart';
import '../widgets/home_catalogo_content.dart';

class HomeVisitantePage extends ConsumerStatefulWidget {
  const HomeVisitantePage({super.key});

  @override
  ConsumerState<HomeVisitantePage> createState() => _HomeVisitantePageState();
}

class _HomeVisitantePageState extends ConsumerState<HomeVisitantePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(homeRestaurantesControllerProvider).carregar());
    Future.microtask(() => ref.read(homeItensCardapioControllerProvider).carregar());
  }

  void _atualizarPesquisa(String value) {
    ref.read(homeRestaurantesControllerProvider).atualizarFiltro(value);
    ref.read(homeItensCardapioControllerProvider).atualizarFiltro(value);
  }

  Future<void> _irParaLogin() async {
    await ref.read(authControllerProvider).sair();
    if (!mounted) {
      return;
    }
    context.go(AppRoutes.login);
  }

  Future<void> _irParaCadastro() async {
    await ref.read(authControllerProvider).sair();
    if (!mounted) {
      return;
    }
    context.go(AppRoutes.cadastro);
  }

  void _abrirAuthPrompt() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Entre para continuar',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Você já pode explorar o catálogo. Para pedir, salvar favoritos e acompanhar entregas, faça login ou crie sua conta.',
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      Navigator.of(context).pop();
                      await _irParaLogin();
                    },
                    child: const Text('Entrar'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () async {
                      Navigator.of(context).pop();
                      await _irParaCadastro();
                    },
                    child: const Text('Criar conta'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final restaurantesState = ref.watch(homeRestaurantesControllerProvider).state;
    final itensState = ref.watch(homeItensCardapioControllerProvider).state;

    return Scaffold(
      body: SafeArea(
        child: HomeCatalogoContent(
          tituloEntrega: 'Sua região',
          subtituloEntrega:
              'Entre para salvar endereço e concluir pedidos quando esse fluxo estiver disponível.',
          restaurantesState: restaurantesState,
          itensState: itensState,
          onPesquisar: _atualizarPesquisa,
          onAbrirCarrinho: _abrirAuthPrompt,
          onPedirAgora: (_) => _abrirAuthPrompt(),
          onSelecionarRestaurante: (_) => _abrirAuthPrompt(),
          onSelecionarItem: (_) => _abrirAuthPrompt(),
          visitante: true,
          onEntrar: () => _irParaLogin(),
          onCadastrar: () => _irParaCadastro(),
        ),
      ),
    );
  }
}
