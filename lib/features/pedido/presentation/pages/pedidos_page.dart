import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/core/di/providers.dart';
import '../../domain/entities/pedido.dart';
import '../../../shared/presentation/widgets/cliente_nav_scaffold.dart';

class PedidosPage extends ConsumerStatefulWidget {
  const PedidosPage({super.key});

  @override
  ConsumerState<PedidosPage> createState() => _PedidosPageState();
}

class _PedidosPageState extends ConsumerState<PedidosPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(pedidosControllerProvider).carregar());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pedidosControllerProvider).state;

    return ClienteNavScaffold(
      indiceAtual: 1,
      body: RefreshIndicator(
        onRefresh: () => ref.read(pedidosControllerProvider).carregar(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            const _PedidosHero(),
            const SizedBox(height: 18),
            if (state.sucesso != null)
              _MensagemCard(
                backgroundColor: const Color(0xFFE2F2E5),
                textColor: const Color(0xFF1F6B45),
                mensagem: state.sucesso!,
              ),
            if (state.erro != null)
              _MensagemCard(
                backgroundColor: const Color(0xFFFFE8E8),
                textColor: const Color(0xFF9F2D2D),
                mensagem: state.erro!,
              ),
            if (state.carregando)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (state.pedidos.isEmpty)
              const _PedidosVazio()
            else
              ...state.pedidos.map((pedido) => _PedidoCard(pedido: pedido)),
          ],
        ),
      ),
    );
  }
}

class _PedidosHero extends StatelessWidget {
  const _PedidosHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF163F2D), Color(0xFF287A50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pedidos',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFD7ECDC),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Acompanhe cada etapa da entrega',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontSize: 28,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Atualize para ver andamento, itens escolhidos e o valor total de cada pedido.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFE6F5E9),
                ),
          ),
        ],
      ),
    );
  }
}

class _MensagemCard extends StatelessWidget {
  const _MensagemCard({
    required this.backgroundColor,
    required this.textColor,
    required this.mensagem,
  });

  final Color backgroundColor;
  final Color textColor;
  final String mensagem;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        mensagem,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _PedidosVazio extends StatelessWidget {
  const _PedidosVazio();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.receipt_long_outlined, size: 34, color: Color(0xFF1F6B45)),
          const SizedBox(height: 14),
          Text(
            'Você ainda não fez nenhum pedido',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Quando você concluir uma compra, o andamento vai aparecer aqui.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF687367),
                ),
          ),
        ],
      ),
    );
  }
}

class _PedidoCard extends StatelessWidget {
  const _PedidoCard({required this.pedido});

  final Pedido pedido;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pedido #${pedido.id}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 22,
                      ),
                ),
              ),
              _StatusChip(status: pedido.status),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            DateFormat('dd/MM/yyyy • HH:mm').format(pedido.criadoEm),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF687367),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 16),
          ...pedido.itens.map<Widget>(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.quantidade}x ${item.nomeItemSnapshot}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$')
                        .format(item.valorTotalItem),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F7F1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Text(
                  'Total',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF687367),
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                Text(
                  NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$')
                      .format(pedido.valorTotal),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF1F6B45),
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final estilo = _statusStyle(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: estilo.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        estilo.label,
        style: TextStyle(
          color: estilo.foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StatusVisual {
  const _StatusVisual(this.label, this.background, this.foreground);

  final String label;
  final Color background;
  final Color foreground;
}

_StatusVisual _statusStyle(String status) {
  switch (status) {
    case 'PENDENTE':
      return const _StatusVisual('Pendente', Color(0xFFFFF2D8), Color(0xFF916100));
    case 'CONFIRMADO':
      return const _StatusVisual('Confirmado', Color(0xFFDDEEFE), Color(0xFF165B8F));
    case 'EM_PREPARO':
      return const _StatusVisual('Em preparo', Color(0xFFFFE7D9), Color(0xFF9B4A10));
    case 'PRONTO':
      return const _StatusVisual('Pronto', Color(0xFFE8E3FF), Color(0xFF4D3C92));
    case 'SAIU_PARA_ENTREGA':
      return const _StatusVisual('Saiu para entrega', Color(0xFFE0F2FF), Color(0xFF1B5D87));
    case 'ENTREGUE':
      return const _StatusVisual('Entregue', Color(0xFFE2F2E5), Color(0xFF1F6B45));
    case 'CANCELADO':
      return const _StatusVisual('Cancelado', Color(0xFFFFE4E4), Color(0xFF9B2C2C));
    default:
      return _StatusVisual(status, const Color(0xFFF1F2F0), const Color(0xFF566256));
  }
}
