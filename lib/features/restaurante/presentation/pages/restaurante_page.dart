import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/core/di/providers.dart';
import '../../../../app/core/utils/formatters.dart';
import '../../../../app/core/utils/image_url_resolver.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../item_cardapio/domain/entities/item_cardapio.dart';
import '../../../restaurante/domain/entities/restaurante.dart';

class RestaurantePage extends ConsumerWidget {
  const RestaurantePage({super.key, required this.restauranteId});

  final int restauranteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restaurantesState = ref.watch(homeRestaurantesControllerProvider).state;
    final itensState = ref.watch(homeItensCardapioControllerProvider).state;
    final restaurante = _buscarRestaurante(
      restaurantesState.restaurantes,
      restauranteId,
    );
    final itens = _filtrarItensDoRestaurante(itensState.itens, restauranteId);

    if (!restaurantesState.carregando && restaurantesState.restaurantes.isEmpty) {
      Future.microtask(
        () => ref.read(homeRestaurantesControllerProvider).carregar(),
      );
    }
    if (!itensState.carregando && itensState.itens.isEmpty) {
      Future.microtask(
        () => ref.read(homeItensCardapioControllerProvider).carregar(),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            leading: _HeroActionButton(
              icon: Icons.arrow_back,
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                  return;
                }
                context.go(AppRoutes.home);
              },
            ),
            actions: [
              _HeroActionButton(
                icon: Icons.shopping_cart_outlined,
                onPressed: () => context.go(AppRoutes.carrinho),
              ),
              const SizedBox(width: 12),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _RestauranteHero(restaurante: restaurante),
              titlePadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              title: restaurante == null
                  ? const Text('Restaurante')
                  : Text(
                      restaurante.nomeFantasia,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (restaurante == null) ...[
                    const _MensagemVazia(
                      titulo: 'Restaurante não encontrado',
                      descricao:
                          'Não foi possível localizar os dados desse restaurante no catálogo atual.',
                    ),
                  ] else ...[
                    _RestauranteResumo(restaurante: restaurante, totalItens: itens.length),
                    const SizedBox(height: 20),
                    Text(
                      'Cardápio',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontSize: 28,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Escolha uma refeição, veja os detalhes e adicione ao carrinho.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFF5F6B61),
                          ),
                    ),
                    const SizedBox(height: 20),
                    if (itensState.carregando && itens.isEmpty)
                      const Center(child: CircularProgressIndicator())
                    else if (itens.isEmpty)
                      const _MensagemVazia(
                        titulo: 'Nenhum item disponível',
                        descricao:
                            'Esse restaurante ainda não possui itens ativos no cardápio.',
                      )
                    else
                      ...itens.map((item) => _ItemCardWidget(item: item)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RestauranteHero extends StatelessWidget {
  const _RestauranteHero({required this.restaurante});

  final Restaurante? restaurante;

  @override
  Widget build(BuildContext context) {
    final imageUrl = ImageUrlResolver.resolve(restaurante?.fotoUrl);
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF174A31), Color(0xFF2F8A58), Color(0xFFB7D9A6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: imageUrl == null
              ? const Icon(Icons.storefront_rounded, size: 72, color: Colors.white70)
              : Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.storefront_rounded,
                    size: 72,
                    color: Colors.white70,
                  ),
                ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withValues(alpha: 0.15),
                Colors.black.withValues(alpha: 0.62),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroActionButton extends StatelessWidget {
  const _HeroActionButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(18),
        ),
        child: IconButton(
          onPressed: onPressed,
          icon: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }
}

class _RestauranteResumo extends StatelessWidget {
  const _RestauranteResumo({
    required this.restaurante,
    required this.totalItens,
  });

  final Restaurante restaurante;
  final int totalItens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 30,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoPill(
                icon: Icons.verified_outlined,
                label: restaurante.status == 'ATIVO' ? 'Ativo' : restaurante.status,
              ),
              _InfoPill(
                icon: Icons.restaurant_menu_outlined,
                label: '$totalItens itens',
              ),
              const _InfoPill(
                icon: Icons.timer_outlined,
                label: 'Entrega rápida',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            restaurante.descricao ??
                'Restaurante parceiro com refeições pensadas para uma rotina mais leve e prática.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.phone_outlined, size: 18, color: Color(0xFF5F6B61)),
              const SizedBox(width: 8),
              Text(
                Formatters.telefone(restaurante.telefone),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF5F6B61),
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.badge_outlined, size: 18, color: Color(0xFF5F6B61)),
              const SizedBox(width: 8),
              Text(
                Formatters.cnpj(restaurante.cnpj),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF5F6B61),
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F7F1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF1F6B45)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF1F6B45),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemCardWidget extends ConsumerWidget {
  const _ItemCardWidget({required this.item});

  final ItemCardapio item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final variacao = item.variacaoPrincipal;
    final resolvedUrl = ImageUrlResolver.resolve(item.fotoUrl);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () => _mostrarDetalhes(context, ref, item),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: SizedBox(
                  width: 108,
                  height: 108,
                  child: resolvedUrl == null
                      ? Container(
                          color: const Color(0xFFE8F2E5),
                          child: const Icon(
                            Icons.lunch_dining_outlined,
                            color: Color(0xFF1F6B45),
                            size: 34,
                          ),
                        )
                      : Image.network(
                          resolvedUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: const Color(0xFFE8F2E5),
                            child: const Icon(
                              Icons.lunch_dining_outlined,
                              color: Color(0xFF1F6B45),
                              size: 34,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.nome,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: const Color(0xFF172018),
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.descricao ?? 'Item sem descrição adicional.',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFF667267),
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        if (variacao?.preco != null)
                          Text(
                            NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$')
                                .format(variacao!.preco),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: const Color(0xFF1F6B45),
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        if (variacao?.caloria != null)
                          Text(
                            '${variacao!.caloria.toStringAsFixed(0)} kcal',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFF768276),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarDetalhes(BuildContext context, WidgetRef ref, ItemCardapio item) {
    final variacao = item.variacaoPrincipal;
    final rootNavigator = Navigator.of(context);
    final router = GoRouter.of(context);
    final resolvedUrl = ImageUrlResolver.resolve(item.fotoUrl);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFFF8FAF5),
      builder: (context) {
        final mediaQuery = MediaQuery.of(context);
        final maxHeight = mediaQuery.size.height * 0.88;

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                8,
                24,
                28 + mediaQuery.viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (resolvedUrl != null) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: Image.network(
                                  resolvedUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: const Color(0xFFE8F2E5),
                                    child: const Icon(
                                      Icons.lunch_dining_outlined,
                                      color: Color(0xFF1F6B45),
                                      size: 40,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                          ],
                          Text(
                            item.nome,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontSize: 26,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.descricao ?? 'Item sem descrição adicional.',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              if (variacao?.preco != null)
                                _InfoPill(
                                  icon: Icons.sell_outlined,
                                  label: NumberFormat.currency(
                                    locale: 'pt_BR',
                                    symbol: 'R\$',
                                  ).format(variacao!.preco),
                                ),
                              if (variacao?.caloria != null)
                                _InfoPill(
                                  icon: Icons.local_fire_department_outlined,
                                  label: '${variacao!.caloria.toStringAsFixed(0)} kcal',
                                ),
                              if (item.tags.isNotEmpty)
                                ...item.tags.take(3).map(
                                  (tag) => _InfoPill(
                                    icon: Icons.eco_outlined,
                                    label: _formatarTag(tag),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: variacao?.preco == null
                          ? null
                          : () {
                              final preco = variacao!.preco;
                              ref.read(carrinhoControllerProvider).adicionarItem(
                                    itemCardapioId: item.id,
                                    restauranteId: item.restauranteId,
                                    nome: item.nome,
                                    descricao: item.descricao,
                                    precoUnitario: preco,
                                  );
                              rootNavigator.pop();
                              router.go(AppRoutes.carrinho);
                            },
                      child: const Text('Adicionar ao carrinho'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MensagemVazia extends StatelessWidget {
  const _MensagemVazia({
    required this.titulo,
    required this.descricao,
  });

  final String titulo;
  final String descricao;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(descricao),
        ],
      ),
    );
  }
}

Restaurante? _buscarRestaurante(List<Restaurante> restaurantes, int restauranteId) {
  for (final restaurante in restaurantes) {
    if (restaurante.id == restauranteId) {
      return restaurante;
    }
  }
  return null;
}

List<ItemCardapio> _filtrarItensDoRestaurante(
  List<ItemCardapio> itens,
  int restauranteId,
) {
  return itens
      .where(
        (item) => item.restauranteId == restauranteId && item.statusItem == 'ATIVO',
      )
      .toList()
    ..sort((a, b) => b.criadoEm.compareTo(a.criadoEm));
}

String _formatarTag(String tag) {
  final palavras = tag
      .toLowerCase()
      .replaceAll('_', ' ')
      .replaceAll('-', ' ')
      .split(RegExp(r'\s+'))
      .where((parte) => parte.isNotEmpty)
      .map((parte) => parte[0].toUpperCase() + parte.substring(1))
      .toList();
  return palavras.join(' ');
}
