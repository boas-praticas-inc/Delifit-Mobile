import 'package:dio/dio.dart';

import '../../../../app/core/errors/app_exception.dart';
import '../../../../app/core/network/api_client.dart';
import '../../../../app/core/network/dio_error_mapper.dart';
import '../models/pedido_model.dart';

class PedidoRemoteDataSource {
  const PedidoRemoteDataSource(this.apiClient);

  final ApiClient apiClient;

  Future<List<PedidoModel>> listarMeusPedidos(String token) async {
    try {
      final response = await apiClient.dio.get<List<dynamic>>(
        '/clientes/me/pedidos',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final data = response.data ?? <dynamic>[];
      return data
          .whereType<Map<String, dynamic>>()
          .map(PedidoModel.fromJson)
          .toList();
    } on DioException catch (error) {
      throw AppException(mapearMensagemErro(error));
    }
  }

  Future<PedidoModel> criarPedido({
    required String token,
    required int enderecoEntregaId,
    required String formaPagamento,
    required List<Map<String, dynamic>> itens,
    String? observacoes,
    double valorFrete = 0,
  }) async {
    try {
      final response = await apiClient.dio.post<Map<String, dynamic>>(
        '/clientes/me/pedidos',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        data: {
          'endereco_entrega_id': enderecoEntregaId,
          'forma_pagamento': formaPagamento,
          'itens': itens,
          'observacoes': observacoes,
          'valor_frete': valorFrete,
        },
      );
      return PedidoModel.fromJson(response.data!);
    } on DioException catch (error) {
      throw AppException(mapearMensagemErro(error));
    }
  }
}
